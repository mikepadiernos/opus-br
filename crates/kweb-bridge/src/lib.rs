//! What Opus BR's process and the page processes tell each other.
//!
//! kweb can run the pages of each site in a process of their own. Servo has channels of its
//! own between those and the browser (what is painted, the network, navigation); this is for
//! what kweb adds to Servo: the questions of a page the browser shows (a date picker, the
//! camera), what the user has set, what is told of a page (its tooltip, a notification).
//!
//! It comes in four shapes, each a `static` in the module it belongs to, under a name:
//!
//! - [`Word`]: a page tells Opus BR something.
//! - [`Question`]: a page asks Opus BR and waits for the answer.
//! - [`Order`]: Opus BR tells the pages, or those of one process, something.
//! - [`Setting`]: a value Opus BR sets and every page can read at any time.
//!
//! Where the pages run in Opus BR's own process ([`Role::Alone`]) all four call straight
//! through, so that a module is written once for both. With processes, the values go through
//! a Unix socket ([`wire`]), which can hand over file descriptors as well ([`Handed`]).

mod again;
mod shared_set;
pub mod talk;
pub mod theirs;
mod wire;

use std::cell::RefCell;
use std::collections::HashMap;
use std::sync::atomic::{AtomicU64, AtomicU8, Ordering};
use std::sync::{Arc, Condvar, LazyLock, Mutex, MutexGuard, OnceLock, RwLock};

use serde::de::DeserializeOwned;
use serde::Serialize;

pub use again::this_program;
pub use shared_set::{SharedSet, SharedSetOfOpusBr};
pub use wire::{Bytes, Handed};
use wire::{Kind, Link, Packet};

/// Which side of the bridge this process is.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[repr(u8)]
pub enum Role {
    /// The pages run in this process, which is Opus BR's (or a test's).
    Alone = 0,
    /// Opus BR's process, with the pages in others.
    OpusBr = 1,
    /// A page process.
    Page = 2,
}

static ROLE: AtomicU8 = AtomicU8::new(Role::Alone as u8);

pub fn role() -> Role {
    match ROLE.load(Ordering::Relaxed) {
        1 => Role::OpusBr,
        2 => Role::Page,
        _ => Role::Alone,
    }
}

/// This is Opus BR's process and the pages will be in others: before the first of them. `known` is
/// the same list a page process [`enter`]s with.
pub fn pages_elsewhere(known: &Known) {
    know(known);
    ROLE.store(Role::OpusBr as u8, Ordering::Relaxed);
}

fn locked<T: ?Sized>(mutex: &Mutex<T>) -> MutexGuard<'_, T> {
    mutex.lock().unwrap_or_else(|e| e.into_inner())
}

/// Whose pages a page process has.
#[derive(Clone, Debug, Default, PartialEq, Eq, Hash)]
pub struct Whose {
    /// The site, as "example.org"; empty for pages that are of none (`data:`, a sandboxed
    /// frame).
    pub site: String,
    /// The container, or empty.
    pub container: String,
    pub private: bool,
    /// The frames of a site that may not act as it (`sandbox` without `allow-same-origin`).
    pub sandboxed: bool,
}

// ---- numbers ----

/// This process's number, 0 for Opus BR's.
static NUMBER: AtomicU64 = AtomicU64::new(0);
static NEXT: AtomicU64 = AtomicU64::new(1);
const NUMBER_SHIFT: u32 = 28;

/// This process's number, 0 for Opus BR's.
pub fn number() -> u64 {
    NUMBER.load(Ordering::Relaxed)
}

/// A number no other call gives, in this process or another.
pub fn next_id() -> u64 {
    (NUMBER.load(Ordering::Relaxed) << NUMBER_SHIFT) | NEXT.fetch_add(1, Ordering::Relaxed)
}

/// The process whose [`next_id`] gave this number.
pub fn process_of(id: u64) -> u64 {
    id >> NUMBER_SHIFT
}

/// Whether the page process now heard made this number; so too where it is none that is heard.
pub fn is_callers(id: u64) -> bool {
    caller().is_none_or(|(number, _)| process_of(id) == number)
}

/// A number that a page process cannot guess, and so has only if it was told.
pub fn secret_number() -> u64 {
    let mut bytes = [0; 8];
    let mut have = 0;
    while have < bytes.len() {
        match rustix::rand::getrandom(&mut bytes[have..], rustix::rand::GetRandomFlags::empty()) {
            Ok(more) => have += more,
            Err(rustix::io::Errno::INTR) => {}
            Err(error) => panic!("no random numbers: {error}"),
        }
    }
    u64::from_ne_bytes(bytes)
}

// ---- the page processes, as Opus BR knows them ----

struct Page {
    whose: Arc<Whose>,
    link: Arc<Link>,
    /// What the system calls the process, once it runs.
    system: Option<u32>,
}

static PAGES: LazyLock<Mutex<HashMap<u64, Page>>> = LazyLock::new(Default::default);
static NEXT_PAGE: AtomicU64 = AtomicU64::new(1);
type Gone = Box<dyn Fn(u64) + Send + Sync>;
static GONE: RwLock<Vec<Gone>> = RwLock::new(Vec::new());

/// `told` hears of each page process that has ended, however it did, by its number.
pub fn on_gone(told: impl Fn(u64) + Send + Sync + 'static) {
    GONE.write().unwrap_or_else(|e| e.into_inner()).push(Box::new(told));
}

thread_local! {
    static CALLER: RefCell<Option<(u64, Arc<Whose>)>> = const { RefCell::new(None) };
}

/// While a [`Word`] or a [`Question`] is dealt with in Opus BR: the process it came from. `None`
/// where the pages are in this process.
pub fn caller() -> Option<(u64, Arc<Whose>)> {
    CALLER.with(|caller| caller.borrow().clone())
}

/// A page process about to be started: see [`open`].
pub struct Door {
    pub number: u64,
    child: std::os::fd::OwnedFd,
}

impl Door {
    /// Has the program `command` starts begin with this end of the bridge open, and its
    /// number as an argument (see [`enter`]), followed by what [`tell_at_start`] has for it. The door has to stay until it is started,
    /// and to be dropped then: it is by nobody having this end that its end is noticed.
    pub fn hand_to(&self, command: &mut std::process::Command) {
        talk::hand_to(command, &self.child);
        if let Some(more) = *AT_START.read().unwrap_or_else(|e| e.into_inner()) {
            command.args(more(self.number));
        }
    }
}

type AtStart = fn(u64) -> Vec<std::ffi::OsString>;
static AT_START: RwLock<Option<AtStart>> = RwLock::new(None);

/// More arguments for a page process: what it has to know before it has heard anything over
/// the bridge. (`more` is given its number.)
pub fn tell_at_start(more: AtStart) {
    *AT_START.write().unwrap_or_else(|e| e.into_inner()) = Some(more);
}

/// The end of the bridge a page process was given by [`Door::hand_to`]. Once.
pub fn door_given(argument: &str) -> Option<std::os::fd::OwnedFd> {
    use std::os::fd::{FromRawFd, OwnedFd, RawFd};
    static TAKEN: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);
    let fd: RawFd = argument.parse().ok().filter(|fd| *fd > 2)?;
    if TAKEN.swap(true, Ordering::Relaxed) {
        return None;
    }
    // SAFETY: only looked at here; `BorrowedFd` is not used if it is not open.
    if unsafe { rustix::io::fcntl_getfd(std::os::fd::BorrowedFd::borrow_raw(fd)) }.is_err() {
        return None;
    }
    // SAFETY: the one who started this process opened it for this, and nobody else here
    // knows of it.
    let door = unsafe { OwnedFd::from_raw_fd(fd) };
    let _ = rustix::io::fcntl_setfd(&door, rustix::io::FdFlags::CLOEXEC);
    Some(door)
}

/// What went wrong with a process that ended so; `None` if it ended as it should.
pub fn fault_of(status: std::process::ExitStatus) -> Option<String> {
    use std::os::unix::process::ExitStatusExt;
    if let Some(number) = status.signal() {
        let name = match number {
            4 => "SIGILL",
            5 => "SIGTRAP",
            6 => "SIGABRT",
            7 => "SIGBUS",
            9 => "SIGKILL",
            11 => "SIGSEGV",
            31 => "SIGSYS",
            _ => "a signal",
        };
        return Some(format!("was ended by {name} ({number})"));
    }
    match status.code() {
        Some(0) => None,
        code => Some(format!("ended with {}", code.unwrap_or(-1))),
    }
}

/// Opus BR's side for a new page process. Everything told from now on reaches it, and it begins
/// with all the settings as they are. `gone` is called once it has ended.
pub fn open(whose: Whose, gone: impl FnOnce() + Send + 'static) -> std::io::Result<Door> {
    let (ours, child) = wire::pair()?;
    let number = NEXT_PAGE.fetch_add(1, Ordering::Relaxed);
    let whose = Arc::new(whose);
    let from = whose.clone();
    let mut pages = locked(&PAGES);
    let link = Link::start(
        ours,
        &format!("page process {number}"),
        move |link, packet| {
            CALLER.with(|caller| *caller.borrow_mut() = Some((number, from.clone())));
            from_a_page(link, packet);
        },
        move || {
            locked(&PAGES).remove(&number);
            for told in GONE.read().unwrap_or_else(|e| e.into_inner()).iter() {
                told(number);
            }
            gone();
        },
    )?;
    link.send(Kind::Hello, "", number, &[], Vec::new());
    for setting in locked(&SETTINGS).values() {
        if let Some((bytes, handed)) = setting.packed() {
            link.send(Kind::Setting, setting.name(), 0, &bytes, handed);
        }
    }
    link.send(Kind::Ready, "", 0, &[], Vec::new());
    pages.insert(number, Page { whose, link, system: None });
    Ok(Door { number, child })
}

/// How much Opus BR has told the page process of this number: with something that reaches it
/// another way (a new page, which Servo's own channels bring), to be given to
/// [`wait_until_told`] there. It may count on all that was set before then.
pub fn told_so_far(number: u64) -> u64 {
    locked(&PAGES).get(&number).map_or(0, |page| page.link.packets())
}

/// The numbers of the page processes there are, with whose pages they have.
pub fn pages() -> Vec<(u64, Arc<Whose>)> {
    locked(&PAGES).iter().map(|(number, page)| (*number, page.whose.clone())).collect()
}

/// The page process of this number has begun, and the system calls it `system`.
pub fn has_begun(number: u64, system: u32) {
    if let Some(page) = locked(&PAGES).get_mut(&number) {
        page.system = Some(system);
    }
}

/// The page processes there are, as the system calls them.
pub fn in_system() -> Vec<u32> {
    locked(&PAGES).values().filter_map(|page| page.system).collect()
}

/// Ends the page process that the system calls so, if there is one, for keeping Opus BR waiting: its
/// tabs show that it has gone.
pub fn end_stuck(system: u32) {
    if let Some((number, _)) = locked(&PAGES).iter().find(|(_, page)| page.system == Some(system)) {
        log::error!("Page process {number} does not read what it is told, and is ended");
        if let Some(process) = rustix::process::Pid::from_raw(system as i32) {
            let _ = rustix::process::kill_process(process, rustix::process::Signal::KILL);
        }
    }
}

/// Whose pages the page process of this number has, if it is still there.
pub fn whose(number: u64) -> Option<Arc<Whose>> {
    locked(&PAGES).get(&number).map(|page| page.whose.clone())
}

fn answer_with(heard: &HeardFn, link: &Link, packet: &Packet) {
    let answer = heard(packet);
    if packet.kind == Kind::Question {
        match answer {
            Some((bytes, handed)) => link.send(Kind::Answer, "", packet.number, &bytes, handed),
            None => link.send(Kind::NoAnswer, "", packet.number, &[], Vec::new()),
        }
    }
}

fn from_a_page(link: &Arc<Link>, packet: Packet) {
    match packet.kind {
        Kind::Word | Kind::Question => {
            let heard = locked(&HEARD).get(packet.topic.as_str()).cloned();
            let Some((heard, slow)) = heard else {
                log::warn!("kweb: nobody in Opus BR hears \"{}\"", packet.topic);
                if packet.kind == Kind::Question {
                    link.send(Kind::NoAnswer, "", packet.number, &[], Vec::new());
                }
                return;
            };
            if !slow {
                return answer_with(&*heard, link, &packet);
            }
            let (link, caller) = (link.clone(), caller());
            let topic = packet.topic.clone();
            let on_its_own = move || {
                CALLER.with(|own| *own.borrow_mut() = caller);
                answer_with(&*heard, &link, &packet);
            };
            if let Err(error) = std::thread::Builder::new().name("kweb-answer".into()).spawn(on_its_own) {
                log::error!("kweb: no thread to answer \"{topic}\" on: {error}");
            }
        }
        _ => log::warn!("kweb: a page process sent what only Opus BR sends"),
    }
}

// ---- a page process's side ----

static OPUS_BR: OnceLock<Arc<Link>> = OnceLock::new();
type Waiting = HashMap<u64, std::sync::mpsc::Sender<Packet>>;
static WAITING: LazyLock<Mutex<Waiting>> = LazyLock::new(Default::default);

/// How much of what Opus BR told has been dealt with here.
static DEALT_WITH: Mutex<u64> = Mutex::new(0);
static MORE_DEALT_WITH: Condvar = Condvar::new();

thread_local! {
    /// This is the thread that hears Opus BR.
    static HEARS_OPUS_BR: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// In a page process: returns when all is known here that Opus BR had told as it said
/// [`told_so_far`].
pub fn wait_until_told(so_far: u64) {
    if role() != Role::Page || HEARS_OPUS_BR.get() {
        return;
    }
    let mut dealt_with = locked(&DEALT_WITH);
    while *dealt_with < so_far {
        // (Opus BR gone ends the process: nothing waits here for ever.)
        dealt_with = MORE_DEALT_WITH.wait(dealt_with).unwrap_or_else(|e| e.into_inner());
    }
}

/// For [`catch_up`], and in [`Known::heard`] for it.
pub static CATCH_UP: Question<(), ()> = Question::with("caught up", |()| ());

/// In a page process: returns when all has been dealt with here that Opus BR had said by now.
/// For what comes over a channel of its own, and is to be taken up after what Opus BR said over
/// the bridge before it.
pub fn catch_up() {
    if role() == Role::Page && !HEARS_OPUS_BR.get() {
        CATCH_UP.ask(());
    }
}

/// This is a page process, given the other end of a [`Door`]. Returns once the settings are
/// there. `known` is what of this process Opus BR can speak to; `gone` is called when Opus BR is no
/// more, and there is nothing left to do then but to end.
pub fn enter(door: std::os::fd::OwnedFd, known: &Known, gone: impl FnOnce() + Send + 'static) -> std::io::Result<()> {
    ROLE.store(Role::Page as u8, Ordering::Relaxed);
    know(known);
    let (ready, is_ready) = std::sync::mpsc::channel();
    let mut ready = Some(ready);
    let link = Link::start(
        door,
        "opus-br",
        move |_, packet| {
            HEARS_OPUS_BR.set(true);
            from_opus_br(packet, &mut ready);
            *locked(&DEALT_WITH) += 1;
            MORE_DEALT_WITH.notify_all();
        },
        move || {
            locked(&WAITING).clear();
            gone();
        },
    )?;
    let _ = OPUS_BR.set(link);
    is_ready.recv().map_err(|_| std::io::Error::other("Opus BR was gone before it said anything"))
}

fn from_opus_br(packet: Packet, ready: &mut Option<std::sync::mpsc::Sender<()>>) {
    match packet.kind {
        Kind::Hello => NUMBER.store(packet.number, Ordering::Relaxed),
        Kind::Ready => {
            if let Some(ready) = ready.take() {
                let _ = ready.send(());
            }
        }
        Kind::Setting => {
            let setting = locked(&SETTINGS).get(packet.topic.as_str()).copied();
            match setting {
                Some(setting) => setting.unpack(&packet),
                None => log::error!("kweb: page processes do not know the setting \"{}\"", packet.topic),
            }
        }
        Kind::Order => {
            let order = locked(&ORDERS).get(packet.topic.as_str()).copied();
            match order {
                Some(order) => order.carry_out(&packet),
                None => log::error!("kweb: page processes do not know the order \"{}\"", packet.topic),
            }
        }
        Kind::Answer | Kind::NoAnswer => {
            if let Some(waiting) = locked(&WAITING).remove(&packet.number) {
                let _ = waiting.send(packet);
            }
        }
        Kind::Word | Kind::Question => {}
    }
}

/// Waits until all that was told has left this process, before it ends.
pub fn flush() {
    if let Some(opus_br) = OPUS_BR.get() {
        opus_br.flush();
    }
}

/// What Opus BR can say to its page processes, and what Opus BR answers by itself. Each has to be
/// listed, or the other side would not know what is meant.
#[derive(Default)]
pub struct Known {
    pub settings: Vec<&'static dyn AnySetting>,
    pub orders: Vec<&'static dyn AnyOrder>,
    /// The words and questions that are made [`Word::with`] and [`Question::with`] what is
    /// done with them. (The others are known when they are to be heard.)
    pub heard: Vec<&'static dyn AnyHeard>,
}

/// A [`Word`] or [`Question`] of whatever kind, for [`Known`].
pub trait AnyHeard: Send + Sync {
    #[doc(hidden)]
    fn begin(&'static self);
}

/// All there are. (In Opus BR also those that were set and not listed.)
static SETTINGS: LazyLock<Mutex<HashMap<&'static str, &'static dyn AnySetting>>> = LazyLock::new(Default::default);
static ORDERS: LazyLock<Mutex<HashMap<&'static str, &'static dyn AnyOrder>>> = LazyLock::new(Default::default);
fn know(known: &Known) {
    locked(&SETTINGS).extend(known.settings.iter().map(|setting| (setting.name(), *setting)));
    locked(&ORDERS).extend(known.orders.iter().map(|order| (order.name(), *order)));
    for heard in &known.heard {
        heard.begin();
    }
}

// ---- from a page to Opus BR ----

type HeardFn = dyn Fn(&Packet) -> Option<(Vec<u8>, Vec<std::os::fd::OwnedFd>)> + Send + Sync;
/// (And whether it may take a while: then it is done on a thread of its own, and what else the
/// page process says is not kept waiting.)
type Heard = (Arc<HeardFn>, bool);
/// What Opus BR does with the words and questions of page processes, by their names.
static HEARD: LazyLock<Mutex<HashMap<&'static str, Heard>>> = LazyLock::new(Default::default);

/// What a page tells Opus BR.
pub struct Word<M: 'static> {
    name: &'static str,
    /// (With a lock and not once and for all: an engine that is started again in the same
    /// process, as in tests, hears for itself.)
    heard: RwLock<Option<Arc<dyn Fn(M) + Send + Sync>>>,
    always: Option<fn(M)>,
    only: Option<fn(&M) -> bool>,
}

impl<M: Serialize + DeserializeOwned + 'static> AnyHeard for Word<M> {
    fn begin(&'static self) {
        if let Some(always) = self.always {
            self.hear(always);
        }
    }
}

impl<M: Serialize + DeserializeOwned + 'static> Word<M> {
    pub const fn new(name: &'static str) -> Self {
        Word { name, heard: RwLock::new(None), always: None, only: None }
    }

    /// With what Opus BR does when it hears it.
    pub const fn with(name: &'static str, always: fn(M)) -> Self {
        Word { name, heard: RwLock::new(None), always: Some(always), only: None }
    }

    /// Heard from a page process only if `may`: whether what it says is of its own pages
    /// ([`theirs`]; [`caller`] is the process).
    pub const fn only(mut self, may: fn(&M) -> bool) -> Self {
        self.only = Some(may);
        self
    }

    /// In Opus BR: `heard` hears it from now on.
    pub fn hear(&self, heard: impl Fn(M) + Send + Sync + 'static) {
        let heard: Arc<dyn Fn(M) + Send + Sync> = Arc::new(heard);
        *self.heard.write().unwrap_or_else(|e| e.into_inner()) = Some(heard.clone());
        let (name, only) = (self.name, self.only);
        locked(&HEARD).insert(
            name,
            (
                Arc::new(move |packet| {
                    if let Some(word) = wire::unpack(name, packet) {
                        if theirs::caller_may(only.is_none_or(|only| only(&word)), format_args!("say that: {name}")) {
                            heard(word);
                        }
                    }
                    None
                }),
                false,
            ),
        );
    }

    /// In a page.
    pub fn tell(&self, word: M) {
        if role() == Role::Page {
            if let (Some(opus_br), Some((bytes, handed))) = (OPUS_BR.get(), wire::pack(self.name, &word)) {
                opus_br.send(Kind::Word, self.name, 0, &bytes, handed);
            }
            return;
        }
        let heard = self.heard.read().unwrap_or_else(|e| e.into_inner()).clone();
        match (heard, self.always) {
            (Some(heard), _) => heard(word),
            (None, Some(always)) => always(word),
            (None, None) => {}
        }
    }

    /// Whether anybody hears it: always taken to be so in a page process.
    pub fn is_heard(&self) -> bool {
        role() == Role::Page || self.always.is_some() || self.heard.read().unwrap_or_else(|e| e.into_inner()).is_some()
    }
}

type Answers<Q, A> = Arc<dyn Fn(Q) -> A + Send + Sync>;

/// What a page asks Opus BR, waiting for the answer: for what is found out at once. (What the
/// user has to answer is a [`Word`] with a number, and the answer an [`Order`].)
pub struct Question<Q: 'static, A: 'static> {
    name: &'static str,
    answers: RwLock<Option<Answers<Q, A>>>,
    always: Option<fn(Q) -> A>,
    only: Option<fn(&Q) -> bool>,
    slow: bool,
}

impl<Q: Serialize + DeserializeOwned + 'static, A: Serialize + DeserializeOwned + 'static> AnyHeard for Question<Q, A> {
    fn begin(&'static self) {
        if let Some(always) = self.always {
            self.answer(always);
        }
    }
}

impl<Q: Serialize + DeserializeOwned + 'static, A: Serialize + DeserializeOwned + 'static> Question<Q, A> {
    pub const fn new(name: &'static str) -> Self {
        Question { name, answers: RwLock::new(None), always: None, only: None, slow: false }
    }

    /// One with its answer built in, which takes a while.
    pub const fn with_slow(name: &'static str, always: fn(Q) -> A) -> Self {
        Question { name, answers: RwLock::new(None), always: Some(always), only: None, slow: true }
    }

    /// One whose answer takes a while.
    pub const fn slow(name: &'static str) -> Self {
        Question { name, answers: RwLock::new(None), always: None, only: None, slow: true }
    }

    /// With what Opus BR answers.
    pub const fn with(name: &'static str, always: fn(Q) -> A) -> Self {
        Question { name, answers: RwLock::new(None), always: Some(always), only: None, slow: false }
    }

    /// As [`Word::only`]: else a page process gets no answer.
    pub const fn only(mut self, may: fn(&Q) -> bool) -> Self {
        self.only = Some(may);
        self
    }

    /// In Opus BR: `answers` answers it from now on.
    pub fn answer(&self, answers: impl Fn(Q) -> A + Send + Sync + 'static) {
        let answers: Answers<Q, A> = Arc::new(answers);
        *self.answers.write().unwrap_or_else(|e| e.into_inner()) = Some(answers.clone());
        let (name, slow, only) = (self.name, self.slow, self.only);
        let answer = move |packet: &Packet| {
            let question = wire::unpack(name, packet)?;
            let may = only.is_none_or(|only| only(&question));
            theirs::caller_may(may, format_args!("ask that: {name}")).then(|| wire::pack(name, &answers(question))).flatten()
        };
        locked(&HEARD).insert(name, (Arc::new(answer), slow));
    }

    /// In a page. `None`: nobody answers, or Opus BR is gone.
    ///
    /// Not where an [`Order`] or a changed [`Setting`] is dealt with: that is the thread the
    /// answer would come on.
    pub fn ask(&self, question: Q) -> Option<A> {
        if role() == Role::Page {
            if HEARS_OPUS_BR.get() {
                log::error!("kweb: \"{}\" was asked where no answer can be heard", self.name);
                return None;
            }
            let opus_br = OPUS_BR.get()?;
            let (bytes, handed) = wire::pack(self.name, &question)?;
            static NUMBER: AtomicU64 = AtomicU64::new(1);
            let number = NUMBER.fetch_add(1, Ordering::Relaxed);
            let (answered, answer) = std::sync::mpsc::channel();
            locked(&WAITING).insert(number, answered);
            // (Opus BR may have gone before the line above: nobody would clear it then.)
            if opus_br.is_closed() {
                locked(&WAITING).remove(&number);
            }
            opus_br.send(Kind::Question, self.name, number, &bytes, handed);
            let packet = answer.recv().ok()?;
            return (packet.kind == Kind::Answer).then(|| wire::unpack(self.name, &packet)).flatten();
        }
        let answers = self.answers.read().unwrap_or_else(|e| e.into_inner()).clone();
        match (answers, self.always) {
            (Some(answers), _) => Some(answers(question)),
            (None, always) => always.map(|always| always(question)),
        }
    }
}

// ---- from Opus BR to the pages ----

/// What Opus BR tells pages.
pub struct Order<M: 'static> {
    name: &'static str,
    carry_out: fn(M),
}

/// An [`Order`] of whatever kind, for [`Known`].
pub trait AnyOrder: Send + Sync {
    fn name(&self) -> &'static str;
    #[doc(hidden)]
    fn carry_out(&self, packet: &Packet);
}

impl<M: Serialize + DeserializeOwned + 'static> Order<M> {
    /// `carry_out` is what the pages' side does.
    pub const fn new(name: &'static str, carry_out: fn(M)) -> Self {
        Order { name, carry_out }
    }

    /// In Opus BR: to every page process.
    pub fn give(&self, order: M) {
        self.give_where(order, |_, _| true);
    }

    /// In Opus BR: to the process that gave this number (see [`next_id`]).
    pub fn give_to_owner_of(&self, id: u64, order: M) {
        self.give_where(order, |number, _| number == process_of(id));
    }

    /// In Opus BR: to the process of this number.
    pub fn give_to(&self, process: u64, order: M) {
        self.give_where(order, |number, _| number == process);
    }

    /// In Opus BR: to the page processes `wanted` says yes to.
    pub fn give_where(&self, order: M, wanted: impl Fn(u64, &Whose) -> bool) {
        if role() != Role::OpusBr {
            (self.carry_out)(order);
            return;
        }
        let links: Vec<Arc<Link>> = locked(&PAGES).iter().filter(|(number, page)| wanted(**number, &page.whose)).map(|(_, page)| page.link.clone()).collect();
        for link in links {
            // (Packed for each: a file descriptor in it is handed over once.)
            if let Some((bytes, handed)) = wire::pack(self.name, &order) {
                link.send(Kind::Order, self.name, 0, &bytes, handed);
            }
        }
    }
}

impl<M: Serialize + DeserializeOwned + 'static> AnyOrder for Order<M> {
    fn name(&self) -> &'static str {
        self.name
    }

    fn carry_out(&self, packet: &Packet) {
        if let Some(order) = wire::unpack(self.name, packet) {
            (self.carry_out)(order);
        }
    }
}

/// A value Opus BR sets and pages read. Every page process has a copy of its own.
pub struct Setting<T: 'static> {
    name: &'static str,
    value: RwLock<Option<T>>,
    /// Called where the pages are as it is set.
    changed: Option<fn(&T)>,
    /// And in Opus BR's process.
    in_opus_br_too: bool,
}

/// A [`Setting`] of whatever kind, for [`Known`].
pub trait AnySetting: Send + Sync {
    fn name(&self) -> &'static str;
    #[doc(hidden)]
    fn packed(&self) -> Option<(Vec<u8>, Vec<std::os::fd::OwnedFd>)>;
    #[doc(hidden)]
    fn unpack(&self, packet: &Packet);
}

impl<T: Serialize + DeserializeOwned + Send + Sync + 'static> Setting<T> {
    pub const fn new(name: &'static str) -> Self {
        Setting { name, value: RwLock::new(None), changed: None, in_opus_br_too: false }
    }

    /// With something to be done where the pages are each time it is set.
    pub const fn with(name: &'static str, changed: fn(&T)) -> Self {
        Setting { name, value: RwLock::new(None), changed: Some(changed), in_opus_br_too: false }
    }

    /// With something to be done in every process, Opus BR's too, each time it is set.
    pub const fn everywhere(name: &'static str, changed: fn(&T)) -> Self {
        Setting { name, value: RwLock::new(None), changed: Some(changed), in_opus_br_too: true }
    }

    /// In Opus BR.
    pub fn set(&'static self, value: T) {
        if role() != Role::Page {
            if role() == Role::Alone || self.in_opus_br_too {
                if let Some(changed) = self.changed {
                    changed(&value);
                }
            }
            // (The pages stay locked over both, or one that is started just now could miss
            // the change, or be told the old value after the new one.)
            let pages = locked(&PAGES);
            *self.value.write().unwrap_or_else(|e| e.into_inner()) = Some(value);
            locked(&SETTINGS).entry(self.name).or_insert(self);
            for page in pages.values() {
                if let Some((bytes, handed)) = self.packed() {
                    page.link.send(Kind::Setting, self.name, 0, &bytes, handed);
                }
            }
        }
    }

    /// Changes the value it has (or the default), and sets that.
    pub fn change(&'static self, change: impl FnOnce(&mut T))
    where
        T: Clone + Default,
    {
        // (One change at a time, or two of them could start from the same value.)
        static ONE: Mutex<()> = Mutex::new(());
        let _one = locked(&ONE);
        let mut value = self.get().unwrap_or_default();
        change(&mut value);
        self.set(value);
    }

    /// What `read` makes of the value; it is `None` while it was never set.
    pub fn read<R>(&self, read: impl FnOnce(Option<&T>) -> R) -> R {
        read(self.value.read().unwrap_or_else(|e| e.into_inner()).as_ref())
    }

    pub fn get(&self) -> Option<T>
    where
        T: Clone,
    {
        self.read(|value| value.cloned())
    }
}

impl<T: Serialize + DeserializeOwned + Send + Sync + 'static> AnySetting for Setting<T> {
    fn name(&self) -> &'static str {
        self.name
    }

    fn packed(&self) -> Option<(Vec<u8>, Vec<std::os::fd::OwnedFd>)> {
        self.read(|value| wire::pack(self.name, value?))
    }

    fn unpack(&self, packet: &Packet) {
        if let Some(value) = wire::unpack(self.name, packet) {
            if let Some(changed) = self.changed {
                changed(&value);
            }
            *self.value.write().unwrap_or_else(|e| e.into_inner()) = Some(value);
        }
    }
}
