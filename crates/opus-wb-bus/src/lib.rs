//! opus-wb's connections to D-Bus.
//!
//! zbus is asynchronous, opus-wb's code isn't: what has something to say on the bus says it within one
//! [`zbus::block_on`], on a thread that may wait. That thread then also does the connection's work.
//! (What is left of a connection between two `block_on`s, a helper thread of zbus's does.)
//!
//! In whatever thread something is, though, never one `block_on` within another, nor one in what
//! zbus calls (a method of an interface, say): zbus panics.

mod portal;

pub use portal::ask;

use std::future::Future;
use std::time::Duration;
use zbus::connection::Builder;
use zbus::Connection;

/// Which bus.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Bus {
    /// The user's.
    Session,
    /// The computer's.
    System,
}

pub async fn session() -> zbus::Result<Connection> {
    connect(Bus::Session, |builder| builder).await
}

pub async fn system() -> zbus::Result<Connection> {
    connect(Bus::System, |builder| builder).await
}

/// Connects. `with` says what the connection is to be like.
pub async fn connect(bus: Bus, with: impl FnOnce(Builder<'static>) -> Builder<'static>) -> zbus::Result<Connection> {
    let plain = match bus {
        Bus::Session => Builder::session(),
        Bus::System => Builder::system(),
    };
    with(plain).build().await
}

/// What `future` comes to, if it does so in time.
pub async fn within<T>(time: Duration, future: impl Future<Output = T>) -> Option<T> {
    zruntime::SharedRuntime::current().ok()?.timeout(time, future).await.ok()
}
