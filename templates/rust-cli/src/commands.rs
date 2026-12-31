use std::{fs, path::Path};

use crate::error::{Error, Result};

pub fn greet(name: &str, times: u8) -> Result<Vec<String>> {
    if times == 0 {
        return Err(Error::Generic("--times has to be at least 1".into()));
    }

    Ok((0..times).map(|_| format!("hello, {name}!")).collect())
}

#[derive(Debug, PartialEq, Eq)]
pub struct Counts {
    pub lines: usize,
    pub words: usize,
    pub bytes: usize,
}

pub fn count(path: &Path) -> Result<Counts> {
    let text = fs::read_to_string(path).map_err(|source| Error::Read {
        path: path.to_owned(),
        source,
    })?;

    Ok(count_str(&text))
}

fn count_str(text: &str) -> Counts {
    Counts {
        lines: text.lines().count(),
        words: text.split_whitespace().count(),
        bytes: text.len(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn greets_n_times() {
        assert_eq!(greet("ferris", 2).unwrap(), ["hello, ferris!", "hello, ferris!"]);
        assert!(greet("ferris", 0).is_err());
    }

    #[test]
    fn counts() {
        assert_eq!(
            count_str("one two\nthree\n"),
            Counts {
                lines: 2,
                words: 3,
                bytes: 14
            }
        );
    }

    #[test]
    fn missing_file_names_the_path() {
        let err = count(Path::new("/does/not/exist")).unwrap_err();
        assert_eq!(err.to_string(), "can't read /does/not/exist");
    }
}
