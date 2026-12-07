"""
Build the QSv3_simd Cython extension:

    python setup.py build_ext --inplace

PORTABILITY / -march=native
---------------------------
-march=native tunes the generated code for THIS machine's instruction set
(AVX-512, BMI/TZCNT, ...). The resulting QSv3_simd*.so will crash with SIGILL
on any CPU that lacks those instructions -- it does not fall back. That is fine
when you build and run on the same box (the usual research case), but for a
binary that moves between machines (a cluster node, a CI-built wheel, someone
else's laptop) build against a portable baseline instead:

    QS_MARCH=x86-64-v3 python setup.py build_ext --inplace   # ~AVX2 baseline
    QS_MARCH=x86-64    python setup.py build_ext --inplace   # fully portable

QS_MARCH overrides the target; it defaults to 'native'.
"""
import os

from setuptools import Extension, setup
from Cython.Build import cythonize

march = os.environ.get("QS_MARCH", "native")
compile_args = ["-O3", "-march=" + march]

# The .pyx currently pulls in no third-party C headers or libraries, so these
# stay empty. (The previous `include_dirs=sys.path` put Python *module* dirs on
# the C `-I` path, which never located real headers such as numpy's.) When the
# extension starts needing them, uncomment the matching lines:
#
#   import numpy
#   include_dirs.append(numpy.get_include())      # needed for `cimport numpy`
#   libraries += ["gmp", "mpfr", "mpc"]           # link GMP / MPFR / MPC
include_dirs = []
libraries = []

ext = Extension(
    "QSv3_simd",
    ["QSv3_simd.pyx"],
    include_dirs=include_dirs,
    libraries=libraries,
    extra_compile_args=compile_args,
)

setup(
    name="QSv3_simd",
    ext_modules=cythonize(
        [ext],
        compiler_directives={
            "language_level": "3",
            "profile": False,
            "linetrace": False,
        },
    ),
)
