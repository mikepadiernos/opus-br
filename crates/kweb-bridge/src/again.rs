//! Running this program once more.

use std::os::unix::process::CommandExt;
use std::process::Command;

/// The program that runs, to be run once more and called `name`: by what the system has of it,
/// whatever has become of its file (an update may have put another in its place).
pub fn this_program(name: &str) -> Command {
    let mut command = Command::new("/proc/self/exe");
    command.arg0(name);
    command
}

#[cfg(test)]
mod tests {
    use std::process::Command;

    /// This test's program, which runs itself once more under another name.
    #[test]
    fn once_more_by_another_name() {
        const ROUND: &str = "KWEB_TEST_AGAIN";
        let me = ["--exact", "again::tests::once_more_by_another_name", "--nocapture"];
        match std::env::var(ROUND).as_deref() {
            Ok("first") => {
                let again = super::this_program("a-page").args(me).env(ROUND, "again").output().unwrap();
                assert!(again.status.success(), "{again:?}");
                print!("{}", String::from_utf8(again.stdout).unwrap());
            }
            Ok(_) => {
                let line = std::fs::read("/proc/self/cmdline").unwrap();
                println!("<{}>", String::from_utf8_lossy(line.split(|byte| *byte == 0).next().unwrap()));
            }
            Err(_) => {
                let output = Command::new(std::env::current_exe().unwrap()).args(me).env(ROUND, "first").output().unwrap();
                assert!(output.status.success(), "{output:?}");
                assert!(String::from_utf8(output.stdout).unwrap().contains("<a-page>"));
            }
        }
    }
}
