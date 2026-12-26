# lighter.py <in.npz> <out.npz>: takes out the triangles nobody can see, for make.py. Runs with the normal Python,
# since meshoptimizer (dev/props36/lib, see dev/props36/slim.py) is not made for the one inside Blender.
import sys, os, ctypes; sys.path.insert(0, os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'props36', 'lib')))
import numpy as np, meshoptimizer as mo
from meshoptimizer.simplifier import lib
f = lib.meshopt_simplifyWithAttributes; p = ctypes.POINTER; z = ctypes.c_size_t
f.argtypes = [p(ctypes.c_uint), p(ctypes.c_uint), z, p(ctypes.c_float), z, z, p(ctypes.c_float), z, p(ctypes.c_float), z, p(ctypes.c_ubyte), z, ctypes.c_float, ctypes.c_uint, p(ctypes.c_float)]; f.restype = z
q = np.load(sys.argv[1]); out = {}; STRAIGHT, PAINT, BENT = .22, .16, .6         # how much a change of direction or paint counts, and a fault that only shows when the cloth bends
for i in range(int(q['n'])):
    P, N, T, C, tol = q[f'P{i}'], q[f'N{i}'], q[f'T{i}'], q[f'C{i}'], float(q[f'tol{i}']); at = np.ascontiguousarray(np.concatenate([N, C], 1), np.float32); w = np.array([tol/STRAIGHT]*3+[tol/PAINT]*3, np.float32)
    if f'B{i}' in q: at = np.ascontiguousarray(np.concatenate([at, q[f'B{i}']], 1), np.float32); w = np.append(w, np.full(q[f'B{i}'].shape[1], BENT, np.float32))
    idx = np.ascontiguousarray(T.ravel(), np.uint32); d = np.zeros(len(idx), np.uint32)
    k = mo.simplify_with_attributes(d, idx, np.ascontiguousarray(P-P.mean(0), np.float32), at, w, target_index_count=0, target_error=tol, options=mo.SIMPLIFY_ERROR_ABSOLUTE) if len(idx) else 0; out[f'd{i}'] = d[:k]
np.savez(sys.argv[2], **out)
