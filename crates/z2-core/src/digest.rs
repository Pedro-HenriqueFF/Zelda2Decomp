//! Deterministic FNV-1a 64-bit digest (format: docs/GOLDEN.md).
//!
//! `std`'s `DefaultHasher` is not stable across runs/processes, so golden
//! traces use this explicit function. `z2-nes` carries an identical copy for
//! reference-emulator traces; the known-vector tests in both crates pin them
//! to the same values.

const OFFSET_BASIS: u64 = 0xcbf2_9ce4_8422_2325;
const PRIME: u64 = 0x0000_0100_0000_01b3;

pub fn fnv1a64(data: &[u8]) -> u64 {
    let mut hash = OFFSET_BASIS;
    for byte in data {
        hash ^= u64::from(*byte);
        hash = hash.wrapping_mul(PRIME);
    }
    hash
}

/// Digest that also mixes in the length, so trailing zero-run differences
/// between different-sized regions cannot alias.
pub fn fnv1a64_tagged(tag: u8, data: &[u8]) -> u64 {
    let mut hash = OFFSET_BASIS ^ u64::from(tag);
    for byte in data {
        hash ^= u64::from(*byte);
        hash = hash.wrapping_mul(PRIME);
    }
    hash ^ (data.len() as u64).wrapping_mul(PRIME)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn known_vectors() {
        // Published FNV-1a 64 vectors.
        assert_eq!(fnv1a64(b""), 0xcbf2_9ce4_8422_2325);
        assert_eq!(fnv1a64(b"a"), 0xaf63_dc4c_8601_ec8c);
        assert_eq!(fnv1a64(b"foobar"), 0x8594_4171_f739_67e8);
    }

    #[test]
    fn tagged_differs_by_tag_and_length() {
        assert_ne!(fnv1a64_tagged(1, b"ab"), fnv1a64_tagged(2, b"ab"));
        assert_ne!(fnv1a64_tagged(1, b"ab"), fnv1a64_tagged(1, b"ab\0"));
    }
}
