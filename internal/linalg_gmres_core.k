namespace linalg_gmres_core;

import std;
import math;

inline fn norm2(v: const f64[:], n: i64) -> f64 {
    let lim = if n < v.len { n } else { v.len };
    var s = 0.0;
    for i in 0..lim { s += v[i] * v[i]; }
    return sqrt(s);
}
