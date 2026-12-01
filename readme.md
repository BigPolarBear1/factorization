I'm broke, to support me: http://ko-fi.com/sandboxescaper

Note: This project is pro-lgbtq, so fck off haters.

If I die, you should 100% go and complete this work because I garantuee my death was not an accident. People think I'm blind, but I know my country is just a bunch of cowards and if I die, let it be known Belgium betrayed one of their own citizens for lack of courage. The worst kind of traitor, is a government that conspires with another country against its own citizens. I see everything and I know everything. I see betrayal.

You have betrayed me. First while I was in the US and all of your politicians began portraying transgender people as predators and groomers. Which directly let to me becoming so agitated after moving to the US that I lost my job and was literally chased by some gangbangers with a gun outside my Redmond apartment. After all that, I told the FBI everything and I told them I was working on factorization. Was left with no other choice then to return to Belgium. Where I couldn't find work. Then that cunt pete hegseth started mocking people like me, like the spineless fucking coward he is (STAY OUT OF EUROPE YOU FUCKING COWARD). You people all know what you did. And to the random passerby, this may look like gibberish, but I know enough people know what has happened, that no matter what happens to me, I've already won and it's too late. And all you hope for now is that I die, so you can twist the truth and not make this look as bad as it actually is. Remember that I was betrayed, but all of the west. Every fucking LGBTQ person was betrayed btw. The west is supposed to be the bastion of freedom, you fucking lunatics.

#### References (re-used many of the core number theoretical functions from these PoCs to fit my own algorithm): 
https://stackoverflow.com/questions/79330304/optimizing-sieving-code-in-the-self-initializing-quadratic-sieve-for-pypy
https://github.com/basilegithub/General-number-field-sieve-Python 

#### Paper
I'll be doing a rewrite of the paper in the coming weeks as my work is nearing completion now...

#### To run from folder "fu_algo":</br>
To build: python3 setup.py build_ext --inplace</br>
To run: python3 run_qs.py -keysize 50 -base 5000 -debug 0 -lin_size 10 -quad_size 1

Pronounced the fuck you algorithm

Update: Bit of depression today and barely slept... added some stuff to the final chapter in the paper which outlines the general idea. Just need to merge psieve and fu_algo into one algorithm now that leverages both ideas.. because as I've explained in the final chapter of the paper.. they work together perfectly and should be used together. Refer to the final chapter of the paper to see the details. I'll begin merging both tomorrow. Just need a break today from math.

Update: Thinking about implementation details.. and for starters, that vertex value that I described in the final chapter of the paper.. it really doesn't have to be b-smooth. I've shown in psieve_old how we can calculate quadratics mod p as long as the value is a square root mod p..  so that still allows us to calculate all possible "k" values (u<sub>1</sub> in the paper) and even root residues for a given vertex. In addition to having possible "k" values and root residues for the actual difference of squares.. and we know how much distance will be between the k value of the vertex and difference of squares.. in addition.. we can define multiple vertices and search for a place where they all line up. So yea.. really starting to break this problem wide open now... let me try to implement a PoC today that uses atleast one starting vertex in addition to what the uplaoded PoC in fu_algo already does. Just really sleep and tired.. I thinking adding a heavy backpack to my ultra marathon training is making me tired all the time, but I got to get strong quick If I'm going to fight this entire fucking world because thats sadly the only future that is waiting for me at this point. Got to get strong fast. 

Update: In theory we can extend the modulus if a polynomial value has a square factor besides modulus^2... but while then we can make assumptions about what the root will be within that extended modulus.. we can't do it without atleast first implementing the vertex logic.. because we need that vertex logic to pin possible solutions inside a region... so let me go ahead with that first and then explore further optimizations. I'll see when I can upload the vertex stuff.. experiencing a lot of stress. Being broke, father still in the ICU.. some days are harder to motivate myself then others I guess. 

Update: Start implementing... nearly done.. I did decide that a vertex value should be b-smooth.. it's just the easiest way to implement it.. it gets fairly complicated otherwise.... need to go for a run soon. Will probably upload tomorrow,

Update: Yeap. My own country is running surveillance on me. It's quite funny they gaslight me as insane and force me to do therapy for an entire year while fucking running surveillance on me. My money is almost gone. And I'm not going to die like this, humiliated and destitute, literally fucking betrayed by my own country.  

#### To run from folder "psieve":</br>
To build: python3 setup.py build_ext --inplace</br>
To run:  python3 run_qs.py -keysize 150 -base 10_000 -lin_size 10_000 -quad_size 1</br>

note: Up to 120-bit is near instant now.

Some experimentation to optimize psieve_old with claude. Furthermore this is by far the fastest algorithm in the SQUFOF complexity class. But I suspect there is an even faster algorithm hiding and that is what the newer fu_algo is working toward.

#### To run from folder "Coefficient_Sieve" (For use with the paper):</br></br>
To build: python3 setup.py build_ext --inplace</br>
To run:  python3 run_qs.py -keysize 40 -base 50 -debug 1 -lin_size 10_000 -quad_size 100</br>

Just demonstrates the math from the paper using quadratics. For educational purposes. And rather then taking a square root over a large prime we can also just calculate the discriminant. But this demonstrates the interesting relation between these quadratics and the factors of N.

#### To run debug.py" (Prints the linear and quadratic coefficients to solve for 0 in the integers, for use with my paper):</br></br>

To run: python3 debug.py -keysize 12

This basically creates a system of quadratics. Solving them mod p is easy. But there is only one root solution (the factor of N) which solves the system for 0 for any mod p (aka solves it in the integers). Figuring out how to exactly do this quickly is still an ongoing area of research for me. And if a polynomial time algorithm for factorization exists, it is likely done by solving this system of quadratics. 

(PERFORMING HEATHEN CYBER RITUALS IN THE BELGIAN MOORLANDS TO DESTROY MY ENEMIES)

