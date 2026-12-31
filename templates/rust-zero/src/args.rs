//! a tiny argument parser, enough for a handful of flags

use crate::error::{Error, Result};

pub const USAGE: &str = "usage: rust_zero [-h|--help] [-V|--version] [-n|--times N] [NAME]";

#[derive(Debug, PartialEq, Eq)]
pub enum Action {
    Help,
    Version,
    Greet { name: String, times: u32 },
}

pub fn parse(args: impl IntoIterator<Item = String>) -> Result<Action> {
    let mut args = args.into_iter();
    let mut name = None;
    let mut times = 1;

    while let Some(arg) = args.next() {
        match arg.as_str() {
            "-h" | "--help" => return Ok(Action::Help),
            "-V" | "--version" => return Ok(Action::Version),
            "-n" | "--times" => {
                let value = args
                    .next()
                    .ok_or_else(|| Error::Usage(format!("{arg} needs a value")))?;
                times = value
                    .parse()
                    .map_err(|_| Error::Usage(format!("{arg} wants a number, got {value:?}")))?;
            }
            flag if flag.starts_with('-') => return Err(Error::Usage(format!("unknown flag {flag}"))),
            _ if name.is_some() => return Err(Error::Usage(format!("unexpected argument {arg:?}"))),
            _ => name = Some(arg),
        }
    }

    Ok(Action::Greet {
        name: name.unwrap_or_else(|| "world".into()),
        times,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn parse_strs(args: &[&str]) -> Result<Action> { parse(args.iter().map(ToString::to_string)) }

    #[test]
    fn defaults() {
        assert_eq!(
            parse_strs(&[]).unwrap(),
            Action::Greet {
                name: "world".into(),
                times: 1
            }
        );
    }

    #[test]
    fn flags() {
        assert_eq!(
            parse_strs(&["-n", "3", "ferris"]).unwrap(),
            Action::Greet {
                name: "ferris".into(),
                times: 3
            }
        );
        assert_eq!(parse_strs(&["ferris", "--help"]).unwrap(), Action::Help);
    }

    #[test]
    fn errors() {
        assert!(matches!(parse_strs(&["-n"]), Err(Error::Usage(_))));
        assert!(matches!(parse_strs(&["-n", "lots"]), Err(Error::Usage(_))));
        assert!(matches!(parse_strs(&["--nope"]), Err(Error::Usage(_))));
        assert!(matches!(parse_strs(&["a", "b"]), Err(Error::Usage(_))));
    }
}
