//! the library half of the crate, `main.rs` stays a thin wrapper so everything here is testable

pub mod error;
pub mod prelude;

use crate::prelude::*;

pub const CRATE_NAME: &str = env!("CARGO_PKG_NAME");

pub fn run() -> Result<()> {
    println!("{}", greet(CRATE_NAME)?);

    Ok(())
}

pub fn greet(name: &str) -> Result<String> {
    let name = name.trim();
    if name.is_empty() {
        return Err(Error::Generic("can't greet an empty name".into()));
    }

    Ok(format!("hello from {name}"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn greets() {
        assert_eq!(greet(" ferris ").unwrap(), "hello from ferris");
    }

    #[test]
    fn rejects_empty_names() {
        assert!(matches!(greet("  "), Err(Error::Generic(_))));
    }
}
