use std::path::PathBuf;

use clap::{Parser, Subcommand};

/// a small clap cli, rename me
#[derive(Parser, Debug)]
#[command(version, about)]
pub struct Cli {
    /// print more, repeat for even more (-vv)
    #[arg(short, long, action = clap::ArgAction::Count, global = true)]
    pub verbose: u8,

    #[command(subcommand)]
    pub command: Command,
}

#[derive(Subcommand, Debug)]
pub enum Command {
    /// greet someone
    Greet {
        /// who to greet
        #[arg(default_value = "world")]
        name: String,

        /// how many times
        #[arg(short, long, default_value_t = 1)]
        times: u8,
    },

    /// count the lines, words and bytes of a file
    Count {
        /// the file to read
        path: PathBuf,
    },
}

#[cfg(test)]
mod tests {
    use clap::CommandFactory;

    use super::*;

    #[test]
    fn cli_is_well_formed() { Cli::command().debug_assert() }

    #[test]
    fn parses_greet() {
        let cli = Cli::try_parse_from(["rust_cli", "-v", "greet", "ferris", "--times", "2"]).unwrap();
        assert_eq!(cli.verbose, 1);
        assert!(matches!(cli.command, Command::Greet { name, times: 2 } if name == "ferris"));
    }
}
