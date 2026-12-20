namespace pqc_poly;

import std;
import .internal.pqc_poly_core;

struct PolyCompressResult {
    ok:               bool   = false,
    rc:               i64    = 0,
    packed_bytes:     i64    = 0,
    max_error:        i64    = 0,
    error_bound:      i64    = 0,
    bitpack_lossless: bool   = false,
    decompressed:     i64[8] = [0; 8],
}

fn poly_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported FIPS 203 compression bit-width d (must be 1, 4, 5, 10, or 11)"; }
    if rc == 2 { return "polynomial coefficient outside canonical range [0, 3329)"; }
    if rc == 3 { return "quantization roundtrip error exceeded theoretical bound"; }
    return "unknown poly error";
}

// Compress -> ByteEncode_d -> ByteDecode_d -> Decompress roundtrip with exact error bound check
fn compress_poly(d: i64, coeffs: i64[8]) -> PolyCompressResult {
    if !pqc_poly_core::valid_d(d) {
        return PolyCompressResult { ok: false, rc: 1, .. };
    }
    for i in 0..8 {
        if coeffs[i] < 0 || coeffs[i] >= pqc_poly_core::Q {
            return PolyCompressResult { ok: false, rc: 2, .. };
        }
    }
    var comp: i64[8] = [0; 8];
    for i in 0..8 {
        comp[i] = pqc_poly_core::compress_d(coeffs[i], d);
    }
    let packed = pqc_poly_core::byte_encode8(comp, d);
    let unpacked = pqc_poly_core::byte_decode8(packed, d);
    var lossless = true;
    var decomp:  i64[8] = [0; 8];
    var max_err: i64    = 0;
    for i in 0..8 {
        if unpacked[i] != comp[i] { lossless = false; }
        decomp[i] = pqc_poly_core::decompress_d(unpacked[i], d);
        let err = pqc_poly_core::circ_dist(coeffs[i], decomp[i]);
        if err > max_err { max_err = err; }
    }
    let bound = pqc_poly_core::error_bound(d);
    if max_err > bound {
        return PolyCompressResult { ok: false, rc: 3, packed_bytes: d, max_error: max_err, error_bound: bound, bitpack_lossless: lossless, decompressed: decomp };
    }
    return PolyCompressResult {
        ok:               lossless,
        rc:               if lossless { 0 } else { 3 },
        packed_bytes:     d,
        max_error:        max_err,
        error_bound:      bound,
        bitpack_lossless: lossless,
        decompressed:     decomp,
    };
}
