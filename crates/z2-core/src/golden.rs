//! Golden-trace comparison shared by port tests (format: docs/GOLDEN.md).

use core::fmt;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ExpectedFrame {
    pub frame: u64,
    pub input: u8,
    pub digest: u64,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Diff {
    pub frame: u64,
    pub input: u8,
    pub expected: u64,
    pub actual: u64,
}

impl fmt::Display for Diff {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(
            f,
            "first diff at frame {} (input {:#04x}): expected digest {:#018x}, actual {:#018x}",
            self.frame, self.input, self.expected, self.actual
        )
    }
}

/// Returns `Err(first_diff)` on mismatch or length difference.
pub fn compare(expected: &[ExpectedFrame], actual: &[ExpectedFrame]) -> Result<(), Diff> {
    let n = expected.len().min(actual.len());
    for i in 0..n {
        let (e, a) = (expected[i], actual[i]);
        if e != a {
            return Err(Diff {
                frame: e.frame,
                input: e.input,
                expected: e.digest,
                actual: a.digest,
            });
        }
    }
    if expected.len() != actual.len() {
        let (e, a) = (expected.get(n), actual.get(n));
        return Err(Diff {
            frame: e.map_or(a.map_or(n as u64, |x| x.frame), |x| x.frame),
            input: e.map_or(a.map_or(0, |x| x.input), |x| x.input),
            expected: e.map_or(0, |x| x.digest),
            actual: a.map_or(0, |x| x.digest),
        });
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn fr(frame: u64, digest: u64) -> ExpectedFrame {
        ExpectedFrame {
            frame,
            input: 0,
            digest,
        }
    }

    #[test]
    fn equal_traces_pass() {
        assert!(compare(&[fr(0, 1), fr(1, 2)], &[fr(0, 1), fr(1, 2)]).is_ok());
    }

    #[test]
    fn first_diff_is_reported() {
        let err = compare(
            &[fr(0, 1), fr(1, 2), fr(2, 99)],
            &[fr(0, 1), fr(1, 2), fr(2, 3)],
        )
        .unwrap_err();
        assert_eq!(err.frame, 2);
        assert_eq!(err.expected, 99);
        assert_eq!(err.actual, 3);
        assert!(err.to_string().contains("frame 2"));
    }

    #[test]
    fn length_mismatch_is_a_diff() {
        assert!(compare(&[fr(0, 1)], &[fr(0, 1), fr(1, 2)]).is_err());
        assert!(compare(&[fr(0, 1), fr(1, 2)], &[fr(0, 1)]).is_err());
    }
}
