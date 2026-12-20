namespace linalg_gmres_core;

import std;
import math;

fn norm2(v: const f64[:], n: i64) -> f64 {
    var s = 0.0;
    for i in 0..n { s += v[i] * v[i]; }
    return sqrt(s);
}
