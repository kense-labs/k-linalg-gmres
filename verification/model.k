import std;
import math;
import linalg_gmres from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ns = [0, 1, 2, 5];
    for ni in 0..4 {
        let n = ns[ni];
        for zero_mat in 0..2 {
            for rhs_v in 1..4 {
                let nn = if n < 1 { 1 } else { n };
                var a: f64[>..] = [];
                var b: f64[>..] = [];
                for r in 0..nn {
                    for c in 0..nn {
                        if zero_mat == 1 {
                            a.push(0.0);
                        } else if r == c {
                            a.push(2.0);
                        } else if c == r + 1 {
                            a.push(0.5);
                        } else {
                            a.push(0.0);
                        }
                    }
                    b.push((rhs_v * 2) * 1.0);
                }
                let res = linalg_gmres::minimize_residual(a[..], b[..], n, 8, 1.0e-9);
                let exp = n >= 1 && n <= 5 && zero_mat == 0;
                let post = if exp {
                    res.rc == 0 && res.residual <= 1.0e-9 && res.iters >= 1
                } else {
                    res.rc > 0
                };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
