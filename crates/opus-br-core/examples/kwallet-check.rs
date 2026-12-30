//! Developer tool: is KWallet reachable? (read-only: does not open the wallet)
fn main() {
    println!("KWallet available: {}", opus_br_core::kwallet::KWallet::available());
}
