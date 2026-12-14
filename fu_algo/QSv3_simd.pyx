#!python
#cython: language_level=3
#cython: profile=False
#cython: overflowcheck=False
###Author: Essbee Vanhoutte
###WORK IN PROGRESS!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
###This code is pro-LGBTQ.

##References: I have borrowed many of the optimizations from here: https://stackoverflow.com/questions/79330304/optimizing-sieving-code-in-the-self-initializing-quadratic-sieve-for-pypy


import pstats, cProfile
import bisect
import sympy
import random
import itertools
import sys
import argparse
import multiprocessing
import time
import copy
from timeit import default_timer
import math
import gc
import array
import numpy as np
import cython
cimport cython
import os
import latsieve
from sympy.ntheory.residue_ntheory import jacobi_symbol
from sympy import kronecker_symbol

bslow=1   # 0 = lattice sieve (new); 1 = old slow reference, for verification
g_verify=0   # 1 = cross-check every lattice result against the slow scan (assert equal)
g_verify_roots=0   # 1 = assert quad_roots matches find_roots_poly (as a set) on every call
psieve_chunk=0#2^16   # 0 = full-region survivor list (current); >0 = chunked early-exit, this many 64-bit words per chunk
grow_window=0   # 1 = grow the sieved start_k window with k:  cur_ub = upper_bound*isqrt(k). -form candidates ~sqrt(Nk)
                # stay small and their spread ~sqrt(k), so the window should grow at that rate as k_ind climbs.
g_leading_sieve=0   # (bslow=0) fold the sieve_leading QR condition (D=co^2-n*start_k a QR mod p) into the lattice as
                    # per-prime wheels -- a necessary condition, so threshold can be lowered and it does the filtering

vertice_interval_len=1000
vertex_min_bits=10
vertex_max_bits=15
threshold=20
upper_bound=1000
key=0                 #Define a custom modulus to factor
keysize=150           #Generate a random modulus of specified bit length
workers=1 #max amount of parallel processes to use
base=1_000
co_size=100
lin_sieve_size=1
lin_sieve_size2=10_000_000
quad_sieve_size=10
g_debug=0 #0 = No debug, 1 = Debug, 2 = A lot of debug




g_enable_custom_factors=0
g_p=107
g_q=41

##Key gen function##
def power(x, y, p):
    res = 1;
    x = x % p;
    while (y > 0):
        if (y & 1):
            res = (res * x) % p;
        y = y>>1; # y = y/2
        x = (x * x) % p;
    return res;

def miillerTest(d, n):
    a = 2 + random.randint(1, n - 4);
    x = power(a, d, n);
    if (x == 1 or x == n - 1):
        return True;
    while (d != n - 1):
        x = (x * x) % n;
        d *= 2;
        if (x == 1):
            return False;
        if (x == n - 1):
            return True;
    # Return composite
    return False;

def isPrime( n, k):
    if (n <= 1 or n == 4):
        return False;
    if (n <= 3):
        return True;
    d = n - 1;
    while (d % 2 == 0):
        d //= 2;
    for i in range(k):
        if (miillerTest(d, n) == False):
            return False;
    return True;

def generateLargePrime(keysize = 1024):
    while True:
        num = random.randrange(2**(keysize-1), 2**(keysize))
        if isPrime(num,4):
            return num

def findModInverse(a, m):
    if gcd(a, m) != 1:
        return None
    u1, u2, u3 = 1, 0, a
    v1, v2, v3 = 0, 1, m
    while v3 != 0:
        q = u3 // v3
        v1, v2, v3, u1, u2, u3 = (u1 - q * v1), (u2 - q * v2), (u3 - q * v3), v1, v2, v3
    return u1 % m
   

def generateKey(keySize):
    while True:
        p = generateLargePrime(keySize)
        print("[i]Prime p: "+str(p))
        q=p
        while q==p:
            q = generateLargePrime(keySize)
        print("[i]Prime q: "+str(q))
        n = p * q
        print("[i]Modulus (p*q): "+str(n))
        count=65537
        e =count
        if gcd(e, (p - 1) * (q - 1)) == 1:
            break

    phi=(p - 1) * (q - 1)
    d = findModInverse(e, (p - 1) * (q - 1))
    publicKey = (n, e)
    privateKey = (n, d)
    print('[i]Public key - modulus: '+str(publicKey[0])+' public exponent: '+str(publicKey[1]))
    print('[i]Private key - modulus: '+str(privateKey[0])+' private exponent: '+str(privateKey[1]))
    return (publicKey, privateKey,phi,p,q)
##END KEY GEN##

def modinv(n,p):
    p2=p
    n = n % p
    x =0
    u = 1
    while n:
        x, u = u, x - (p // n) * u
        p, n = n, p % n
    return x%p2

def bitlen(int_type):
    int_type=abs(int_type)
    length=0
    while(int_type):
        int_type>>=1
        length+=1
    return length   

def gcd(a,b): # Euclid's algorithm ##
    if b == 0:
        return a
    elif a >= b:
        return gcd(b,a % b)
    else:
        return gcd(b,a)


def build_padic_residues(sbase,n):
    i=0
    while i < len(sbase):
        prime=sbase[i]
        a=1
        while a < prime:
            k=0
            while k < prime:
                disc_roots=find_roots_poly([1,0,-n*k*a],prime)
              #  print("prime: "+str(prime)+" a: "+str(a)+" k: "+str(k)+" disc_roots: "+str(disc_roots))#+" roots: "+str(roots))
                for b in disc_roots:
                    deriv=get_derivative([a,-2*b,n*k])
                    roots=find_roots_poly([a,-2*b,n*k],prime)
                    derivs=[]
                    for r in roots:
                        derivs.append(evaluate([a,-2*b,n*k],r)%prime)
                    if len(roots)>0:
                        print("prime: "+str(prime)+" a: "+str(a)+" k: "+str(k)+" b: "+str(b)+" roots: "+str(roots)+" derivs: "+str(derivs))
                k+=1
            a+=1
        i+=1
   # sys.exit()
    return


def launch(n,primeslist,primeslist2):
    sbase=copy.deepcopy(primeslist[0:10])
  #  build_padic_residues(sbase,n)
  #  print("sbase: "+str(sbase)+" primeslist: "+str(primeslist))
    print("[i]Building psieve Residue Map (to do: some duplication here from merging two algos, fix later)")
    resmaps,resmaps2,k_resmaps,r_resmaps=build_residues(sbase,n,primeslist)
    print("[i]Finished building... ")
    psieve(n,resmaps,resmaps2,sbase,primeslist,k_resmaps,r_resmaps)
    
    return







def pow_mod(base, exponent, modulus):
    return pow(base,exponent,modulus)  










def jacobi(a, n):
    t=1
    while a !=0:
        while a%2==0:
            a //=2
            r=n%8
            if r == 3 or r == 5:
                t = -t
        a, n = n, a
        if a % 4 == n % 4 == 3:
            t = -t
        a %= n
    if n == 1:
        return t
    else:
        return 0    




def solve_lin_con(a,b,m):
    ##ax=b mod m
    g=gcd(a,m)
    a,b,m = a//g,b//g,m//g
    return pow(a,-1,m)*b%m  
    
def evaluate(f, x):
    res = 0

    for i in range(len(f)-1):
        res += f[i]
        res *= x

    res += f[-1]

    return res

def power2(poly, f, p, exp):
    if exp == 1: return poly

    tmp = power2(poly, f, p, exp>>1)
    tmp = poly_prod(tmp, tmp)

    if exp&1:
        tmp = poly_prod(tmp, poly)
        return div_poly_mod(tmp, f, p)
    
    else: return div_poly_mod(tmp, f, p)

def roots(g, p):
    if len(g) == 1: return []
    if len(g) == 2: return [-g[1]*modinv(g[0], p)%p]
    if len(g) == 3:
        tmp = (g[1]*g[1]-4*g[0]*g[2])%p
        if tmp == 0: return [-g[1]*modinv(2*g[0], p)%p]
        if compute_legendre_character(tmp, p) == -1: return []
        tmp = compute_sqrt_mod_p(tmp, p)*modinv(2*g[0], p)%p
        return [(-g[1]*modinv(g[0]<<1, p)+tmp)%p, (-g[1]*modinv(g[0]<<1, p)-tmp)%p]
    
    h = [1]
    while len(h) == 1 or h == g:
        a = random.randint(0, p-1)
        h = power2([1, a], g, p, (p-1)>>1)
        for k in range(len(h)):
            if h[k]:
                h = h[k:]
                break
        h[-1] -= 1
        h = gcd_mod(h, g, p)
    r = roots(h, p)
    h = quotient_poly_mod(g, h, p)
    return r+roots(h, p)

def poly_prod(a, b):
    res = [0]*(max(len(a), len(b))+min(len(a), len(b))-1)

    for i in range(len(a)):
        for j in range(len(b)):
            res[i+j] += a[i]*b[j]

    return res

def div_poly_mod(a, tmp_b, p):
    remainder = [i%p for i in a]
    b = [i%p for i in tmp_b]
    
    #print(remainder, b)
    while not b[0]: del b[0]
    
    difference = len(a)-len(b)+1
    coeff = modinv(-b[0], p)
    for j in range(difference):
        if remainder[j]:
            quotient = remainder[j]*coeff%p
            remainder[j] = 0
            for k in range(1,len(b)): remainder[j+k] = (remainder[j+k]+quotient*b[k]%p)%p
            
    for k in range(len(remainder)):
        if remainder[k]: return remainder[k:]
        
    return [0]

def compute_legendre_character(a, n):
    a = a%n
    t = 1
    while a:
        while not a&1:
            a = a>>1
            if n%8 == 3 or n%8 == 5: t = -t
        a, n = n, a
        if a%4 == n%4 and n%4 == 3: t = -t
        a = a%n
    if n == 1: return t
    return 0
        

def compute_sqrt_mod_p(n, p):
    n %= p
    if n == 1 : return 1
    P = p-1
    z = int(random.randint(2, P))
    while compute_legendre_character(z, p) != -1:
        z = int(random.randint(2, P))
    r = 0
    while not P&1:
        P >>= 1
        r += 1
    s = P
    generator = pow(z, s, p)
    lbd = pow(n, s, p)
    omega = pow(n, (s+1)>>1, p)

    while True:
        if not lbd: return 0
        if lbd == 1: return omega
        for m in range(1, r):
            if pow(lbd, 1<<m, p)==1: break

        tmp = pow(2, r-m-1, p-1)
        lbd = lbd*pow(generator, tmp<<1, p)%p
        omega = omega*pow(generator, tmp, p)%p
        

def gcd_mod(f, poly, p):
    while poly != [0]*len(poly):
        (f, poly) = (poly, div_poly_mod(f, poly, p))
    return f

def quotient_poly_mod(a, b, p):
    remainder = [i%p for i in a]
    b = [i%p for i in b]
    
    while not b[0]: del b[0]
    
    difference = len(a)-len(b)+1
    coeff = modinv(-b[0], p)
    res = [0]*difference

    for j in range(difference):
        quotient = remainder[j]*coeff%p
        res[j] = -quotient
        for k in range(len(b)):
            remainder[j+k] = (remainder[j+k]+quotient*b[k]%p)%p
            
    for k in range(len(res)):
        if res[k]: return res[k:]
        
    return [0]

def find_roots_poly(f, p):
    tmp_f = [i%p for i in f]
    for k in range(len(f)):
        if tmp_f[k]:
            tmp_f = tmp_f[k:]
            break

    r = []
    tmp = [1,0]
    g = [1]
    tmp_p = p
    while tmp_p>1:
        if tmp_p&1:
            g = div_poly_mod(poly_prod(g, tmp), tmp_f, p)
        tmp = div_poly_mod(poly_prod(tmp, tmp), tmp_f, p)
        tmp_p >>= 1

    g = div_poly_mod(poly_prod(g, tmp), tmp_f, p)
    if len(g) == 1: g = [-1, g[0]]
    else: g[-2] -= 1
    g = gcd_mod(f, g, p)
    if g[-1] == 0:
        r.append(0)
        del g[-1]
    return r + roots(g, p)

def modsqrt(d, p):
    # A square root of d modulo the odd prime p, assuming d is a QR (or 0).
    # Branches on p mod 8: p==3(4) one powmod, p==5(8) Atkin, p==1(8) Tonelli-Shanks
    # with a deterministic (non-random) non-residue. Only ~1/4 of primes hit Tonelli.
    d %= p
    if d == 0:
        return 0
    if p % 4 == 3:
        return pow(d, (p + 1) // 4, p)
    if p % 8 == 5:
        r = pow(d, (p + 3) // 8, p)
        return r if r * r % p == d else r * pow(2, (p - 1) // 4, p) % p
    q = p - 1; s = 0
    while q % 2 == 0:
        q //= 2; s += 1
    z = 2
    while pow(z, (p - 1) // 2, p) != p - 1:
        z += 1
    m = s; c = pow(z, q, p); t = pow(d, q, p); r = pow(d, (q + 1) // 2, p)
    while t != 1:
        i = 0; t2 = t
        while t2 != 1:
            t2 = t2 * t2 % p; i += 1
        b = pow(c, 1 << (m - i - 1), p)
        m = i; c = b * b % p; t = t * c % p; r = r * b % p
    return r

def quad_roots(f, p):
    # Roots mod p of a quadratic given high-to-low: f = [A, B, C] -> A x^2 + B x + C.
    # Dedicated path (disc -> Legendre -> one modular sqrt), ~17x faster than the
    # general find_roots_poly and with the same root set. Anything that is not a clean
    # degree-2 mod p -- len(f) != 3, a vanishing leading coeff, or p < 3 -- falls back
    # to find_roots_poly (so degree > 2 is handled, not crashed).
    if len(f) != 3 or p < 3 or (p & 1) == 0:
        return find_roots_poly(f, p)
    A = f[0] % p; B = f[1] % p; C = f[2] % p
    if A == 0:
        return find_roots_poly(f, p)
    disc = (B * B - 4 * A * C) % p
    inv2A = modinv((2 * A) % p, p)
    if disc == 0:
        res = [(-B * inv2A) % p]
    elif compute_legendre_character(disc, p) == -1:
        res = []
    else:
        t = modsqrt(disc, p)
        res = [(-B * inv2A + t * inv2A) % p, (-B * inv2A - t * inv2A) % p]
    if g_verify_roots:
        ref = sorted(set(x % p for x in find_roots_poly(list(f), p)))
        if sorted(set(res)) != ref:
            print("QUAD_ROOTS MISMATCH f=%r p=%d got=%r ref=%r" % (f, p, res, ref)); sys.exit(1)
    return res

def factorise_fast_quads(value,factor_base,k):
    factors = set()
    square_factors=[]
    square=1
    length=len(factor_base)#factor_base[0]#len(factor_base)#factor_base[0]
    
    i=0
    while i < length:
        exp=0
        factor=factor_base[i]
        if k%factor ==0:
            i+=1
            continue
        while value % factor == 0:
            exp+=1
            factors ^= {factor}
            value //= factor
        
        if exp !=0 and exp%2==0:
            square*=factor**exp
            square_factors.append([factor,exp//2])
        elif exp > 2:
            exp-=1
            square*=factor**exp
            square_factors.append([factor,exp//2])
        i+=1
    return factors, value,square,square_factors

def psieve_build_interval(resmaps,resmaps2,n,k,a,sbase,size,co,modulus):
  #  print("starting")
    primes_to_mark=[]
    primes_to_mark_debug=[]
    sqr_list=[]
    i=0 
    while i < len(sbase):
        prime=sbase[i]
        sqr=quad_roots([1,0,-a], prime) 
        if len(sqr)>1: 
            primes_to_mark.append(i)
            sqr_list.append(sqr)
            primes_to_mark_debug.append(prime)
          #  if len(primes_to_mark)==9:
              #  break
        i+=1

    interval=array.array("i",[1]*size)
    i=0
    while i < len(primes_to_mark):
        ind=primes_to_mark[i]
        prime=sbase[ind]
      #  print(prime)
        if modulus%prime ==0:
            i+=1
            continue
        if k%prime==0:# or a%modulus == 0:
            i+=1
            continue

     #   sqr2=sqr_list[i] 
        sqr=quad_roots([1,0,-a], prime) 
    #    sqr2.sort()
    #    sqr.sort()
       # if sqr2 != sqr:
        #print("sqr: "+str(sqr)+" prime: "+str(prime)+" a: "+str(a))
        blist=resmaps[ind][(k)%prime]
        blist2=resmaps2[ind][(k)%prime]
      #  print("blist: "+str(blist)+" k: "+str(k)+" prime: "+str(prime))
        rootlist2=blist2[1]
        rootlist=blist[1]
      #  print("Building prime: "+str(prime)+" a: "+str(a))

        p=0
        while p < prime:

            p2=(p*sqr[0])%prime
            found=0
            j=0
            while j < len(rootlist2):
                if p2 == rootlist2[j]:
                    found=1
                    break
                j+=1
            if found == 0:
               # adiv=modinv(a,prime)
              #  p=(p*adiv)%prime
               # co2=rootlist[j]
                dist=solve_lin_con(modulus,p2-co,prime)
                if co==6392 and dist ==0:
                    print("wtf: "+str(prime))
                    sys.exit()
                while dist < len(interval):
                    interval[dist]=0
                    dist+=prime
            else:
                if jacobi((p2)**2-4*n*k,prime) == -1:
                    print("fatal22: "+str(p2)+" prime: "+str(prime))
                    sys.exit()
            #    adiv=modinv(a,prime)
            #    co2=rootlist2[j]
            #    disc2=co2**2-4*n*k
            #    if (disc2*adiv)%prime != (p**2)%prime:
            #        print("fail")
            #        sys.exit()
            p+=1
        i+=1
    return interval

def factorise_fast(value,factor_base):
    factors = []
    while value % 2 == 0:
        value //= 2    

    length=len(factor_base)#factor_base[0]#len(factor_base)#factor_base[0]
    
    i=0
    while i < length:
        exp=0
        factor=factor_base[i]

        while value % factor == 0:
            exp+=1
            value //= factor


        if exp > 0:
            factors.append([factor,exp])

        i+=1
    return factors, value

def find_vertices(lbase,n,threshold,k_resmaps,fb_map2,optimal_coeff):
    vertex_val_hmap={}
    vertex_factors_hmap={}
    vertex_k_list_hmap={}
    complete_vertex_val_hmap={}
    #To do: We can combine vertices found at different mod_exp.. but thats a work item for later.

    co_ind=0
    while co_ind < co_size:
        vertex_values=[]
        vertex_factors=[]
        vertex_k_list=[]
        complete_vertex_values=[]


        co=optimal_coeff+co_ind
        vertex_k_start=math.floor((co**2)//n)
        vk_ind=0
        while vk_ind < vertice_interval_len:      ###To do: Note can be sieved
            vertex_k=vertex_k_start-vk_ind
            vertex_value1=co**2-n*vertex_k 
          
            if math.gcd(vertex_value1,co)!=1:#%mod_prime==0:
                vk_ind+=1
                continue       
            skip=0
            local_factors, value = factorise_fast(vertex_value1,lbase)
            for local in local_factors:
                if local[1]>1:
                    skip=1
                    break
                ind=fb_map2[local[0]]
           # print(k_resmaps[ind][modulus%local[0]])
                if vertex_k%local[0] not in k_resmaps[ind][co%local[0]]:
                    print("fatal error@")
                    sys.exit()
            if skip ==1: #TO DO: I need to add lifting further down in the code... otherwise it breaks lol
                vk_ind+=1
                continue

            new_vertex_value=1
            for fac in local_factors:
                new_vertex_value*=fac[0]**fac[1]
            if bitlen(new_vertex_value)>vertex_min_bits and bitlen(new_vertex_value) < vertex_max_bits:
                complete_vertex_values.append(vertex_value1)
                vertex_values.append(new_vertex_value)
                vertex_factors.append(local_factors) 
                vertex_k_list.append(vertex_k)
                if len(vertex_k_list)> threshold-1:
                    break
               #     return vertex_values,vertex_factors,vertex_k_list,complete_vertex_values            
            vk_ind+=1
        vertex_val_hmap[co]=vertex_values
        vertex_factors_hmap[co]=vertex_factors
        vertex_k_list_hmap[co]=vertex_k_list
    #    print("adding co: "+str(co))
        complete_vertex_val_hmap[co]=complete_vertex_values
        co_ind+=1
    return vertex_val_hmap,vertex_factors_hmap,vertex_k_list_hmap,complete_vertex_val_hmap

def mark_interval_from_vertex(local_factors,n,u2interval,vertex_k,k_resmaps,fb_map2,r_resmaps,resmaps2,vertex_value1,sbase,complete_vertex_value):
  #  print("k_test: "+str(k_test))
    if bslow == 1:
        u=0
        while u < len(local_factors):
            if local_factors[u][1] > 1:
                print("not implemented yet")
                sys.exit()
            prime=local_factors[u][0]**local_factors[u][1]
            ind=fb_map2[prime]
       #  print("Marking: "+str(prime))
            k=0
            while k < prime:
                try:
                    roots=r_resmaps[ind][(vertex_k-k)%prime]
                except Exception as e:
                 #   print("prime: "+str(prime)+" k+vertex_k "+str((k+vertex_k)%prime)+" vertex_k: "+str(vertex_k%prime))
                    #dist=solve_lin_con(modulus**2,k-k_test,prime)
                   # dist=k
                   # while dist < len(u2interval):
                    u2interval[k::prime]=0
                        #dist+=prime
                k+=1
            u+=1
    else:
        L = len(u2interval)
        if L:
            buf = (1 << L) - 1                        # every position starts as a survivor
            u = 0
            while u < len(local_factors):
                if local_factors[u][1] > 1:
                    print("not implemented yet")
                    sys.exit()
                prime = local_factors[u][0] ** local_factors[u][1]
                ind = fb_map2[prime]
                clearmask = 0
                k = 0
                while k < prime:
                    if ((k + vertex_k) % prime) not in r_resmaps[ind]:   # == original try/except KeyError
                        clearmask |= 1 << k#solve_lin_con(m2, k - k_test, prime)
                    k += 1
                if clearmask:
                    keep = ((1 << prime) - 1) ^ clearmask
                    block, blen = keep, prime         # tile the period-`prime` pattern across L bits
                    while blen < L:
                        block |= block << blen
                        blen <<= 1
                    buf &= block & ((1 << L) - 1)
                u += 1
            bits = np.unpackbits(np.frombuffer(buf.to_bytes((L + 7) // 8, "little"),
                                           dtype=np.uint8), bitorder="little", count=L)
            u2interval[:] = array.array("i", bits.astype(np.int32).tobytes())


    ##To do: This shit below actually ends up making things more difficult.. it will find solutions in Z.. but we need a valid solution within some modulus not in Z
    #print(str(local_factors)+" u2interval: "+str(u2interval[0:100]))
#    u=0
#    while u < len(sbase):
#        prime=sbase[u]
#        if vertex_value1%prime == 0 or modulus%prime==0:# or prime > 20:
#            u+=1
#            continue
#       # print("Marking: "+str(prime))
#        sqr=quad_roots([1,0,-complete_vertex_value],prime)
#        if len(sqr)>0:
#            k=0
#            while k < prime:
#                colist=resmaps2[u][(k+vertex_k)%prime][1]
#                if ((2)*sqr[0])%prime not in colist: 
#                    if jacobi(complete_vertex_value*1**2+n*(k+vertex_k),prime)==1:
#                        print("fatal error")
#                        sys.exit()
#                    dist=solve_lin_con(modulus**2,k-k_test,prime)
#                    while dist < len(u2interval):
#                        u2interval[dist]=0
#                        dist+=prime
#                k+=1
#        u+=1
   # print("u2interval: "+str(u2interval[0:100]))
   # sys.exit()
    return

#Test values:
#N=4387
#Modulus=625
#k_test=92
#Trying discriminant root: 70348 finite field exponent: 4 modulus p^e: 625 k: 92 vertex value factors: [[7, 1], [13, 1]] vertex value: 182 total vertices: 4018
#Factors of 4387 are: 41 and 107 root: 460348 root//gcdtest: 11228 rind: 8 r1mod: 348 candidate: 5348
#sbase len =30

def vertices_to_intervals(vertex_val_hmap,vertex_factors_hmap,vertex_k_list_hmap,n,resmaps2,sbase,k_resmaps,fb_map2,r_resmaps,complete_vertex_val_hmap,optimal_coeff):
    interval_list_hmap={}
    co_ind=0
    while co_ind < co_size:
        co=optimal_coeff+co_ind
      #  print("co: "+str(co))
        complete_vertex_values=complete_vertex_val_hmap[co]
        vertex_values=vertex_val_hmap[co]
        vertex_factors=vertex_factors_hmap[co]
        vertex_k_list=vertex_k_list_hmap[co]
        interval_list=[]
        vk_ind=0
        while vk_ind < len(vertex_values):
            vertex_value1=vertex_values[vk_ind]
            local_factors=vertex_factors[vk_ind]
            vertex_k=vertex_k_list[vk_ind]
            complete_vertex_value=complete_vertex_values[vk_ind]

       # print("interval size: "+str(vertex_value1))
     #   if vertex_value1 > upper_bound:
     #       print("to do: vertex_value1 is bigger then upperbound.. need to increase interval length to get a complete cycle if we use other primes from sbase")
           # print("vertex_value1: "+str(vertex_value1))
            u2interval=np.ones(abs(vertex_value1),dtype=np.uint8)#array.array("i",[1]*abs(vertex_value1))
            mark_interval_from_vertex(local_factors,n,u2interval,vertex_k,k_resmaps,fb_map2,r_resmaps,resmaps2,vertex_value1,sbase,complete_vertex_value)
       

            interval_list.append(u2interval)
            vk_ind+=1
        interval_list_hmap[co]=interval_list
        co_ind+=1
        #sys.exit()
    return interval_list_hmap



def _first_common_index(interval_list, limit, lower=0):     # ← add lower=0
    if limit <= lower or not interval_list:                 # ← was: limit <= 0
        return None
    pats = []
    for row in interval_list:
        bits = np.asarray(row, dtype=bool)
        P = int.from_bytes(np.packbits(bits, bitorder="little").tobytes(), "little")
        if P == 0:                       # an interval that is 0 everywhere -> no match
            return None
        pats.append((len(row), P))
    start, B, cap = 0, 1 << 12, 1 << 20
    while start < limit:
        w = min(B, limit - start)
        comb = (1 << w) - 1
        for p, P in pats:
            ph = start % p
            tP = P if ph == 0 else ((P >> ph) | (P << (p - ph))) & ((1 << p) - 1)
            block, blen = tP, p           # tile period-p mask to w bits
            while blen < w:
                block |= block << blen
                blen <<= 1
            comb &= block & ((1 << w) - 1)
            if comb == 0:
                break
        if comb and start < lower:        # ← NEW: ignore indices below `lower`
            drop = lower - start
            comb = 0 if drop >= w else comb & ~((1 << drop) - 1)
        if comb:
            return start + ((comb & -comb).bit_length() - 1)
        start += w
        if B < cap:
            B <<= 1
    return None

def sieve_leading(start_k,modulus,sbase,n):
    
  # interval=array.array("i",[1]*10_000)
    i=0
    while i < len(sbase):
        prime=sbase[i]

        if modulus%prime ==0 or start_k%prime ==0:
            i+=1
            continue
    #    a=0
        #while a < prime:
        #s=solve_lin_con(a,start_k,prime) 
        poly=[1,-2*modulus,n*((start_k)%prime)]
        r=find_roots_poly(poly,prime)
       # print("prime: "+str(prime)+" r: "+str(r))#+" a: "+str(a))
        if len(r)==0:
            return 0
           # s=solve_lin_con(a,start_k,prime) 
          #  if jacobi((2*modulus)**2+4*n*start_k*a,prime)==-1:
             #   a1=a
             #   while a1 < len(interval):
            #        interval[a1]=0
#
                #    a1+=prime


            #a+=1
        i+=1

    return 1



def vertices_to_constraints(vertex_factors,vertex_k_list,fb_map2,keyset):
    # Per-prime canonical form of the cyclic patterns: a vertex's period-P pattern is
    # just the AND of its prime-factor wheels, so hand the lattice those small per-prime
    # patterns directly -- no combined big-int, no unpackbits, no re-pack. The pattern for
    # (prime q, vertex_k) is the fixed key-indicator keyset[ind] cyclically rotated by
    # vertex_k mod q:  pattern[k] = keyset[ind][(k+vertex_k) % q].
    constraints=[]
    vk_ind=0
    while vk_ind < len(vertex_factors):
        local_factors=vertex_factors[vk_ind]
        vertex_k=vertex_k_list[vk_ind]
        u=0
        while u < len(local_factors):
            if local_factors[u][1] > 1:
                print('not implemented yet'); sys.exit()
            prime=local_factors[u][0]
            ks=keyset[fb_map2[prime]]
            vk=vertex_k % prime
            constraints.append(ks[vk::-1]+ks[:vk:-1])   # pattern[k]=ks[(vertex_k-k)%prime] (matches bslow=1 slow path)
            u+=1
        vk_ind+=1
    return constraints

def leading_qr_tables(sbase,n):
    # per sbase prime p: ad[x]=1 iff x is a QR or 0 mod p (fixed for this run).
    tab=[]
    for p in sbase:
        ad=array.array('i',[0])*p
        x=0
        while x<p:
            if x==0 or pow(x,(p-1)//2,p)==1: ad[x]=1
            x+=1
        tab.append((p,ad))
    return tab

def leading_constraints(co,n,tab):
    # sieve_leading as per-prime wheels on start_k: for prime p (p doesn't divide co),
    # start_k passes iff start_k%p==0 (p skipped) or D=co^2-n*start_k is a QR/0 mod p.
    # w[r] steps D by -n each r, so it is O(p) per wheel. Exactly reproduces sieve_leading.
    out=[]
    for p,ad in tab:
        if co % p == 0:
            continue                      # sieve_leading skips a prime dividing co
        c2=(co*co)%p; np_=n%p
        w=array.array('i',[0])*p
        w[0]=1                            # start_k%p==0 -> p skipped -> allowed
        D=c2; r=1
        while r<p:
            D=(D-np_)%p                   # D = (co^2 - n*r) % p
            w[r]=ad[D]
            r+=1
        out.append(w)
    return out

# ------------------------------------------------------------------------
# Ported from the mature psieve (291d04d7-QSv3_simd.pyx): directly-made
# leftovers. Picks B,d with B^2 - n = d^2 * g, |g| ~ sqrt(n), and keeps the
# odd part a of g (g = a*r^2). Then B^2 = a*(d*r)^2 (mod n): a congruence that
# already carries a known square-root rep of a, exactly like a one-large-prime
# relation. Fills partials:  a -> (root0, X0, odd primes).
#
# odd_part / set_two_large below are pure-Python stand-ins for the psievecore
# (Cython) versions, with two-large OFF -- the default config psieve_two_large=0.
# ------------------------------------------------------------------------
psieve_multipliers=[1,3,1,5,1,7,1,11,1,13]
psieve_two_large=0
g_feed=None
g_feed_turn=0
g_feeds={}
_two_large=False
_odd_small_primes=None

def set_two_large(on):
    global _two_large
    _two_large=bool(on)

def _get_small_primes():
    global _odd_small_primes
    if _odd_small_primes is None:
        _odd_small_primes=list(sympy.primerange(3,65536))
    return _odd_small_primes

def odd_part(g):
    # g = sign * a * r^2 with a odd and squarefree: returns (primes of a ascending, r),
    # or None when g is even to an odd power, or what is left after dividing out the
    # primes below 65536 is not 1 or a single prime below 2^31.
    if g<0:
        g=-g
    if g==0:
        return None
    r=1
    e=0
    while (g&1)==0:
        g>>=1
        e+=1
    if e&1:
        return None
    r<<=(e>>1)
    odd=[]
    for p in _get_small_primes():
        if p*p>g:
            break
        if g%p==0:
            e=0
            while g%p==0:
                g//=p
                e+=1
            if e&1:
                odd.append(p)
            r*=p**(e>>1)
    if g>1:
        if g<(1<<31):
            odd.append(g)                 # no factor below 65536 and below 2^31: a prime
        else:
            return None
    return sorted(odd),r

def psieve_feed(n,want,partials,tried):
    # Leftovers made directly, without the sieve. Take d = a product of a few primes p with n a square mod p, and a
    # root B of n mod d^2 next to sqrt(n). Then B^2 - n = d^2 * g with |g| about sqrt(n), i.e. this is an SIQS
    # polynomial with a square leading coefficient evaluated at one point. g does not have to be smooth: psieve only
    # needs its odd part a (g = a * r^2) with known prime factors, which gives the relation B^2 = a*(d*r)^2 mod n in
    # exactly the form of a relation with a large prime. Fills `partials` with up to `want` new entries
    # a -> (root0, X0, odd primes); every a is also added to `tried` so it is never made twice.
    global g_feed,g_feed_turn
    # The relations are taken from m*n for a small multiplier m, a different one on every call: the fields that come
    # out depend on m*n, and for some keys the ones from n itself give far fewer hits than usual.
    n0=n
    mult=psieve_multipliers[g_feed_turn%len(psieve_multipliers)]
    g_feed_turn+=1
    if n0%mult==0:
        mult=1
    n=n0*mult
    g_feed=g_feeds.get(mult)
  #  print("g_feed: "+str(g_feed)+" g_feed_turn: "+str(g_feed_turn))
    if g_feed is None:
        set_two_large(psieve_two_large)
        rt=math.isqrt(n)
        k=3 if bitlen(n)<96 else 4
        p0=int(round(math.isqrt(rt)**(1.0/k)))
   #     print(p0)
        pool=[]
        for p in sympy.primerange(max(3,p0//4),p0*4+100):
            if n%p==0 or pow(n%p,(p-1)//2,p)!=1:
                continue
            b=0
            for x in range(1,p):
                if (x*x-n)%p==0:
                    b=x
                    break
            b=(b+p*((((n-b*b)//p)*pow(2*b,-1,p))%p))%(p*p)      # lifted to a root mod p^2
            pool.append((p,b))
        g_feed={'rt':rt,'k':k,'pool':pool,'rng':random.Random(n),'shift':0,'d0':math.isqrt(rt),'ps':[p for p,b in pool]}
        g_feeds[mult]=g_feed
 #   print(pool)
    f=g_feed
    if len(f['pool'])<f['k']:
        return 0
    made=0
    tries=0
    limit=want*200+2000
    #print(limit)
    while made<want and tries<limit:
        tries+=1
        # k-1 primes at random, the last one chosen so that d comes out near n^(1/4) (then |g| is about sqrt(n))
        sel=f['rng'].sample(f['pool'],f['k']-1)
        dpart=1
        for p,b in sel:
            dpart*=p
        j=bisect.bisect_left(f['ps'],int(f['d0']*(0.7+0.5*f['rng'].random())/dpart))
        if j>=len(f['pool']):
            j=len(f['pool'])-1
        if f['pool'][j] in sel:
            continue
        sel.append(f['pool'][j])
        A=1
        B=0
        for p,b in sel:
            m=p*p
            if f['rng'].random()<0.5:
                b=m-b
            B=B+A*(((b-B)*pow(A,-1,m))%m)
            A*=m
        B+=A*((f['rt']-B+A//2)//A)
        if f['shift']:
            B+=A*f['rng'].randint(-f['shift'],f['shift'])
        g=(B*B-n)//A
        if g==0 or B<=0:
            continue
        res=odd_part(g)
        if res is None:
            continue
        odd,r=res
        r*=math.isqrt(A)
        if len(odd)==0 or len(odd)>12:
            continue
        a=math.prod(odd)*(-1 if g<0 else 1)
        if a in tried or a in partials or bitlen(a) < keysize*0.55 or bitlen(a)>keysize*0.56+(3 if f['shift'] else 1)+bitlen(mult)//2 or math.gcd(a,n0)!=1:
            continue
        if B*B-a*r*r!=n:
            continue
        partials[a]=(r,B,([-1] if g<0 else [])+sorted(odd))
        tried.add(a)
        made+=1
    if made<want and f['shift']<16:
        f['shift']+=1                                      # the nearest roots are used up: widen
    return made


def build_disc_residues(factors,value,n,k):
    reslist=[]
    i=0
    while i < len(factors):
        prime=factors[i]
        if prime == -1:
            i+=1
            continue
        reslist.append(prime)
        roots=find_roots_poly([1,0,-n*k],prime)
        if len(roots)==0:
            return -1
        reslist.append(roots)
        i+=1
    return reslist

def psieve(n,resmaps,resmaps2,sbase,lbase,k_resmaps,r_resmaps):
  #  print("sbase: "+str(sbase)+" n: "+str(n))
    #  to do: I should be able to calculate a modular square root.....
    # --- experimental: directly-made leftovers (ported psieve_feed) -------------
    gcdtested_global=0
    
    feed_tried=set()
    q=0
    while q < 10:
        feed_partials={}
        _made=psieve_feed(n,20,feed_partials,feed_tried)
        vertex_value_list=[]
        vertex_factor_list=[]
        vertex_k_list=[]
        vertex_root_list=[]
        print("[i]psieve_feed made "+str(_made)+" leftovers; each  a -> (root0,X0,primes)  with  X0^2 = a*root0^2 (mod n)")
#    print("feed_partials: "+str(feed_partials))
        for key, value in feed_partials.items():
         #   print("key: "+str(key)+" value: "+str(value))
            test=value[1]**2-key*value[0]**2

            vertex_k=test//n
            if (value[1]**2-n*vertex_k)%key !=0:
                print("asdsad: "+str(vertex_k))
                sys.exit()
        
            div=modinv(value[0],n)
            new_root=(value[1]*div)%n
            new_vertex_k=(new_root**2-key)//n 
        
            if (new_root**2-n*new_vertex_k)%key != 0:
                print("super fail")
                sys.exit()


            vertex_value_list.append(key)
            vertex_factor_list.append(value[2])
            vertex_k_list.append(new_vertex_k)
            vertex_root_list.append(new_root)

       # print("key: "+str(key)+" value: "+str(value))



        i2=0
        while i2 < len(vertex_value_list):
            value=vertex_value_list[i2]
            factors=vertex_factor_list[i2]
            vertex_k=vertex_k_list[i2]
            vertex_root=vertex_root_list[i2]
            neg=0
            if factors[0]==-1:
                neg=1
                value=abs(value)
                factors.pop(0)

            print("value: "+str(value)+" factors: "+str(factors)+" bitlen value: "+str(bitlen(value)))

            leading=1
            while leading < 2: ##Shouldn't use this here. Only after we get a hit to lift the root to a solution in Z
                k=1   
                while k < 1_000_000:

                    if k*leading == vertex_k or math.gcd(value,k*leading)!=1:
                        k+=1
                        continue

                    reslist=build_disc_residues(factors,value,n,k*leading)
                    if reslist==-1:
                        k+=1
                        continue
                    reslist=get_partials(value,reslist)
                    enum=[]            
                    i=0
                    while i < len(reslist):
                        enum.append(reslist[i+1])
                        i+=2
                    for idx in enumerated_product(*enum):
                        b=0
                        i=0
                        while i < len(idx):
                            ind=idx[i]
                            b+=enum[i][ind]
                            i+=1
                        b_temp=b%value
                        if (b_temp**2-n*k*leading)%value !=0:
                            print("wtf")
                        interval=array.array('i',[1]*100)
                        j=0
                        while j < len(sbase):
                            prime=sbase[j]
                            sqr=find_roots_poly([1,0,-value],prime)
                            if len(sqr)!=2 or math.gcd(prime,k)!=1:
                                j+=1
                                continue
                            v=0
                            while v < prime:
                                rr=find_roots_poly([leading,-2*v,n*k],prime)
                                if len(rr)==0:
                                    dist=solve_lin_con(value,v-b_temp,prime)
                                    while dist < len(interval):
                                        interval[dist]=0
                                        dist+=prime
                                v+=1
                            j+=1
                        j=0
                        while j < len(interval):
                            if interval[j]==0:
                                j+=1
                                continue

                            froot=(b_temp+value*j)
                            disc=froot**2-n*k*leading
                           # if bitlen(disc//value)<(keysize*0.4):
                                #print(keysize//2)
                            #print("disc//value: "+str(disc//value)+" bits: "+str(bitlen(disc//value))+" j: "+str(j)+" k: "+str(k)+" leading: "+str(leading)+" froot: "+str(froot))
                            if disc%value !=0:
                                print("aaaaaaaaaaaaaaaaaaaaaaaaaaaaa")
                                sys.exit()
                            if disc > 0:
                                disc//=value
                                if math.isqrt(disc)**2 == disc:
                                    div=modinv(math.isqrt(disc),n)
                                    
                                    sqroot=math.isqrt(disc)
                                
                                    nvertex_root=(vertex_root*sqroot)%n
                                    final_k=k*leading
                                    if neg ==0:
                                        if (nvertex_root**2-value*sqroot**2)%n !=0:
                                            print("super fatal: "+str(nvertex_root)+" neg: "+str(neg))
                                    else:
                                        if (nvertex_root**2+value*sqroot**2)%n !=0:
                                            print("super fatal: "+str(nvertex_root)+" neg: "+str(neg))
                                    nvertex_k=(nvertex_root**2-value*sqroot**2)//n
                                    if froot%n == nvertex_root%n or (froot+nvertex_root)%n == 0:
                                        j+=1
                                        continue
                                    print("square part: "+str(sqroot))
                                    gcdtest=math.gcd(nvertex_root+froot,n)
                                    print("found one: "+str(interval[j])+" j: "+str(j)+" leading: "+str(leading)+" math.isqrt(disc): "+str(math.isqrt(disc))+" gcdtest: "+str(gcdtest)+" nvertex_root+froot//gcdtest: "+str((nvertex_root+froot)//gcdtest)+" vertex_root: "+str(nvertex_root%n)+" froot: "+str(froot%n))

                                    
                                    real_k=(nvertex_k-final_k)
                                    test_k=(nvertex_root**2-froot**2)//n
                                    leading1=(nvertex_root+froot)//gcdtest
                                    print("Polynomial representing the difference of squares: "+str([real_k//leading1,-2*nvertex_root,n*(leading1)])+" To do: Work with a smaller factor base and if its not a solution in Z, use the leading coefficient to lift the residues in root_residues to a solution in Z")
                                    root_residues=[]

                                    
                                    if real_k%leading1!=0:
                                        print("something went wrong")

                                    q=0
                                    while q < len(factors):
                                        prime=factors[q]
                                        root_residues.append(prime)
                                        rr=find_roots_poly([real_k//leading1,-2*nvertex_root,n*(leading1)],prime)
                                        root_residues.append(rr)
                                       # [1,2*froot,-n*real_k]
                                        q+=1
                                    print("root_residues: "+str(root_residues))
                                    root_residues=get_partials(value,root_residues)
                                    enum2=[]
                                    q=0
                                    while q < len(root_residues):
                                        enum2.append(root_residues[q+1])
                                        q+=2
                                    for idx in enumerated_product(*enum2):
                                        l=0
                                        i=0
                                        while i < len(idx):
                                            ind=idx[i]
                                            l+=enum2[i][ind]
                                            i+=1
                                        l%=value
                                        gcdtest=math.gcd(l,n)
                                        print("Difference of squares polynomial mod leftover: "+str(l)+" gcd with N: "+str(gcdtest))

                                    #j1=0
                                    #while j1 < len(sbase):
                                    #    prime=sbase[j1]
                                    #    sqr=find_roots_poly([1,0,-value],prime)
                                    #    rr2=find_roots_poly([1,2*froot,-n*real_k],prime)
                                    #    print(" rr2: "+str(rr2)+" prime: "+str(prime))
                                    #    if len(sqr)!=2 or math.gcd(prime,k)!=1:
                                    #        j1+=1
                                    #        continue
                                    #
                                    #    rr=find_roots_poly([leading,-2*froot,n*k],prime)
                                    #    
                                    #    print(" rr: "+str(rr)+" prime: "+str(prime))
                                    #
                                    #
                                    #    j1+=1                            
                            
                            
                                    sys.exit()
                            
                            j+=1 
                    k+=1
                leading+=1
            i2+=1
        q+=1
    return

def find_r(mod,total):
    mo,i=mod,0
    while (total%mod)==0:
        mod=mod*mo
        i+=1
    return i



def enumerated_product(*args):
    yield from itertools.product(*(range(len(x)) for x in args))





def psieve_padic_solutions(prime,exp,n,k):
    blist=[]
    blist2=[]

    blist.append([prime,exp])
    blist2.append([prime,exp])
    rootlist=[] ##To do: precalculate..................
    rootlist2=[]
    p=0
    while p < prime**exp:
        disc=p**2-4*n*k
        nroots=quad_roots([1,0,-disc],prime)
        if len(nroots)<2:
            if len(nroots)==1:
                skip=0
                i=0
                while i < len(rootlist):
                    if rootlist[i]==p and rootlist2[i]==nroots[0]:
                        skip=1
                    i+=1
                if skip == 0:
              # if p not in rootlist:
                #if (len(rootlist)==0) or (rootlist[-1]!=p and rootlist2[-1] != nroots[0]): ##To do: Can change up the speed here by skipping these duplicated without needing this check..
                    rootlist.append(p)
               # if nroots[0] not in rootlist2:
                    rootlist2.append(nroots[0])
            p+=1
            continue
        for b in nroots:
            b=lift_root2([1,0,-disc],b,prime,exp)
            if b**2%prime**exp != disc%prime**exp:
                print("fatal: "+str(roots))
                sys.exit()
            roots=quad_roots([1,b,-n*k],prime)
            if len(roots)>1:
                for r in roots:
                 
                    r=lift_root2([1,b,-n*k],r,prime,exp)
                    if evaluate([1,b,-n*k],r)%prime**exp == 0:
                        skip=0
                        i=0
                        while i < len(rootlist):
                            if rootlist[i]==p and rootlist2[i]==b:
                                skip=1
                            i+=1
                        if skip == 0:
                        #if p not in rootlist:
                        #if (len(rootlist)==0) or (rootlist[-1]!=p and rootlist2[-1] != b): ##To do: Can change up the speed here by skipping these duplicated without needing this check..
                            rootlist.append(p)
                        #if b not in rootlist2:
                            rootlist2.append(b)
            elif len(roots)==1:
                der=get_derivative([1,b,-n*k])
                nb=evaluate(der,roots[0])
                r=quad_roots([1,nb,n*k],prime)
                for r2 in r:
                    r2=lift_root2([1,nb,n*k],r2,prime,exp)
                    if evaluate([1,nb,n*k],r2)%prime**exp == 0:
                        skip=0
                        i=0
                        while i < len(rootlist):
                            if rootlist[i]==p and rootlist2[i]==b:
                                skip=1
                            i+=1
                        if skip == 0:
                        #if p not in rootlist:
                       # if (len(rootlist)==0) or (rootlist[-1]!=p and rootlist2[-1] != b): ##To do: Can change up the speed here by skipping these duplicated without needing this check..
                            rootlist.append(p)
                        #if b not in rootlist2:
                            rootlist2.append(b)
        p+=1    

    
    blist.append(rootlist)
    blist2.append(rootlist2)

    return blist,blist2

def build_residues(sbase,n,lbase):
    resmaps=[]
    resmaps2=[]
    k_resmaps=[]
    r_resmaps=[]
    for prime in sbase:
        resmaps.append([])
        resmaps2.append([])

        k=0
        while k < prime:# and k < 1000:
            ##Hensel here isnt doing shit. I need to have a better look here first..........
            exp=1
            temp_plist,temp_plist2=psieve_padic_solutions(prime,exp,n,k)
            if len(temp_plist)>2:
                print("wtf")
                sys.exit()


            if len(temp_plist)>0:
                resmaps[-1].append(temp_plist)
                resmaps2[-1].append(temp_plist2)
            
         
            k+=1
        #if prime == 5:
           # print("resmaps: "+str(resmaps))
        
    for prime in lbase:
        k_resmaps.append({})
        khmap=k_resmaps[-1]
        r_resmaps.append({})
        rhmap=r_resmaps[-1]
        k=0
        while k < prime:# and k < 1000:
            singular_r=quad_roots([1,0,-n*k],prime)
                ##To do: implement lifting.. not working atm
            for r in singular_r:
                #print("prime: "+str(prime)+" k: "+str(k)+" temp_plist: "+str(temp_plist[1][i]))
                if (r**2-n*k)%prime !=0:
                    print("fatal123")
                    sys.exit()
                try:
                    klist=khmap[r]
                    klist.append(k)
                except Exception as e:
                    khmap[r]=[k]
                
                try:
                    rlist=rhmap[k]
                    rlist.append(r)
                except Exception as e:
                    rhmap[k]=[r]
            k+=1
  #      print("prime: "+str(prime)+" "+str(k_resmaps[-1]))
    #sys.exit()
    return resmaps,resmaps2,k_resmaps,r_resmaps

def get_partials(mod,list1):
    i=0
    new_list=[]
    while i < len(list1):
        prime=list1[i]
        new_list.append(prime)
        new_list.append([])
        k=0
        while k < len(list1[i+1]):
            r1=list1[i+1][k]
            aq = mod // prime
            invaq = modinv(aq%prime, prime)
            gamma = r1 * invaq % prime
            new_list[-1].append(aq*gamma)
           # lin+=aq*gamma
           # all_lin_parts.append(aq*gamma)
            k+=1
        i+=2
    

    return new_list



def get_derivative(f):
    res = [0]*(len(f)-1)
    for i in range(len(f)-1):
        res[i] = (len(f)-1-i)*f[i]
    return res

def lift_root2(coeffs, root, p, k):

   # coeffs = list(reversed(coeffs))
    deriv_coeffs = get_derivative(coeffs)

    fprime_at_root = evaluate(deriv_coeffs, root)%p
    r=root%p
    modulus=p
    for _ in range(1, k):
        modulus*=p
        f_val = evaluate(coeffs, r)%modulus
        fp_val = evaluate(deriv_coeffs, r)%modulus
        fp_inv = modinv(fp_val,modulus)
        r = (r - f_val * fp_inv) % modulus
    return r

def get_primes(start,stop):
    return list(sympy.sieve.primerange(start,stop))

def main(l_keysize,l_debug,l_base,l_key,l_lin_sieve_size,l_quad_sieve_size):
    global key,keysize,g_debug,base,key,lin_sieve_size,quad_sieve_size,lin_sieve_size2
    key,keysize,g_debug,base,lin_sieve_size,quad_sieve_size=l_key,l_keysize,l_debug,l_base,l_lin_sieve_size,l_quad_sieve_size
    lin_sieve_size2=lin_sieve_size
    start = default_timer() 

    if g_p !=0 and g_q !=0 and g_enable_custom_factors == 1:
        p=g_p
        q=g_q
        key=p*q
    if key == 0:
        print("\n[*]Generating rsa key with a modulus of +/- size "+str(keysize)+" bits")
        publicKey, privateKey,phi,p,q = generateKey(keysize//2)
        n=p*q
        key=n
    else:
        print("[*]Attempting to break modulus: "+str(key))
        n=key
    keysize=bitlen(n)
    sys.set_int_max_str_digits(1000000)
    sys.setrecursionlimit(1000000)
    bits=bitlen(n)
    primeslist=[]
    primeslist1=[]
    primeslist2=[]
    print("[i]Modulus length: ",bits)
    print("key: "+str(key))
    count = 0
    num=n
    while num !=0:
        num//=10
        count+=1
    print("[i]Number of digits: ",count)
    print("[i]Gathering prime numbers..")
    # only the first `base` primes (plus a little headroom for the n%p!=0 skips and
    # primeslist2) are ever used -- sieve just far enough instead of a fixed 20e6.
    pbound=max(2000,int((base+200)*(math.log(base+200)+math.log(math.log(base+200))+2)))
    print("pbound: "+str(pbound))
    primeslist.extend(get_primes(3,pbound))
    while len(primeslist)<base+200:
        pbound*=2
        primeslist[:]=get_primes(3,pbound)
    i=0
    while len(primeslist1) < base:
        if n%primeslist[i] !=0:
            primeslist1.append(primeslist[i])
        i+=1
    primeslist2.append(2)
    i=0
    while len(primeslist2) < 100:
        if n%primeslist[i] !=0:
            primeslist2.append(primeslist[i])
        i+=1
    launch(n,primeslist1,primeslist2)     
    duration = default_timer() - start
    print("\nFactorization in total took: "+str(duration))