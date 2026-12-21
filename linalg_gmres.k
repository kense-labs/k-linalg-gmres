namespace linalg_gmres;

import std;
import math;
import .internal.linalg_gmres_core;

struct GmresResult {
    ok:       bool   = false,
    rc:       i64    = 0,
    iters:    i64    = 0,
    residual: f64    = 0.0,
    x:        f64[5] = [0.0; 5],
}

inline fn gmres_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid solver parameters"; }
    if rc == 2 { return "input dimension mismatch"; }
    return "gmres failed to converge";
}

inline fn minimize_residual(a: const f64[:], b: const f64[:], n: i64, max_iter: i64, tol: f64) -> GmresResult {
    if n < 1 || n > 5 || max_iter < 1 || tol <= 0.0 {
        return GmresResult { ok: false, rc: 1, .. };
    }
    if a.len != n * n || b.len != n {
        return GmresResult { ok: false, rc: 2, .. };
    }
    let m = if max_iter < n { max_iter } else { n };
    var out = GmresResult { .. };
    let beta = linalg_gmres_core::norm2(b, n);
    if beta <= tol {
        out.ok = true;
        out.residual = beta;
        return out;
    }
    var am: f64[32] = [0.0; 32];
    for idx in 0..a.len { am[idx & 31] = a[idx]; }
    var v:  f64[32] = [0.0; 32];
    var h:  f64[64] = [0.0; 64];
    var cs: f64[8]  = [0.0; 8];
    var sn: f64[8]  = [0.0; 8];
    var g:  f64[8]  = [0.0; 8];
    g[0] = beta;
    for i in 0..n { v[i] = b[i] / beta; }

    var k_used: i64 = 0;
    for j in 0..m {
        var w: f64[8] = [0.0; 8];
        let jn = j * n;
        for r in 0..n {
            let rn = r * n;
            var acc = 0.0;
            for c in 0..n { acc += am[(rn + c) & 31] * v[(jn + c) & 31]; }
            w[r] = acc;
        }
        for i in 0..(j + 1) {
            let in_off = i * n;
            var dot = 0.0;
            for r in 0..n { dot += w[r] * v[(in_off + r) & 31]; }
            h[((i << 3) + j) & 63] = dot;
            for r in 0..n { w[r] -= dot * v[(in_off + r) & 31]; }
        }
        let wn = linalg_gmres_core::norm2(w[..], n);
        h[(((j + 1) << 3) + j) & 63] = wn;
        if wn > 1.0e-13 {
            let j1n = (j + 1) * n;
            for r in 0..n { v[(j1n + r) & 31] = w[r] / wn; }
        }
        for i in 0..j {
            let hij = h[((i << 3) + j) & 63];
            let hi1j = h[(((i + 1) << 3) + j) & 63];
            let tmp = cs[i & 7] * hij + sn[i & 7] * hi1j;
            h[(((i + 1) << 3) + j) & 63] = -sn[i & 7] * hij + cs[i & 7] * hi1j;
            h[((i << 3) + j) & 63] = tmp;
        }
        let hjj = h[((j << 3) + j) & 63];
        let hj1 = h[(((j + 1) << 3) + j) & 63];
        let denom = sqrt(hjj * hjj + hj1 * hj1);
        if denom < 1.0e-14 {
            return GmresResult { ok: false, rc: 3, iters: j + 1, residual: abs(g[j & 7]), .. };
        }
        cs[j & 7] = hjj / denom;
        sn[j & 7] = hj1 / denom;
        h[((j << 3) + j) & 63] = denom;
        h[(((j + 1) << 3) + j) & 63] = 0.0;
        let gj = g[j & 7];
        g[j & 7] = cs[j & 7] * gj;
        g[(j + 1) & 7] = -sn[j & 7] * gj;
        k_used = j + 1;
        out.iters = k_used;
        out.residual = abs(g[(j + 1) & 7]);
        if out.residual <= tol { break; }
    }
    if out.residual > tol {
        out.ok = false;
        out.rc = 3;
        return out;
    }
    var y: f64[8] = [0.0; 8];
    var i = k_used - 1;
    while i >= 0 {
        var s = g[i & 7];
        let row8 = i << 3;
        for j in (i + 1)..k_used { s -= h[(row8 + j) & 63] * y[j & 7]; }
        y[i & 7] = s / h[(row8 + i) & 63];
        i -= 1;
    }
    for r in 0..n {
        var acc = 0.0;
        for j in 0..k_used { acc += v[(j * n + r) & 31] * y[j & 7]; }
        out.x[r] = acc;
    }
    out.ok = true;
    out.rc = 0;
    return out;
}
