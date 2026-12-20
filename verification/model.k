import std;
import pqc_poly from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let ds: i64[7] = [0, 1, 4, 5, 10, 11, 12];
    var idx: i64 = 0;
    for di in 0..7 {
        let d = ds[di];
        let valid_d = d == 1 || d == 4 || d == 5 || d == 10 || d == 11;
        for pat in 0..4 {
            for oob in 0..2 {
                var c: i64[8] = [0; 8];
                for i in 0..8 {
                    c[i] = (i * (pat * 389 + 113) + pat * 701 + di * 53) % 3329;
                }
                if oob == 1 { c[pat] = 3329; }
                let res = pqc_poly::compress_poly(d, c);
                let exp = valid_d && oob == 0;
                let post = if exp {
                    res.rc == 0 && res.bitpack_lossless && res.packed_bytes == d && res.max_error <= res.error_bound
                } else if !valid_d {
                    res.rc == 1
                } else {
                    res.rc == 2
                };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
