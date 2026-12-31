mod cli;
mod commands;
mod error;

use std::process::ExitCode;

use clap::Parser;

use crate::{
    cli::{Cli, Command},
    error::Result,
};

fn main() -> ExitCode {
    match run(Cli::parse()) {
        Ok(()) => ExitCode::SUCCESS,
        Err(err) => {
            eprintln!("error: {err}");
            // walk the source chain, so `Read` also says why the file couldn't be read
            let mut source = std::error::Error::source(&err);
            while let Some(cause) = source {
                eprintln!("  caused by: {cause}");
                source = cause.source();
            }
            ExitCode::FAILURE
        }
    }
}

fn run(cli: Cli) -> Result<()> {
    if cli.verbose > 0 {
        eprintln!("{cli:#?}");
    }

    match cli.command {
        Command::Greet { name, times } => commands::greet(&name, times)?
            .iter()
            .for_each(|line| println!("{line}")),
        Command::Count { path } => {
            let counts = commands::count(&path)?;
            println!(
                "{} {} {} {}",
                counts.lines,
                counts.words,
                counts.bytes,
                path.display()
            );
        }
    }

    Ok(())
}
