#!python
#cython: language_level=3
#cython: profile=False
#cython: overflowcheck=False
###Author: Essbee Vanhoutte
###WORK IN PROGRESS!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
###This code is pro-LGBTQ.

##References: I have borrowed many of the optimizations from here: https://stackoverflow.com/questions/79330304/optimizing-sieving-code-in-the-self-initializing-quadratic-sieve-for-pypy


import pstats, cProfile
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

bslow=0   # 0 = lattice sieve (new); 1 = old slow reference, for verification
g_verify=0   # 1 = cross-check every lattice result against the slow scan (assert equal)
g_verify_roots=0   # 1 = assert quad_roots matches find_roots_poly (as a set) on every call
psieve_chunk=2^16   # 0 = full-region survivor list (current); >0 = chunked early-exit, this many 64-bit words per chunk

vertice_interval_len=10_000
vertex_min_bits=10
vertex_max_bits=15
threshold=14
upper_bound=10_000_000
key=0                 #Define a custom modulus to factor
keysize=150           #Generate a random modulus of specified bit length
workers=1 #max amount of parallel processes to use
base=1_000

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

def launch(n,primeslist,primeslist2):
    sbase=copy.deepcopy(primeslist[0:30])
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

def calculate_modulus_root(n,prime_ind,mod_exp,sbase,k_test,resmaps,resmaps2,co,co2):
    prime=sbase[prime_ind]
    colist=resmaps[prime_ind][k_test%prime][1]
    colist2=resmaps2[prime_ind][k_test%prime][1]
    modulus=prime**mod_exp

    exponent=mod_exp
    co2_res=[]
    modr=[]
    col=[]

   # co2=[]
   # r2=[]
    j=0
    while j < len(colist2):
        if colist2[j]==co%(prime):
            if colist[j] not in co2_res:
                co2_res.append(colist[j])
        j+=1
    if len(co2_res) == 0:
       # print("wtf should never happen")
        #sys.exit()
        return -1,col
       # fail_glob=1
       # break
                
    i=0
    while i < len(co2_res):      
        c=co2_res[i]   
        r=-1

        roots=quad_roots([1,co,-n*k_test],prime)

        for r1 in roots:
            r1=lift_root2([1,co,-n*k_test],r1,prime,exponent)

            if evaluate([1,-c,n*k_test],r1)%prime==0:
                if r1 != 0:
      
                    col.append(c)
                    modr.append(r1)

                  #  if co2 == 1772:
                  #      print("c: "+str(c)+" roots: "+str(roots)+" co2_res: "+str(co2_res)+" r: "+str(r))
        i+=1
    return modr,col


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

def find_vertices(lbase,n,threshold,modulus,k_resmaps,fb_map2):
    vertex_values=[]
    vertex_factors=[]
    vertex_k_list=[]
    complete_vertex_values=[]
    #To do: We can combine vertices found at different mod_exp.. but thats a work item for later.

    vertex_k_start=math.floor((modulus**2)//n)
    vk_ind=0
    while vk_ind < vertice_interval_len:      ###To do: Note can be sieved
        vertex_k=vertex_k_start-vk_ind
        vertex_value1=modulus**2-n*vertex_k 
          
        if math.gcd(vertex_value1,modulus)!=1:#%mod_prime==0:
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
            if vertex_k%local[0] not in k_resmaps[ind][modulus%local[0]]:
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
                return vertex_values,vertex_factors,vertex_k_list,complete_vertex_values            
        vk_ind+=1
    return vertex_values,vertex_factors,vertex_k_list,complete_vertex_values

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
                    roots=r_resmaps[ind][(k+vertex_k)%prime]
                except Exception as e:
                 #   print("prime: "+str(prime)+" k+vertex_k "+str((k+vertex_k)%prime)+" vertex_k: "+str(vertex_k%prime))
                    #dist=solve_lin_con(modulus**2,k-k_test,prime)
                    dist=k
                    while dist < len(u2interval):
                        u2interval[dist]=0
                        dist+=prime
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

def vertices_to_intervals(vertex_values,vertex_factors,vertex_k_list,n,resmaps2,sbase,k_resmaps,fb_map2,r_resmaps,complete_vertex_values):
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
        u2interval=array.array("i",[1]*abs(vertex_value1))
        mark_interval_from_vertex(local_factors,n,u2interval,vertex_k,k_resmaps,fb_map2,r_resmaps,resmaps2,vertex_value1,sbase,complete_vertex_value)
       

        interval_list.append(u2interval)
        vk_ind+=1
        #sys.exit()
    return interval_list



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
    
    interval=array.array("i",[1]*10_000)
    i=0
    while i < len(sbase):
        prime=sbase[i]
        if modulus%prime ==0 or start_k%prime ==0:
            i+=1
            continue
    #    a=0
        #while a < prime:
        #s=solve_lin_con(a,start_k,prime) 
        poly=[1,2*modulus,-n*((start_k)%prime)]
        r=find_roots_poly(poly,prime)
          #  print("prime: "+str(prime)+" r: "+str(r)+" a: "+str(a))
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
            constraints.append(ks[vk:]+ks[:vk])   # rotate so pattern[k]=ks[(k+vk)%prime]
            u+=1
        vk_ind+=1
    return constraints

def psieve(n,resmaps,resmaps2,sbase,lbase,k_resmaps,r_resmaps):
    #  to do: I should be able to calculate a modular square root.....
    dupe_map={}
    fb_map = {val: i for i, val in enumerate(sbase)}
    fb_map2 = {val: i for i, val in enumerate(lbase)}
    # key-indicator array per lbase prime (fixed for this n): keyset[ind][k]=1 iff k is a
    # key of r_resmaps[ind]. Built once; vertices_to_constraints just rotates it.
    keyset=[]
    for _ind in range(len(lbase)):
        _arr=array.array('i',[0])*lbase[_ind]
        for _kk in r_resmaps[_ind]:
            _arr[_kk]=1
        keyset.append(_arr)
    gcdtested_global=0
    gcdtested_global2=0
    debug_seen=[]
    mpind=0
    while mpind < len(lbase):
        mod_prime=lbase[mpind]
        optimal_exp=math.log(math.isqrt(n),mod_prime)
        mod_exp=1#math.floor(optimal_exp)
        print("[i]Trying prime: "+str(mod_prime))
        while mod_exp <100:
            
       # while mod_exp < 5:
           # modulus=mod_prime**mod_exp
       
     #   mod_exp=1
            modulus=mod_prime**mod_exp
        
            vertex_values,vertex_factors,vertex_k_list,complete_vertex_values=find_vertices(lbase,n,threshold,modulus,k_resmaps,fb_map2)



            if len(vertex_values)<threshold:
                mpind+=1
                continue
            if bslow == 1:
                ## --- OLD path: combined per-vertex big-int patterns + slow scan (reference) ---
                constraints=vertices_to_intervals(vertex_values,vertex_factors,vertex_k_list,n,resmaps2,sbase,k_resmaps,fb_map2,r_resmaps,complete_vertex_values)
            else:
                ## --- NEW: per-prime patterns straight from keyset (no big-int / unpack) ---
                constraints=vertices_to_constraints(vertex_factors,vertex_k_list,fb_map2,keyset)

            if not constraints or any(len(row) == 0 for row in constraints):
                _chunks = []
            else:
                period = math.lcm(*(len(row) for row in constraints))
                limit = min(period, upper_bound)
                if bslow == 1:
                    matching_indices = [k for k in range(limit) if all(row[k % len(row)] == 1 for row in constraints)]
                    if len(matching_indices) > 0 and matching_indices != [0]:
                        print("Indices where all cycles have 1: " + str(matching_indices) + " period: " + str(period))
                    _chunks = [matching_indices]
                elif psieve_chunk > 0:
                    ## chunked early-exit: stream survivors over [0,limit) in psieve_chunk-word
                    ## chunks; the start_k loop below sys.exit on a hit, so later chunks are
                    ## never computed (and the bitmap never exceeds one chunk).
                    _chunks = latsieve.region_survivors_chunked(constraints, limit, psieve_chunk)
                else:
                    matching_indices = latsieve.region_survivors(constraints, 0, limit).tolist()
                    if g_verify:
                        _ref = [k for k in range(limit) if all(row[k % len(row)] == 1 for row in constraints)]
                        if matching_indices != _ref:
                            print('LATTICE MISMATCH len(lat)=%d len(ref)=%d limit=%d' % (len(matching_indices), len(_ref), limit)); sys.exit(1)
                    if len(matching_indices) > 0 and matching_indices != [0]:
                        print("Indices where all cycles have 1: " + str(matching_indices) + " period: " + str(period))
                    _chunks = [matching_indices]
            for tlist in _chunks:
                if not isinstance(tlist, list):
                    tlist = tlist.tolist()
                it=0
                while it < len(tlist):
                       # counts = [sum(col) for col in zip(*interval_list)]
               #best_index = tlist[it]#max(range(len(counts)), key=counts.__getitem__)
                    start_k=tlist[it]#((k_test)+(modulus**2)*best_index)#%(modulus*vertex_value1) 
                    if start_k == 0:
                        it+=1
                        continue
                       # print("best_index: "+str(best_index)+" tlist: "+str(len(tlist))+" start_k: "+str(start_k))

                    fail123=sieve_leading(start_k,modulus,sbase,n)
                  #  print("fail: "+str(fail123))
                    if fail123 == 0: #to do: Need to build a sieve interval...............
                        it+=1
                        continue
                    leading=1
                    while leading < 100: ###Note: This can be sieved
                        vmod=1
                        done=0
                        vrlist=[]
                        vk_ind=0
                        while vk_ind < len(vertex_values):

                            vind=vk_ind#matching_list_indices[vk_ind]
                            local_factors=vertex_factors[vind]
                            vertex_k=vertex_k_list[vind]
                            vertex_value1=vertex_values[vind]
                         #   vrlist.append([])
                            u=0
                            while u < len(local_factors):
                            
                                ###To do: Wont work if exponent > 2
                                prime=local_factors[u][0]**local_factors[u][1]
                                if vmod%prime ==0:
                                    u+=1
                                    continue
                            
                                if leading%prime ==0:
                                    u+=1
                                    continue
                                vmod*=prime
                                s=solve_lin_con(leading,start_k,prime) 
                                roots=quad_roots([leading,2*modulus,-n*s],prime)
                             ##   der=get_derivative([1,2*modulus,-n*start_k])
                            ##    v0=[1,-2*modulus,n*vertex_k]
                          ##      froots=[]
                                vertex_points=[]
                                
                                for ro in roots:
                            #TO DO: Observation: This should always be the same as the residues in roots... because otherwise it wouldn't have passed sieving
                                   ## co2=evaluate(der,ro)
                                  ##  v1=[1,-co2,n*(start_k+vertex_k)]
                                   ## v0_r=find_roots_poly(v0,prime)
                                   ## v1_r=find_roots_poly(v1,prime)
                                   ## if len(v0_r)!=1 or len(v1_r)!=1:
                                   #     print("fatal")
                                   #     #print("co2: "+str(co2%prime)+" prime: "+str(prime)+" v0_r: "+str(v0_r)+" v1_r: "+str(v1_r)+" roots: "+str(roots))#+" v1_r-v0_r: "+str((v1_r[0]-v0_r[0])%prime)+" roots: "+str(roots))
                                    vertex_points.append((ro)%prime)
                                    #if (v1_r[0]-v0_r[0])%prime not in roots:
                                    #    print("wtf")
                                    ##To do: Only one of these roots should be valid.. fix this before implementing multiple vertices
     
                                vrlist.extend([prime,vertex_points])
                                if vmod > n**0.6:
                                    done=1
                                    break
                                u+=1
                            if done ==1:
                                break
                            vk_ind+=1


                      #  print(vrlist)
                


                       # vmod=1

       
                        disc=modulus**2+n*start_k
                        #if leading == 90 and start_k == 3240:
                           # print(res)
                              #  print(l)
                          #  sys.exit()
                       # if math.isqrt(disc)**2 == disc:
                       #     print("Found one: "+str(disc**0.5))
                    #    print("vmod: "+str(vmod))
                      #  print("res: "+str(res))
                      #  sys.exit()
                        vmod_res=get_partials(vmod,vrlist)
                        enum=[]
                        i=0
                        while i < len(vmod_res):
                        
                            enum.append(vmod_res[i+1])
                            i+=2
                        for idx in enumerated_product(*enum):
                            l=0
                            i=0
                            while i < len(idx):
                                ind=idx[i]
                                l+=enum[i][ind]
                                i+=1
                            l%=vmod

                        
                           # div=modinv(leading,vmod)
                            s=solve_lin_con(leading,start_k,vmod) 
                            poly=[leading,2*modulus,-n*((s)%vmod)]
                            pval=evaluate(poly,l)
                            gcdtest=math.gcd(l,n)

                            gcdtested_global+=1
                            if gcdtest!=1 and gcdtest!=n and pval%n ==0:
                              #  print("testinterval: "+str(testinterval[leading]))
                                print("Factors of "+str(n)+" are: "+str(gcdtest)+" and "+str(n//gcdtest)+" root: "+str(l)+" gcdtested_global: "+str(gcdtested_global)+" pval: "+str(pval)+" pval%n: "+str(pval%n)+" pval%vmod "+str(pval%vmod)+" start_k: "+str(start_k)+" vmod: "+str(vmod)+" leading: "+str(leading)+" k/a: "+str((s)%vmod))#+" disc: "+str(disc**0.5))#+" root//gcdtest: "+str(candidate2//gcdtest)+" rind: "+str(rind)+" r1mod: "+str(r1mod)+" candidate: "+str(candidate)+" gcdtested_global: "+str(gcdtested_global)+" u2: "+str(u2)+" pval: "+str(pval)+" vertex_k: "+str(vertex_k)+" start_k: "+str(start_k))#+" new_k: "+str(start_k)+" disc: "+str(disc)+" u2: "+str(u2)+" b: "+str(co2)+" gcdtested_global: "+str(gcdtested_global)+" fpval: "+str(fpval)+" rr2%modulus: "+str(rr2)+" r1: "+str(r1)+" root_dist: "+str(root_dist))
                             #   print("interval: "+str(testinterval))
                                sys.exit()

                        leading+=1


                    it+=1
  
            mod_exp+=1

        mpind+=1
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

    sys.set_int_max_str_digits(1000000)
    sys.setrecursionlimit(1000000)
    bits=bitlen(n)
    primeslist=[]
    primeslist1=[]
    primeslist2=[]
    print("[i]Modulus length: ",bitlen(n))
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