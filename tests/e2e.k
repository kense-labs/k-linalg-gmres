import std;
import math;
import linalg_gmres from "..";

fn main() {
    let a = [2.0, 1.0, 0.0, 3.0];
    let b = [5.0, 6.0];
    let r = linalg_gmres::minimize_residual(a[..], b[..], 2, 5, 1.0e-10);
    assert(r.ok && r.residual <= 1.0e-10 && abs(r.x[0] - 1.5) < 1.0e-9 && abs(r.x[1] - 2.0) < 1.0e-9);

    let sing = [0.0, 0.0, 0.0, 0.0];
    let bad = linalg_gmres::minimize_residual(sing[..], b[..], 2, 2, 1.0e-8);
    assert(!bad.ok && bad.rc == 3);
    assert(linalg_gmres::gmres_diagnostic(bad.rc) == "gmres failed to converge");

    let a3 = [3.0, 0.0, 1.0, 0.0, 2.0, 0.0, 0.0, 1.0, 4.0];
    let b3 = [7.0, 4.0, 6.0];
    let r3 = linalg_gmres::minimize_residual(a3[..], b3[..], 3, 4, 1.0e-10);
    assert(r3.ok && abs(r3.x[1] - 2.0) < 1.0e-9);
    print("E2E OK");
}
