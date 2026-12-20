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

fn gmres_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid solver parameters"; }
    if rc == 2 { return "input dimension mismatch"; }
    return "gmres failed to converge";
}

fn minimize_residual(a: const f64[:], b: const f64[:], n: i64, max_iter: i64, tol: f64) -> GmresResult {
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
    // Krylov basis V: (m+1) x n, Hessenberg H: (m+1) x m
    var v:  f64[30] = [0.0; 30];
    var h:  f64[36] = [0.0; 36];
    var cs: f64[6]  = [0.0; 6];
    var sn: f64[6]  = [0.0; 6];
    var g:  f64[6]  = [0.0; 6];
    g[0] = beta;
    for i in 0..n { v[i] = b[i] / beta; }

    var k_used: i64 = 0;
    for j in 0..m {
        var w: f64[5] = [0.0; 5];
        for r in 0..n {
            var acc = 0.0;
            for c in 0..n { acc += a[r * n + c] * v[j * n + c]; }
            w[r] = acc;
        }
        for i in 0..(j + 1) {
            var dot = 0.0;
            for r in 0..n { dot += w[r] * v[i * n + r]; }
            h[i * 6 + j] = dot;
            for r in 0..n { w[r] -= dot * v[i * n + r]; }
        }
        let wn = linalg_gmres_core::norm2(w[..], n);
        h[(j + 1) * 6 + j] = wn;
        if wn > 1.0e-13 {
            for r in 0..n { v[(j + 1) * n + r] = w[r] / wn; }
        }
        for i in 0..j {
            let tmp = cs[i] * h[i * 6 + j] + sn[i] * h[(i + 1) * 6 + j];
            h[(i + 1) * 6 + j] = -sn[i] * h[i * 6 + j] + cs[i] * h[(i + 1) * 6 + j];
            h[i * 6 + j] = tmp;
        }
        let hjj = h[j * 6 + j];
        let hj1 = h[(j + 1) * 6 + j];
        let denom = sqrt(hjj * hjj + hj1 * hj1);
        if denom < 1.0e-14 {
            return GmresResult { ok: false, rc: 3, iters: j + 1, residual: abs(g[j]), .. };
        }
        cs[j] = hjj / denom;
        sn[j] = hj1 / denom;
        h[j * 6 + j] = denom;
        h[(j + 1) * 6 + j] = 0.0;
        let gj = g[j];
        g[j] = cs[j] * gj;
        g[j + 1] = -sn[j] * gj;
        k_used = j + 1;
        out.iters = k_used;
        out.residual = abs(g[j + 1]);
        if out.residual <= tol { break; }
    }
    if out.residual > tol {
        out.ok = false;
        out.rc = 3;
        return out;
    }
    var y: f64[5] = [0.0; 5];
    var i = k_used - 1;
    while i >= 0 {
        var s = g[i];
        for j in (i + 1)..k_used { s -= h[i * 6 + j] * y[j]; }
        if abs(h[i * 6 + i]) < 1.0e-14 {
            return GmresResult { ok: false, rc: 3, .. };
        }
        y[i] = s / h[i * 6 + i];
        i -= 1;
    }
    for r in 0..n {
        var acc = 0.0;
        for j in 0..k_used { acc += v[j * n + r] * y[j]; }
        out.x[r] = acc;
    }
    out.ok = true;
    out.rc = 0;
    return out;
}
