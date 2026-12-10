from setuptools import Extension, setup
from Cython.Build import cythonize
import numpy as np
exts=[
 Extension("QSv3_simd",["QSv3_simd.pyx"],extra_compile_args=["-O3","-march=native"],include_dirs=[np.get_include()]),
 Extension("latsieve",["latsieve.pyx"],extra_compile_args=["-O3","-march=native"],include_dirs=[np.get_include()]),
]
setup(name="QSv3_simd",ext_modules=cythonize(exts,compiler_directives={"language_level":"3"}))
