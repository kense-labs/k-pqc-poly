namespace pqc_poly_core;

import std;

let Q: i64 = 3329;

inline fn valid_d(d: i64) -> bool {
    return d == 1 || d == 4 || d == 5 || d == 10 || d == 11;
}

// FIPS 203 Compress_d(x) = round((2^d / q) * x) mod 2^d via exact Barrett multiply (0 divs)
inline fn compress_d(x: i64, d: i64) -> i64 {
    let num = (x << (d + 1)) + 3329;
    let mask = (1 << d) - 1;
    return ((num * 10321340) >> 36) & mask;
}

// FIPS 203 Decompress_d(y) = round((q / 2^d) * y) = (y * q + 2^(d-1)) >> d
inline fn decompress_d(y: i64, d: i64) -> i64 {
    return (y * 3329 + (1 << (d - 1))) >> d;
}

// Branchless circular distance in Z_q for canonical a, b in [0, 3329) (0 divs)
inline fn circ_dist(a: i64, b: i64) -> i64 {
    var d1 = a - b;
    d1 += if d1 < 0 { 3329 } else { 0 };
    let d2 = 3329 - d1;
    return if d1 < d2 { d1 } else { d2 };
}

// Theoretical maximum quantization error bound: ceil(q / 2^(d+1))
inline fn error_bound(d: i64) -> i64 {
    return (3329 + (1 << d)) >> (d + 1);
}

// Word-packed FIPS 203 ByteEncode_d for 8 coefficients (8 iterations instead of 8*d, 0 divs, 0 BCE)
inline fn byte_encode8(vals: i64[8], d: i64) -> u8[16] {
    var lo:      u64 = 0;
    var hi:      u64 = 0;
    var bit_pos: i64 = 0;
    for i in 0..8 {
        let v = vals[i] as u64;
        if bit_pos < 64 {
            lo |= v << bit_pos;
        }
        if bit_pos + d > 64 {
            hi |= if bit_pos >= 64 { v << (bit_pos - 64) } else { v >> (64 - bit_pos) };
        }
        bit_pos += d;
    }
    var out: u8[16] = [0; 16];
    for j in 0..8 {
        let sh = j << 3;
        out[j] = ((lo >> sh) & 0xFF) as! u8;
        out[j + 8] = ((hi >> sh) & 0xFF) as! u8;
    }
    return out;
}

// Word-packed FIPS 203 ByteDecode_d for 8 coefficients (8 iterations instead of 8*d, 0 divs, 0 BCE)
inline fn byte_decode8(buf: u8[16], d: i64) -> i64[8] {
    var lo: u64 = 0;
    var hi: u64 = 0;
    for j in 0..8 {
        let sh = j << 3;
        lo |= (buf[j] as u64) << sh;
        hi |= (buf[j + 8] as u64) << sh;
    }
    let mask = ((1 as u64) << d) - 1;
    var vals:    i64[8] = [0; 8];
    var bit_pos: i64    = 0;
    for i in 0..8 {
        var v: u64 = 0;
        if bit_pos < 64 {
            v = lo >> bit_pos;
            if bit_pos + d > 64 {
                v |= hi << (64 - bit_pos);
            }
        } else {
            v = hi >> (bit_pos - 64);
        }
        vals[i] = (v & mask) as i64;
        bit_pos += d;
    }
    return vals;
}
