# cython: language_level=3, boundscheck=False, wraparound=False, cdivision=True, initializedcheck=False
"""
Native word-stream scan for cyclic_intersection (drop-in for the original).

Same public entry point `scan_core(allwords, offsets, cycs, k, nwords, last_bits)`
and same return convention (least global index, or None). The heavy lifting is
in scan_impl.c, which picks an AVX-512 or portable-scalar kernel at compile time
(see that file). Cycles are expected pre-padded to >= SCAN_MIN_CYC words by the
Python builder so the vector path engages; any cycle length is still correct.
"""
from libc.stdint cimport uint64_t, int64_t

cdef extern from "scan_impl.h":
    int64_t scan_core_fast(const uint64_t *words, const Py_ssize_t *off,
                           const Py_ssize_t *cyc, Py_ssize_t k,
                           unsigned long long nwords, int last_bits) nogil


def scan_core(uint64_t[::1] allwords, Py_ssize_t[::1] offsets,
              Py_ssize_t[::1] cycs, Py_ssize_t k,
              unsigned long long nwords, int last_bits):
    """
    Least global index in [0, 64*(nwords-1)+last_bits) that is 1 in every
    pattern, or None. last_bits in [1, 64] limits the final word.
    """
    if nwords == 0 or k == 0:
        return None
    cdef int64_t r
    with nogil:
        r = scan_core_fast(&allwords[0], &offsets[0], &cycs[0],
                           k, nwords, last_bits)
    if r == -3:
        raise MemoryError()
    return None if r < 0 else int(r)
