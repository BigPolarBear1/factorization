#!python
#cython: language_level=3
#cython: profile=False
#cython: overflowcheck=False
###Author: Essbee Vanhoutte
###WORK IN PROGRESS!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
###Cuda_QS_Variant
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
from sympy.ntheory.residue_ntheory import jacobi_symbol
from sympy import kronecker_symbol


min_lin_sieve_size=10_000
max_bound=10_000_000
key=0                 #Define a custom modulus to factor
build_workers=8
keysize=150           #Generate a random modulus of specified bit length
workers=1 #max amount of parallel processes to use
quad_co_per_worker=1 #Amount of quadratic coefficients to check. Keep as small as possible.
base=1_000
qbase=10
lin_sieve_size=1
lin_sieve_size2=10_000_000
quad_sieve_size=10
g_debug=0 #0 = No debug, 1 = Debug, 2 = A lot of debug
g_lift_lim=0.5
thresvar=30  ##Log value base 2 for when to check smooths with trial factorization. Eventually when we fix all the bugs we should be able to furhter lower this.
thresvar2=30
dupe_max_prime=1_000_000
lp_multiplier=2
min_prime=1
g_max_diff_similar=5
g_enable_custom_factors=0
g_p=107
g_q=41
mod_mul=0.5
g_max_exp=20
quad_per_interval=1
lift_lim=1
k_max = 12#_000
b_max=10_000
quad_sign="neg" 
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
    sbase=copy.deepcopy(primeslist[0:15])
  #  print("sbase: "+str(sbase)+" primeslist: "+str(primeslist))
    print("[i]Building psieve Residue Map (to do: some duplication here from merging two algos, fix later)")
    resmaps,resmaps2=build_residues(sbase,n)
    print("[i]Finished building... ")
    psieve(n,resmaps,resmaps2,sbase,primeslist)
    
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

        roots=find_roots_poly([1,co,-n*k_test],prime)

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
        sqr=find_roots_poly([1,0,-a], prime) 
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
        sqr=find_roots_poly([1,0,-a], prime) 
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


def vertex_find_k(local_factors,n):
    ##To do: For exp > 1 we dont need to iterate all k values... fix later
    vertex_modulus=[]
    vertex_m=1

    i3=0
    while i3 < len(local_factors):
        prime=local_factors[i3][0]
                                
        exp=local_factors[i3][1]
        vertex_m*=prime**exp
        vertex_modulus.append([])
        k=0
        while k < prime**exp:
            vertex_modulus[-1].append([])
            roots=find_roots_poly([1,0,-n*(k)],prime)
            if len(roots)==2: ##Fix singular later?
                if exp > 1:
                    i4=0
                    while i4 < len(roots):
                        roots[i4]=lift_root2([1,0,-n*(k)],roots[i4],prime,exp)
                        i4+=1
            
                vertex_modulus[-1][-1].extend(roots)
            k+=1
        i3+=1

       # print("vertex_modulus: "+str(vertex_modulus))
       # sys.exit()

    return vertex_modulus

def psieve(n,resmaps,resmaps2,sbase,lbase):
    #  to do: I should be able to calculate a modular square root.....
    dupe_map={}
    fb_map = {val: i for i, val in enumerate(sbase)}
    gcdtested_global=0
    gcdtested_global2=0
    debug_seen=[]
    mpind=0
    while mpind < len(lbase):
        mod_prime=lbase[mpind]
        mod_exp=1
        while mod_exp < 6:
            modulus=mod_prime**mod_exp
            k_test=1
            while k_test < modulus**2:
                if k_test%mod_prime==0:
                    k_test+=1
                    continue
                
                roots=find_roots_poly([1,0,-n*k_test],mod_prime)
                for r1b in roots:
                    r1=lift_root2([1,0,-n*k_test],r1b,mod_prime,mod_exp*2)
                    modulus=mod_prime**mod_exp
                    vertex_k=math.floor((modulus**2)/n)
                   # vertex_k=2
                    vertex_value1=modulus**2-n*vertex_k 
                 #   if vertex_value1 < 500 and vertex_value1%mod_prime!=0:
                 #       print("@@@@@@vertex_value1: "+str(vertex_value1)+" vertex_k: "+str(vertex_k))
                 #   else: 
                 #       continue
                    local_factors, value = factorise_fast(vertex_value1,lbase)
                    if abs(value) !=1:
                        mod_exp+=1
                        continue
                    print("Trying discriminant root: "+str(r1)+" finite field exponent: "+str(mod_exp)+" modulus p^e: "+str(modulus)+" k: "+str(k_test)+" vertex value factors: "+str(local_factors)+" vertex value: "+str(vertex_value1))#+" disc: "+str(disc))
                    disc=r1**2-n*k_test
                    if disc%(modulus**2)!=0:
                        print("fatal")

                    co_temp=(r1*2)%(modulus**2)
                    if co_temp%2!=0:
                        co_temp+=modulus**2

                    vertex_residues=vertex_find_k(local_factors,n)
                    u2interval=array.array("i",[1]*100_000)
                    u=0
                    while u < len(local_factors):
                        prime=local_factors[u][0]**local_factors[u][1]
                        k=0
                        while k < prime:
                            if len(vertex_residues[u][(k+vertex_k)%prime]) ==0:
                                dist=solve_lin_con(modulus**2,k-k_test,prime)
                                while dist < len(u2interval):
                                    u2interval[dist]=0
                                    dist+=prime
                            k+=1
                        u+=1

                    u=0
                    while u < len(sbase):
                        prime=sbase[u]
                        if vertex_value1%prime == 0 or mod_prime == prime:
                            u+=1
                            continue
                        sqr=find_roots_poly([1,0,-vertex_value1],prime)
                        if len(sqr)>0:
                            k=0
                            while k < prime:
                               # colist2=resmaps[u][(k+vertex_k)%prime][1]
                                colist=resmaps2[u][(k+vertex_k)%prime][1]
                                if ((2)*sqr[0])%prime not in colist: 
                                    if jacobi(vertex_value1*1**2+n*(k+vertex_k),prime)==1:
                                        print("fatal error")
                                        sys.exit()
                                    dist=solve_lin_con(modulus**2,k-k_test,prime)
                                 #   if dist == 0 and k%prime == 40%prime: 
                                 #       print("wtf: "+str(k)+" prime: "+str(prime)+" colist: "+str(colist)+" colist2: "+str(colist2)+" colistprime: "+str(resmaps[u][k][0])+" k: "+str(k)+" sqr: "+str(sqr))
                                    while dist < len(u2interval):
                                        u2interval[dist]=0
                                        dist+=prime
                                k+=1

                        u+=1
                    co=co_temp
                    u2=0
                    while u2 < len(u2interval): #can be sieved or CRT'ed
                        if u2interval[u2]==0:# and ((k_test)+(modulus**2)*u2)%(modulus*vertex_value1) != 48437592%(modulus*vertex_value1):
                            u2+=1
                            continue
                        
                        start_k=((k_test)+(modulus**2)*u2)#%(modulus*vertex_value1) 
                   #     print("checking k: "+str(start_k)+" co: "+str(co))
                        fail=0
                        vertex_modulus=[]
                        vertex_m=1
                        u=0
                        while u < len(local_factors):
                            prime=local_factors[u][0]**local_factors[u][1]
                            vertex_m*=prime
                            vertex_modulus.append(prime)
                            if len(vertex_residues[u][(start_k+vertex_k)%prime]) ==0:
                                fail=1
                                print("should never happened since its pre-sieved")
                                sys.exit()
                            vertex_modulus.append(vertex_residues[u][(start_k+vertex_k)%prime])
                            u+=1
                        if fail ==1:
                            #print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!failed")
                            u2+=1
                            continue
                          #  print("vertex_modulus: "+str(vertex_modulus)+" start_k: "+str(start_k))
                        vertex_modulus=get_partials(vertex_m,vertex_modulus)
                        enum=[]
                        v=0
                        while v < len(vertex_modulus):
                            enum.append(vertex_modulus[v+1])
                            v+=2
                        for idx in enumerated_product(*enum):
                            l=0
                            v=0
                            while v < len(idx):
                                ind=idx[v]
                                l+=enum[v][ind]
                                v+=1
                            l%=vertex_m
                            #    print("l: "+str(l)+" vertex_m: "+str(vertex_m))
                            if (l**2-n*(start_k+vertex_k))%vertex_m !=0:
                                print("fatal erro23r")
                                sys.exit()
                            dist=solve_lin_con((2*modulus**2),(2*l)-co,vertex_m)
                            adjusted_co=co+(2*modulus**2)*dist
                            adjusted_modulus=(2*modulus**2)*vertex_m
                               # print("adjusted_co: "+str(adjusted_co)+" adjust_modulus: "+str(adjusted_modulus)+" start_k:"+str(start_k))
                            if (adjusted_co**2-4*n*(start_k+vertex_k))%vertex_m !=0:
                                print("fatal erro22r")
                                sys.exit()



                            co2=adjusted_co
                            disc=co2**2-4*n*start_k


                            dist=[]
                            dist_mod=1
                            u=0
                            while u < len(local_factors):
                                prime=local_factors[u][0]**local_factors[u][1]
                              # print("4387*48437592: "+str((4387*48437592)%prime)+" "+str((n*(start_k-vertex_k))%prime))
                                roots=find_roots_poly([1,2*modulus,-(n*vertex_k)-(n*(start_k-vertex_k))],prime)
                                r1mod=r1%modulus
                                dist.append(prime)
                                dist.append([])
                                dist_mod*=prime
                                for root in roots:
                                    dis=solve_lin_con(modulus,root-r1mod,prime)
                                    dist[-1].append(dis)
                                dist=get_partials(dist_mod,dist)
                                denum=[]
                                u3=0
                                while u3 < len(dist):
                                    denum.append(dist[u3+1])
                                    u3+=2
                                for idx in enumerated_product(*denum):
                                    l=0
                                    u3=0
                                    while u3 < len(idx):
                                        ind=idx[u3]
                                        l+=denum[u3][ind]
                                        u3+=1
                                    l%=dist_mod
                                    candidate=r1mod+l*modulus
                                    rind=0
                                    while rind < 10000:
                                        candidate2=candidate+rind*(modulus*dist_mod)
                                        gcdtest=math.gcd(candidate2,n)

                                        if gcdtest !=1 and gcdtest !=n:
                                           # if candidate2 == 11228*41:
                                            print("Factors of "+str(n)+" are: "+str(gcdtest)+" and "+str(n//gcdtest)+" root: "+str(candidate2)+" root//gcdtest: "+str(candidate2//gcdtest)+" rind: "+str(rind)+" r1mod: "+str(r1mod)+" candidate: "+str(candidate))#+" new_k: "+str(start_k)+" disc: "+str(disc)+" u2: "+str(u2)+" b: "+str(co2)+" gcdtested_global: "+str(gcdtested_global)+" fpval: "+str(fpval)+" rr2%modulus: "+str(rr2)+" r1: "+str(r1)+" root_dist: "+str(root_dist))

                                            sys.exit()

                                        rind+=1
                                    #print("l: "+str(l)+" r1mod+l*modulus: "+str(r1mod+l*modulus))
                               # print("vertex_residues: "+str(vertex_residues[u][(start_k+vertex_k)%prime])+" roots: "+str(roots)+" r1: "+str(r1)+" r1mod: "+str(r1mod)+" dist: "+str(dist))
                                u+=1


                            if 0:
                                if disc%modulus**2 !=0:
                                    print("aaaaaaaaah fatal error")
                                
                                fprime=sbase[-1]
                                rr=find_roots_poly([1,2*modulus,-n*start_k],fprime)
                                fexp=15
                                for rr2 in rr:
                                    rr2=lift_root2([1,2*modulus,-n*start_k],rr2,fprime,fexp)
                                    if rr2%modulus == r1%modulus and rr2%n !=0: ##To do: This condition is important.. should check how to force it though...
                                        root_dist=(rr2-r1)//modulus
                                        gcdtest=math.gcd(rr2,n)
                                        gcdtested_global+=1
                                        fpval=evaluate([1,2*modulus,-n*start_k],rr2)
                                        print("gcdtested_global: "+str(gcdtested_global)+" fpval: "+str(fpval)+" rr2: "+str(rr2))#+" rr2: "+str(rr2%modulus)+" r1: "+str(r1)+" (tpval2-n*h)-step_dist**2: "+str((tpval2-n*h)-step_dist**2))


                                    #f=0 
                                    #while f < len(sbase):
                                    #    prime=sbase[f]
                                    #    sqr=find_roots_poly([1,0,-vertex_value1], prime) 
                                    #    if len(sqr)>1 and vertex_value1%prime != 0 and (start_k+vertex_k)%prime!=0:# or a%modulus != 0:
                                    #
                                    #        disc_a=(co2)**2-4*n*(start_k+vertex_k)
                                    #        diva=modinv(vertex_value1,prime)
                                    #        disc_a=(disc_a*diva)%prime
                                    #        if jacobi(disc_a,prime) == -1:
                                    #            print("Fatal error: "+str(prime)+" start_k: "+str(start_k)+" vertex_k "+str(vertex_k)+" sqr: "+str(sqr)+" vertex_value: "+str(vertex_value1)+" co2**2-4*n*(start_k+vertex_k): "+str(co2**2-4*n*(start_k+vertex_k)))
                                    #              #      sys.exit()
                                    #    f+=1
                                        
                                    #disc_a=(2*modulus)**2+4*n*(start_k-vertex_k)
                                    #print("disc_a: "+str(disc_a%vertex_value1)+" disc_a: "+str(disc_a))
                                    #if math.isqrt(disc)**2 == disc:
                                    #    rem=disc//((modulus**2)*4)
                                    #    rem=math.isqrt(rem)
                                    #    if rem**2*modulus**2*4 != disc:
                                    #        print("fatal error123")
                                    #        sys.exit()
                                    #    reminv=modinv(rem,n)
                                    #    div2=modinv(2,n)
                                    #    co2_test=(co2*reminv)%n
                                    #    co2_test=(co2_test*div2)%n
                                    #    co2_test_disc= (co2_test**2)%n
                                    #    if co2_test_disc != (modulus**2)%n:
                                    #        print("error")
                                    #    if co2_test > modulus:
                                    #        if (co2_test**2-modulus**2)%(n)!=0:
                                    #            print("fatal: "+str(disc)+" co2: "+str(co2)+" co2_test: "+str(co2_test))
                                    #        new_k2=(co2_test**2-modulus**2)//(n)
                                    #        test_disc2=co2_test**2-n*new_k2
                                    #        test_disc=co2_test**2-n*(new_k2+vertex_k)
                                    #    else: 
                                    #        if (modulus**2-co2_test**2)%(n)!=0:
                                    #            print("fatal")
                                    #        new_k2=(modulus**2-co2_test**2)//(n)
                                    #        test_disc2=co2_test**2+n*new_k2
                                    #        test_disc=co2_test**2+n*(new_k2-vertex_k)
                                    #
                                    #    if test_disc != vertex_value1:
                                    #        print("error....")
                        
                                            
                                    #    print("test_disc: "+str(test_disc)+" vertex_value1: "+str(vertex_value1)+" disc_a: "+str(disc_a)+" new_k2: "+str(new_k2)+" k_test: "+str(k_test))

                                        if gcdtest !=1 and gcdtest !=n:
                                            print("Factors of "+str(n)+" are: "+str(gcdtest)+" and "+str(n//gcdtest)+" new_k: "+str(start_k)+" disc: "+str(disc)+" u2: "+str(u2)+" b: "+str(co2)+" gcdtested_global: "+str(gcdtested_global)+" fpval: "+str(fpval)+" rr2%modulus: "+str(rr2)+" r1: "+str(r1)+" root_dist: "+str(root_dist))

                                            sys.exit()

                            
                        u2+=1

                    #break
                  #  sys.exit()
                k_test+=1      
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
        nroots=find_roots_poly([1,0,-disc],prime)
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
            roots=find_roots_poly([1,b,-n*k],prime)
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
                r=find_roots_poly([1,nb,n*k],prime)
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

def build_residues(sbase,n):
    resmaps=[]
    resmaps2=[]
    for prime in sbase:
        resmaps.append([])
        resmaps2.append([])
        k=0
        while k < prime and k < 1000:
            ##Hensel here isnt doing shit. I need to have a better look here first..........
            exp=1
            temp_plist,temp_plist2=psieve_padic_solutions(prime,exp,n,k)
           # if prime == 5:
           #     print("resmaps: "+str(temp_plist)+" k: "+str(k))
            if len(temp_plist)>0:
                resmaps[-1].append(temp_plist)
                resmaps2[-1].append(temp_plist2)
            k+=1
        #if prime == 5:
           # print("resmaps: "+str(resmaps))
   # sys.exit()
    return resmaps,resmaps2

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

def main(l_keysize,l_workers,l_debug,l_base,l_key,l_lin_sieve_size,l_quad_sieve_size):
    global key,keysize,workers,g_debug,base,key,lin_sieve_size,quad_sieve_size,max_bound,lin_sieve_size2
    key,keysize,workers,g_debug,base,lin_sieve_size,quad_sieve_size=l_key,l_keysize,l_workers,l_debug,l_base,l_lin_sieve_size,l_quad_sieve_size
    lin_sieve_size2=lin_sieve_size
    start = default_timer() 
    if max_bound > lin_sieve_size:
        max_bound = lin_sieve_size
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
    primeslist.extend(get_primes(3,20000000))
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