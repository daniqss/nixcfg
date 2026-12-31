mod args;
mod error;

use std::{
    io::{self, Write},
    process::ExitCode,
};

use crate::{args::Action, error::Result};

fn main() -> ExitCode {
    match run() {
        Ok(()) => ExitCode::SUCCESS,
        Err(err @ error::Error::Usage(_)) => {
            eprintln!("error: {err}\n{}", args::USAGE);
            ExitCode::from(2)
        }
        Err(err) => {
            eprintln!("error: {err}");
            ExitCode::FAILURE
        }
    }
}

fn run() -> Result<()> {
    // lock stdout once instead of per println!
    let mut out = io::stdout().lock();

    match args::parse(std::env::args().skip(1))? {
        Action::Help => writeln!(out, "{}", args::USAGE)?,
        Action::Version => writeln!(out, "{} {}", env!("CARGO_PKG_NAME"), env!("CARGO_PKG_VERSION"))?,
        Action::Greet { name, times } => {
            for _ in 0..times {
                writeln!(out, "hello, {name}!")?;
            }
        }
    }

    Ok(())
}
