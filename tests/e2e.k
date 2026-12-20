import std;
import pqc_poly from "..";

fn main() {
    // 01. FIPS 203 Compress/Decompress + ByteEncode/ByteDecode for d=1,4,5,10,11
    let c: i64[8] = [0, 1, 832, 1664, 1665, 2496, 3327, 3328];
    let r4 = pqc_poly::compress_poly(4, c);
    assert(r4.ok && r4.rc == 0 && r4.bitpack_lossless && r4.packed_bytes == 4 && r4.max_error <= r4.error_bound);
    let r10 = pqc_poly::compress_poly(10, c);
    assert(r10.ok && r10.bitpack_lossless && r10.packed_bytes == 10 && r10.max_error <= 2);
    let r11 = pqc_poly::compress_poly(11, c);
    assert(r11.ok && r11.bitpack_lossless && r11.max_error <= 1);

    // 02. Unsupported bit-width d and out-of-range coefficient rejected
    let bad_d = pqc_poly::compress_poly(7, c);
    assert(!bad_d.ok && bad_d.rc == 1);
    assert(pqc_poly::poly_diagnostic(bad_d.rc) == "unsupported FIPS 203 compression bit-width d (must be 1, 4, 5, 10, or 11)");

    var bad_c = c;
    bad_c[2] = 3329;
    let err_c = pqc_poly::compress_poly(10, bad_c);
    assert(!err_c.ok && err_c.rc == 2);

    // 03. Deterministic replay
    let r10_b = pqc_poly::compress_poly(10, c);
    assert(r10_b.ok && r10_b.max_error == r10.max_error && r10_b.decompressed[3] == r10.decompressed[3]);
    assert(pqc_poly::poly_diagnostic(2) == "polynomial coefficient outside canonical range [0, 3329)");
    assert(pqc_poly::poly_diagnostic(3) == "quantization roundtrip error exceeded theoretical bound");
    assert(pqc_poly::poly_diagnostic(99) == "unknown poly error");
    print("E2E OK");
}
