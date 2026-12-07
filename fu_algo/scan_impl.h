#ifndef SCAN_IMPL_H
#define SCAN_IMPL_H
#include <Python.h>   /* for Py_ssize_t (must precede standard headers) */
#include <stdint.h>
#include <stddef.h>

/* Least global index in [0, 64*(nwords-1)+last_bits) whose bit is set in every
   pattern, or -1 if none. last_bits in [1,64] limits the final word.
   Returns -2 if nwords==0 || k==0, -3 on allocation failure.
   Cycles should be pre-padded to >= SCAN_MIN_CYC words by the builder so the
   vector path engages (correctness holds for any cycle length regardless). */
int64_t scan_core_fast(const uint64_t *words, const Py_ssize_t *off,
                       const Py_ssize_t *cyc, Py_ssize_t k,
                       uint64_t nwords, int last_bits);

/* Padding threshold the Python builder targets (words). */
#define SCAN_MIN_CYC 512

#endif
