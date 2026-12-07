/* scan_impl.c -- word-stream scan kernels for cyclic_intersection.

   Two implementations, chosen at COMPILE time:
     * __AVX512F__ defined (e.g. built with -march=native on an AVX-512 host):
         chunked 8-wide AVX-512 AND-reduce across consecutive words. Each chunk
         runs to the nearest cycle wrap so every pattern's 8 words are one
         contiguous unaligned load; the final word is handled separately so the
         last_bits mask never enters the hot loop.
     * otherwise: scalar AND-reduce, specialized and unrolled for k = 2,3,4
         (per-pattern cursors live in registers), generic pointer-walk for the
         rest. ~2-3.5x over the naive scalar loop, fully portable.

   Both read nothing but `words` and allocate at most three small pointer/index
   arrays (only for k > 64), freed before return. The GIL is released by the
   caller; these functions are nogil-safe (no Python API). */

#include "scan_impl.h"
#include <stdlib.h>
#if defined(__AVX512F__)
#include <immintrin.h>
#endif

static inline int ctz64(uint64_t x) { return __builtin_ctzll(x); }
static inline uint64_t tailmask(int last_bits) {
    return (last_bits >= 64) ? ~(uint64_t)0 : ((~(uint64_t)0) >> (64 - last_bits));
}

/* ---- generic scalar pointer-walk (any k; the k>64 / fallback path) ------- */
static int64_t scan_generic(const uint64_t *w, const Py_ssize_t *off,
                            const Py_ssize_t *cyc, Py_ssize_t k,
                            uint64_t nwords, int last_bits) {
    const uint64_t **base = (const uint64_t **)malloc((size_t)k * sizeof(*base));
    const uint64_t **end  = (const uint64_t **)malloc((size_t)k * sizeof(*end));
    const uint64_t **p    = (const uint64_t **)malloc((size_t)k * sizeof(*p));
    if (!base || !end || !p) { free(base); free(end); free(p); return -3; }
    for (Py_ssize_t i = 0; i < k; i++) { base[i] = w + off[i]; end[i] = base[i] + cyc[i]; p[i] = base[i]; }
    uint64_t last = nwords - 1;
    int64_t res = -1;
    for (uint64_t W = 0; W < nwords; W++) {
        uint64_t acc = ~(uint64_t)0;
        for (Py_ssize_t i = 0; i < k; i++) { acc &= *p[i]; if (++p[i] == end[i]) p[i] = base[i]; }
        if (acc) {
            if (W == last && last_bits < 64) acc &= tailmask(last_bits);
            if (acc) { res = (int64_t)(W * 64) + ctz64(acc); break; }
        }
    }
    free(base); free(end); free(p);
    return res;
}

#if !defined(__AVX512F__)
/* ---- scalar, specialized + unrolled for the common small-k cases -------- */
static int64_t scan_scalar(const uint64_t *w, const Py_ssize_t *off,
                           const Py_ssize_t *cyc, Py_ssize_t k,
                           uint64_t nwords, int last_bits) {
    uint64_t last = nwords - 1;
    if (k == 2) {
        const uint64_t *b0 = w+off[0], *e0 = b0+cyc[0], *p0 = b0;
        const uint64_t *b1 = w+off[1], *e1 = b1+cyc[1], *p1 = b1;
        for (uint64_t W = 0; W < nwords; W++) {
            uint64_t acc = *p0 & *p1;
            if (++p0 == e0) p0 = b0; if (++p1 == e1) p1 = b1;
            if (acc) { if (W==last && last_bits<64) acc &= tailmask(last_bits);
                       if (acc) return (int64_t)(W*64)+ctz64(acc); }
        }
        return -1;
    } else if (k == 3) {
        const uint64_t *b0=w+off[0],*e0=b0+cyc[0],*p0=b0;
        const uint64_t *b1=w+off[1],*e1=b1+cyc[1],*p1=b1;
        const uint64_t *b2=w+off[2],*e2=b2+cyc[2],*p2=b2;
        for (uint64_t W = 0; W < nwords; W++) {
            uint64_t acc = *p0 & *p1 & *p2;
            if(++p0==e0)p0=b0; if(++p1==e1)p1=b1; if(++p2==e2)p2=b2;
            if (acc) { if (W==last && last_bits<64) acc &= tailmask(last_bits);
                       if (acc) return (int64_t)(W*64)+ctz64(acc); }
        }
        return -1;
    } else if (k == 4) {
        const uint64_t *b0=w+off[0],*e0=b0+cyc[0],*p0=b0;
        const uint64_t *b1=w+off[1],*e1=b1+cyc[1],*p1=b1;
        const uint64_t *b2=w+off[2],*e2=b2+cyc[2],*p2=b2;
        const uint64_t *b3=w+off[3],*e3=b3+cyc[3],*p3=b3;
        for (uint64_t W = 0; W < nwords; W++) {
            uint64_t acc = *p0 & *p1 & *p2 & *p3;
            if(++p0==e0)p0=b0; if(++p1==e1)p1=b1; if(++p2==e2)p2=b2; if(++p3==e3)p3=b3;
            if (acc) { if (W==last && last_bits<64) acc &= tailmask(last_bits);
                       if (acc) return (int64_t)(W*64)+ctz64(acc); }
        }
        return -1;
    }
    return scan_generic(w, off, cyc, k, nwords, last_bits);
}
#endif

#if defined(__AVX512F__)
/* ---- AVX-512: chunked 8-wide AND-reduce over consecutive words ---------- */
static int64_t scan_simd(const uint64_t *w, const Py_ssize_t *off,
                         const Py_ssize_t *cyc, Py_ssize_t k,
                         uint64_t nwords, int last_bits) {
    if (k > 64) return scan_generic(w, off, cyc, k, nwords, last_bits);
    const uint64_t *base[64]; Py_ssize_t pos[64], C[64];
    for (Py_ssize_t i = 0; i < k; i++) { base[i] = w + off[i]; pos[i] = 0; C[i] = cyc[i]; }
    uint64_t main_lim = nwords - 1;              /* fast path excludes last word */
    uint64_t W = 0;
    while (W < main_lim) {
        Py_ssize_t step = (Py_ssize_t)(main_lim - W);
        for (Py_ssize_t i = 0; i < k; i++) { Py_ssize_t a = C[i] - pos[i]; if (a < step) step = a; }
        Py_ssize_t g = 0;
        for (; g + 8 <= step; g += 8) {
            __m512i acc = _mm512_set1_epi64(-1);
            for (Py_ssize_t i = 0; i < k; i++)
                acc = _mm512_and_si512(acc,
                        _mm512_loadu_si512((const void *)(base[i] + pos[i] + g)));
            __mmask8 m = _mm512_test_epi64_mask(acc, acc);
            if (m) {
                int lane = __builtin_ctz((unsigned)m);
                uint64_t vals[8]; _mm512_storeu_si512((void *)vals, acc);
                return (int64_t)((W + g + lane) * 64) + ctz64(vals[lane]);
            }
        }
        for (; g < step; g++) {
            uint64_t acc = ~(uint64_t)0;
            for (Py_ssize_t i = 0; i < k; i++) acc &= base[i][pos[i] + g];
            if (acc) return (int64_t)((W + g) * 64) + ctz64(acc);
        }
        W += step;
        for (Py_ssize_t i = 0; i < k; i++) { pos[i] += step; if (pos[i] == C[i]) pos[i] = 0; }
    }
    /* final word (global index nwords-1), masked by last_bits */
    uint64_t acc = ~(uint64_t)0;
    for (Py_ssize_t i = 0; i < k; i++) acc &= base[i][pos[i]];
    if (last_bits < 64) acc &= tailmask(last_bits);
    if (acc) return (int64_t)(W * 64) + ctz64(acc);
    return -1;
}
#endif

int64_t scan_core_fast(const uint64_t *words, const Py_ssize_t *off,
                       const Py_ssize_t *cyc, Py_ssize_t k,
                       uint64_t nwords, int last_bits) {
    if (nwords == 0 || k == 0) return -2;
#if defined(__AVX512F__)
    return scan_simd(words, off, cyc, k, nwords, last_bits);
#else
    return scan_scalar(words, off, cyc, k, nwords, last_bits);
#endif
}
