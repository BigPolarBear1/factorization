# cython: boundscheck=False, wraparound=False, cdivision=True, language_level=3
# Bit-optimized region tiling. Key fact: a period-P pattern's 64-bit WORD masks
# repeat every Pw = P/gcd(P,64) words. Precompute Pw masks (shift-free), then the
# region pass is pure load-and-AND, which auto-vectorizes.
import numpy as np
cimport numpy as cnp
from libc.stdint cimport uint64_t, int64_t
from libc.stdlib cimport malloc, free
from libc.string cimport memcpy

cdef extern from *:
    int __builtin_popcountll(unsigned long long) nogil
    int __builtin_ctzll(unsigned long long) nogil

cnp.import_array()

cdef int _gcd(int a, int b) nogil:
    while b:
        a, b = b, a % b
    return a


cdef uint64_t _extract(uint64_t* rep, int ph) nogil:
    cdef int wi = ph >> 6
    cdef int sh = ph & 63
    if sh == 0:
        return rep[wi]
    return (rep[wi] >> sh) | (rep[wi + 1] << (64 - sh))


def region_bitmap_fast(rows, int64_t offset, int64_t R, bint simd=True):
    """Shift-free tiling. simd=True tiles each constraint's word-mask to the full
    region (one contiguous &= loop the compiler vectorizes); simd=False uses a
    cyclic counter (no extra memory, scalar)."""
    cdef int64_t nwords = (R + 63) // 64
    cdef cnp.ndarray[uint64_t, ndim=1] bufarr = np.empty(nwords if nwords>0 else 1, dtype=np.uint64)
    cdef uint64_t* buf = <uint64_t*> bufarr.data
    cdef uint64_t full = <uint64_t>0xFFFFFFFFFFFFFFFF
    cdef int64_t w, j
    cdef int i, P, Pw, nw_rep, pos, g, ph, idx
    cdef int ncon = len(rows)
    cdef bint dead = False
    cdef uint64_t* rep
    cdef uint64_t* wm
    cdef uint64_t* tile
    cdef unsigned char[::1] rb
    if nwords <= 0:
        return bufarr[:0]
    for w in range(nwords):
        buf[w] = full

    for i in range(ncon):
        row = np.ascontiguousarray(np.asarray(rows[i]) != 0, dtype=np.uint8)
        P = row.shape[0]
        if P <= 0 or int(row.sum()) == 0:
            dead = True
            break
        g = _gcd(P, 64)
        Pw = P // g
        # build replicated bit buffer rep[0 .. P+64) = pattern[pos % P]
        nw_rep = (P + 128) // 64
        rep = <uint64_t*> malloc(nw_rep * sizeof(uint64_t))
        rb = row
        with nogil:
            for j in range(nw_rep):
                rep[j] = 0
            for pos in range(P + 64):
                if rb[pos % P]:
                    rep[pos >> 6] |= (<uint64_t>1) << (pos & 63)
        # precompute the Pw distinct word masks (shift done Pw times, not nwords)
        wm = <uint64_t*> malloc(Pw * sizeof(uint64_t))
        for j in range(Pw):
            ph = <int>((offset + 64 * j) % P)
            wm[j] = _extract(rep, ph)
        free(rep)

        if simd:
            # tile wm cyclically to nwords, then a straight &= loop (vectorizable)
            tile = <uint64_t*> malloc(nwords * sizeof(uint64_t))
            idx = 0
            for w in range(nwords):
                tile[w] = wm[idx]
                idx += 1
                if idx == Pw:
                    idx = 0
            with nogil:
                for w in range(nwords):
                    buf[w] &= tile[w]
            free(tile)
        else:
            with nogil:
                idx = 0
                for w in range(nwords):
                    buf[w] &= wm[idx]
                    idx += 1
                    if idx == Pw:
                        idx = 0
        free(wm)

    if dead:
        for w in range(nwords):
            buf[w] = 0
        return bufarr
    if R & 63:
        buf[nwords - 1] &= ((<uint64_t>1) << (R & 63)) - 1
    return bufarr


def region_bitmap_combined(rows, int64_t offset, int64_t R, int cap_words=4096):
    """Merge constraints into groups whose combined word-period (lcm of per-row
    Pw) stays <= cap_words, so each group is ONE AND pass instead of several.
    Reduces the dominant n_constraints * nwords term when many small periods."""
    cdef int64_t nwords = (R + 63) // 64
    cdef cnp.ndarray[uint64_t, ndim=1] bufarr = np.empty(nwords if nwords>0 else 1, dtype=np.uint64)
    cdef uint64_t* buf = <uint64_t*> bufarr.data
    cdef uint64_t full = <uint64_t>0xFFFFFFFFFFFFFFFF
    cdef int64_t w
    cdef int i, j, P, Pw, nw_rep, pos, g, ph, idx, ncon = len(rows)
    cdef bint dead = False
    cdef unsigned char[::1] rb
    cdef uint64_t* rep
    if nwords <= 0:
        return bufarr[:0]
    for w in range(nwords):
        buf[w] = full
    # --- precompute (Pw, wm) per constraint ---
    wms = []
    for i in range(ncon):
        row = np.ascontiguousarray(np.asarray(rows[i]) != 0, dtype=np.uint8)
        P = row.shape[0]
        if P <= 0 or int(row.sum()) == 0:
            dead = True; break
        g = _gcd(P, 64); Pw = P // g
        nw_rep = (P + 128) // 64
        rep = <uint64_t*> malloc(nw_rep * sizeof(uint64_t))
        rb = row
        with nogil:
            for j in range(nw_rep): rep[j] = 0
            for pos in range(P + 64):
                if rb[pos % P]: rep[pos >> 6] |= (<uint64_t>1) << (pos & 63)
        wm = np.empty(Pw, np.uint64)
        for j in range(Pw):
            ph = <int>((offset + 64 * j) % P)
            wm[j] = _extract(rep, ph)
        free(rep)
        wms.append(wm)
    if dead:
        for w in range(nwords): buf[w] = 0
        return bufarr
    # --- greedily group by TRUE group period lcm(all members) <= cap_words ---
    wms.sort(key=len)
    groups = []        # each: [period, [members...]]
    for wm in wms:
        if len(wm) > cap_words:          # too big to ever group -> solo
            groups.append([len(wm), [wm]]); continue
        placed = False
        for grp in groups:
            l = int(np.lcm(grp[0], len(wm)))     # lcm against the group's CURRENT period
            if l <= cap_words:
                grp[0] = l; grp[1].append(wm)
                placed = True; break
        if not placed:
            groups.append([len(wm), [wm]])
    # build each group's combined mask (period = running lcm) and AND it in
    cdef cnp.ndarray[uint64_t, ndim=1] comb
    cdef uint64_t* cptr
    cdef int Gp
    for grp in groups:
        Gp = grp[0]
        comb = np.full(Gp, full, np.uint64)
        for wm in grp[1]:
            m = np.resize(wm, Gp)      # tile member to group period
            comb &= m
        cptr = <uint64_t*> comb.data
        with nogil:
            idx = 0
            for w in range(nwords):
                buf[w] &= cptr[idx]
                idx += 1
                if idx == Gp: idx = 0
    if R & 63:
        buf[nwords - 1] &= ((<uint64_t>1) << (R & 63)) - 1
    return bufarr


cdef int _precompute_wm(rows, int64_t offset, uint64_t*** wm_out, int** pw_out):
    """Fill wm_out[i] (malloc'd, Pw_i masks) and pw_out[i]=Pw_i. Returns ncon,
    or -1 if a dead (all-zero / empty) row is present (caller must handle)."""
    cdef int ncon = len(rows)
    cdef uint64_t** wm = <uint64_t**> malloc(ncon * sizeof(uint64_t*))
    cdef int* pw = <int*> malloc(ncon * sizeof(int))
    cdef int i, j, P, Pw, nw_rep, pos, g, ph, m
    cdef unsigned char[::1] rb
    cdef uint64_t* rep
    cdef uint64_t* wmi
    for i in range(ncon):
        wm[i] = NULL
    for i in range(ncon):
        row = np.ascontiguousarray(np.asarray(rows[i]) != 0, dtype=np.uint8)
        P = row.shape[0]
        if P <= 0 or int(row.sum()) == 0:
            for j in range(ncon):
                if wm[j] != NULL: free(wm[j])
            free(wm); free(pw)
            return -1
        g = _gcd(P, 64); Pw = P // g
        nw_rep = (P + 128) // 64
        rep = <uint64_t*> malloc(nw_rep * sizeof(uint64_t))
        wm[i] = <uint64_t*> malloc(Pw * sizeof(uint64_t))
        pw[i] = Pw
        wmi = wm[i]
        rb = row
        ph = <int>(offset % P)            # phase of word 0; stride avoids the per-iter modulo
        with nogil:
            for j in range(nw_rep): rep[j] = 0
            for pos in range(P):                              # body: no modulo (pos < P)
                if rb[pos]: rep[pos >> 6] |= (<uint64_t>1) << (pos & 63)
            for pos in range(P, P + 64):                      # 64-iter wrap tail only
                m = pos - P
                while m >= P: m -= P
                if rb[m]: rep[pos >> 6] |= (<uint64_t>1) << (pos & 63)
            for j in range(Pw):                               # extraction, in nogil, modulo-free
                wmi[j] = _extract(rep, ph)
                ph += 64
                while ph >= P: ph -= P
        free(rep)
    wm_out[0] = wm; pw_out[0] = pw
    return ncon


def region_bitmap_fused(rows, int64_t offset, int64_t R):
    """Single fused pass: AND all constraints per word, write buf once."""
    cdef int64_t nwords = (R + 63) // 64
    cdef cnp.ndarray[uint64_t, ndim=1] bufarr = np.empty(nwords if nwords>0 else 1, dtype=np.uint64)
    cdef uint64_t* buf = <uint64_t*> bufarr.data
    cdef uint64_t full = <uint64_t>0xFFFFFFFFFFFFFFFF
    cdef uint64_t acc
    cdef int64_t w
    cdef int i
    cdef uint64_t** wm
    cdef int* pw
    cdef int* idx
    if nwords <= 0:
        return bufarr[:0]
    cdef int ncon = _precompute_wm(rows, offset, &wm, &pw)
    if ncon < 0:                          # dead row -> no survivors
        for w in range(nwords): buf[w] = 0
        return bufarr
    idx = <int*> malloc(ncon * sizeof(int))
    for i in range(ncon): idx[i] = 0
    with nogil:
        for w in range(nwords):
            acc = full
            for i in range(ncon):
                acc &= wm[i][idx[i]]
                idx[i] += 1
                if idx[i] == pw[i]: idx[i] = 0
            buf[w] = acc
    for i in range(ncon): free(wm[i])
    free(wm); free(pw); free(idx)
    if R & 63:
        buf[nwords - 1] &= ((<uint64_t>1) << (R & 63)) - 1
    return bufarr


def region_survivors_fused(rows, int64_t offset, int64_t R, int block_words=512):
    """Block-segmented fused compute + extract. buf never materialised for the
    whole region; each L1-sized block is ANDed then drained to positions."""
    cdef int64_t nwords = (R + 63) // 64
    cdef int i
    cdef int64_t w, wb, wend, base
    cdef uint64_t acc, word, full = <uint64_t>0xFFFFFFFFFFFFFFFF
    cdef uint64_t** wm
    cdef int* pw
    cdef int* idx
    if nwords <= 0:
        return np.empty(0, dtype=np.int64)
    cdef int ncon = _precompute_wm(rows, offset, &wm, &pw)
    if ncon < 0:
        return np.empty(0, dtype=np.int64)
    idx = <int*> malloc(ncon * sizeof(int))
    for i in range(ncon): idx[i] = 0
    cdef uint64_t* blk = <uint64_t*> malloc(block_words * sizeof(uint64_t))
    # grow-able output
    cdef int64_t cap = 1024, cnt = 0
    cdef cnp.ndarray[int64_t, ndim=1] out = np.empty(cap, dtype=np.int64)
    cdef int64_t* o = <int64_t*> out.data
    cdef int64_t lastbits = R & 63
    wb = 0
    while wb < nwords:
        wend = wb + block_words
        if wend > nwords: wend = nwords
        with nogil:
            for w in range(wb, wend):
                acc = full
                for i in range(ncon):
                    acc &= wm[i][idx[i]]
                    idx[i] += 1
                    if idx[i] == pw[i]: idx[i] = 0
                blk[w - wb] = acc
        # mask tail of last word
        if lastbits and wend == nwords:
            blk[(nwords - 1) - wb] &= ((<uint64_t>1) << lastbits) - 1
        # drain block to positions (grow out as needed)
        for w in range(wb, wend):
            word = blk[w - wb]
            base = offset + (w << 6)
            while word:
                if cnt == cap:
                    cap <<= 1
                    out = np.resize(out, cap)
                    o = <int64_t*> out.data
                o[cnt] = base + __builtin_ctzll(word)
                cnt += 1
                word &= word - 1
        wb = wend
    for i in range(ncon): free(wm[i])
    free(wm); free(pw); free(idx); free(blk)
    return out[:cnt]


def region_survivors(rows, int64_t offset, int64_t R):
    """Convenience: fused bitmap + inline extraction. Best overall for typical
    (non-ultra-sparse) survivor densities."""
    cdef cnp.ndarray[uint64_t, ndim=1] buf = region_bitmap_fused(rows, offset, R)
    cdef int64_t nwords = buf.shape[0]
    cdef uint64_t* b = <uint64_t*> buf.data
    cdef int64_t w, cnt = 0, idx = 0
    cdef uint64_t word
    for w in range(nwords):
        cnt += __builtin_popcountll(b[w])
    cdef cnp.ndarray[int64_t, ndim=1] out = np.empty(cnt, dtype=np.int64)
    cdef int64_t* o = <int64_t*> out.data
    with nogil:
        for w in range(nwords):
            word = b[w]
            while word:
                o[idx] = offset + (w << 6) + __builtin_ctzll(word)
                idx += 1
                word &= word - 1
    return out


def region_survivors_chunked(rows, int64_t R_total, int chunk_words=16384):
    """Generator over [0, R_total): yields an int64 array of survivor positions per
    chunk (chunk_words*64 positions), ascending. Precomputes the word-masks ONCE and
    streams (per-constraint index carries across chunks), so stopping iteration early
    -- e.g. the caller found a factor -- means chunks past that point are never
    computed. Concatenating all yielded arrays equals region_survivors(rows,0,R_total)."""
    cdef int64_t nwords_total = (R_total + 63) // 64
    cdef int ncon, i, cw
    cdef uint64_t** wm
    cdef int* pw
    cdef int* idx
    cdef uint64_t* blk
    cdef int64_t wbase, wend, w, jj, cnt
    cdef uint64_t acc, word, full = <uint64_t>0xFFFFFFFFFFFFFFFF
    cdef int64_t lastbits = R_total & 63
    cdef int64_t* o
    if nwords_total <= 0 or len(rows) == 0:
        return
    ncon = _precompute_wm(rows, 0, &wm, &pw)
    if ncon < 0:                         # a dead (all-zero) constraint -> no survivors
        return
    idx = <int*> malloc(ncon * sizeof(int))
    blk = <uint64_t*> malloc(chunk_words * sizeof(uint64_t))
    for i in range(ncon): idx[i] = 0
    try:
        wbase = 0
        while wbase < nwords_total:
            wend = wbase + chunk_words
            if wend > nwords_total: wend = nwords_total
            cw = <int>(wend - wbase)
            with nogil:
                for w in range(cw):
                    acc = full
                    for i in range(ncon):
                        acc &= wm[i][idx[i]]
                        idx[i] += 1
                        if idx[i] == pw[i]: idx[i] = 0
                    blk[w] = acc
            if lastbits and wend == nwords_total:
                blk[cw - 1] &= ((<uint64_t>1) << lastbits) - 1
            cnt = 0
            for w in range(cw):
                cnt += __builtin_popcountll(blk[w])
            out = np.empty(cnt, dtype=np.int64)
            o = <int64_t*>(<cnp.ndarray> out).data
            jj = 0
            with nogil:
                for w in range(cw):
                    word = blk[w]
                    while word:
                        o[jj] = ((wbase + w) << 6) + __builtin_ctzll(word)
                        jj += 1
                        word &= word - 1
            yield out
            wbase = wend
    finally:
        for i in range(ncon):
            if wm[i] != NULL: free(wm[i])
        free(wm); free(pw); free(idx); free(blk)
