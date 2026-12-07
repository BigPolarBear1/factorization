# cython: language_level=3, boundscheck=False, wraparound=False, cdivision=True, initializedcheck=False
"""
Native word-stream scan for cyclic_intersection.

Each pattern is pre-tiled (in Python) into its repeating cycle of 64-bit
words: word k of pattern i covers global bit indices [64k, 64k+63], and the
cycle length is cyc_i = lcm(64, p_i) / 64 words. All patterns' cycles are
concatenated into one contiguous uint64 buffer `allwords`, with `offsets[i]`
the start of pattern i and `cycs[i]` its cycle length.

The scan marches word index W = 0, 1, 2, ...; pattern i contributes word
allwords[offsets[i] + (W mod cyc_i)], tracked by an incrementing index that
wraps at cyc_i (no division in the hot loop). The k words are AND-reduced in
native uint64; the first word with a surviving bit yields the answer via
__builtin_ctzll (hardware TZCNT/BSF). The loop runs with the GIL released and
allocates nothing.
"""

from libc.stdint cimport uint64_t, int64_t
from cpython.mem cimport PyMem_Malloc, PyMem_Free

cdef extern from *:
    int __builtin_ctzll(unsigned long long x) nogil


def scan_core(uint64_t[::1] allwords, Py_ssize_t[::1] offsets,
              Py_ssize_t[::1] cycs, Py_ssize_t k,
              unsigned long long nwords, int last_bits,
              unsigned long long lo=0):
    """
    Return the least global index in [lo, 64*(nwords-1)+last_bits) that is 1 in
    every pattern, or -1 if none. last_bits in [1, 64] limits the final word;
    lo excludes lower indices (bits below lo in the first scanned word are
    cleared), so e.g. lo=1 ignores index 0.
    """
    cdef Py_ssize_t i
    cdef unsigned long long W
    cdef unsigned long long Wstart = lo // <unsigned long long>64
    cdef int lo_in_word = <int>(lo % <unsigned long long>64)
    cdef uint64_t acc, full = <uint64_t>0xFFFFFFFFFFFFFFFFULL
    cdef int64_t result = -1

    if nwords == 0 or k == 0 or Wstart >= nwords:
        return None

    cdef Py_ssize_t* idx = <Py_ssize_t*>PyMem_Malloc(k * sizeof(Py_ssize_t))
    if idx == NULL:
        raise MemoryError()
    for i in range(k):
        idx[i] = <Py_ssize_t>(Wstart % <unsigned long long>cycs[i])

    try:
        with nogil:
            for W in range(Wstart, nwords):
                acc = full
                for i in range(k):
                    acc &= allwords[offsets[i] + idx[i]]
                    idx[i] += 1
                    if idx[i] == cycs[i]:
                        idx[i] = 0
                if acc != 0:
                    if W == Wstart and lo_in_word > 0:
                        acc &= full << lo_in_word          # drop bits < lo
                    if W == nwords - 1 and last_bits < 64:
                        acc &= full >> (64 - last_bits)    # drop bits >= N
                    if acc != 0:
                        result = <int64_t>(W * <unsigned long long>64) \
                                 + __builtin_ctzll(acc)
                        break
    finally:
        PyMem_Free(idx)

    return None if result < 0 else int(result)
