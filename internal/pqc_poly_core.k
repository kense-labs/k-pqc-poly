namespace pqc_poly_core;

import std;

let Q: i64 = 3329;

fn valid_d(d: i64) -> bool {
    return d == 1 || d == 4 || d == 5 || d == 10 || d == 11;
}

// FIPS 203 Compress_d(x) = round((2^d / q) * x) mod 2^d = ((x * 2^(d+1) + q) / (2*q)) mod 2^d
fn compress_d(x: i64, d: i64) -> i64 {
    let shift = 1 << (d + 1);
    let mask = (1 << d) - 1;
    return ((x * shift + Q) / (2 * Q)) & mask;
}

// FIPS 203 Decompress_d(y) = round((q / 2^d) * y) = (y * q + 2^(d-1)) >> d
fn decompress_d(y: i64, d: i64) -> i64 {
    return (y * Q + (1 << (d - 1))) >> d;
}

// Circular distance in Z_q
fn circ_dist(a: i64, b: i64) -> i64 {
    var d1 = (a - b) % Q;
    if d1 < 0 { d1 += Q; }
    let d2 = Q - d1;
    return if d1 < d2 { d1 } else { d2 };
}

// Theoretical maximum quantization error bound: ceil(q / 2^(d+1)) = (q + 2^d) / 2^(d+1)
fn error_bound(d: i64) -> i64 {
    return (Q + (1 << d)) / (1 << (d + 1));
}

// FIPS 203 ByteEncode_d for 8 coefficients into d bytes (LSB-first bit stream)
fn byte_encode8(vals: i64[8], d: i64) -> u8[16] {
    var out:     u8[16] = [0; 16];
    var bit_pos: i64    = 0;
    for i in 0..8 {
        var v = vals[i];
        for _b in 0..d {
            if (v & 1) != 0 {
                out[bit_pos / 8] |= (1 << (bit_pos % 8)) as! u8;
            }
            v >>= 1;
            bit_pos += 1;
        }
    }
    return out;
}

// FIPS 203 ByteDecode_d for 8 coefficients from d bytes (LSB-first bit stream)
fn byte_decode8(buf: u8[16], d: i64) -> i64[8] {
    var vals:    i64[8] = [0; 8];
    var bit_pos: i64    = 0;
    for i in 0..8 {
        var v: i64 = 0;
        for b in 0..d {
            let bit = ((buf[bit_pos / 8] as i64) >> (bit_pos % 8)) & 1;
            v |= bit << b;
            bit_pos += 1;
        }
        vals[i] = v;
    }
    return vals;
}
