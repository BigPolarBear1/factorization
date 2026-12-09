Im broke, to support me: http://ko-fi.com/sandboxescaper

I'm still looking for work. Belgian citizenship but my life in this country has been a complete dead end. Will move abroad, please contact ASAP because my financial situation is quite dire: big_polar_bear1@proton.me

Note: This project is pro-lgbtq, so fck off haters.

Note2: I have been uploading my work to github publically since the 23rd of August 2024 (now in privated repos). My first iteration back then had already done most of the breakthroughs, but it took a few additional years to grow my math skills to truely connect everything. Just in case anyone tries to retroactively claim I did this with AI to downplay this, because that's the world we live in now.

#### References (re-used many of the core number theoretical functions from these PoCs to fit my own algorithm): 
https://stackoverflow.com/questions/79330304/optimizing-sieving-code-in-the-self-initializing-quadratic-sieve-for-pypy
https://github.com/basilegithub/General-number-field-sieve-Python 

#### Paper
I'll be doing a rewrite of the paper in the coming weeks as my work is nearing completion now...

#### To run from folder "fu_algo":</br>
To build: python3 setup.py build_ext --inplace</br>
To run: python3 run_qs.py -keysize 40 -base 50 -debug 0 -lin_size 10 -quad_size 1

Pronounced the fuck you algorithm

Update: One of the big things still missing is utilizing the leading coefficient. Let me see.. I think simplicity wins, and I should probably just add a new dimension to my interval. Because that leading coefficient works as a divisor... so it has a high chance of pulling a solution outside the sieve region inside the sieve region. Furthermore, I think I should probably keep focusing on improving my chances of succesfully taking the GCD rather then focusing on getting a square discriminant in Z.... which is what psieve below already does. Let me add a second dimension for the leading interval.. after that I can continue to focus on improving it using bit operations. I'll ignore that until I'm happy with the shape of the algorithm... 

Update: I think I settled on an approach. First get an initial modulus with singular roots. Then add another dimension representing the leading coefficients. Then sieve that interval using quadratic residues like psieve does. There's probably some bit math so that I can only focus on the columns that are valid inside what is currently called vmod in the PoC. I'll worry about optimizations next though. First get the structure right. I just need to blaze past psieve into 200 bit+ territory and I can start making noise about my work and prevent this shit that people are trying to pull. I'm certain I can pivot quickly into diophantine equations aswell... because thats literally what I'm doing right now already.. solving a very particular diophantine equation representing semi-primes. I'm not going to be written out of history this trivially. Not without a fight till the bitter end.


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

#### Rants

You have betrayed me. First while I was in the US and all of your politicians began portraying transgender people as predators and groomers. Which directly let to me becoming so agitated after moving to the US that I lost my job and was literally chased by some gangbangers with a gun outside my Redmond apartment. After all that, I told the FBI everything and I told them I was working on factorization. Was left with no other choice then to return to Belgium. Where I couldn't find work. Then that cunt pete hegseth started mocking people like me, like the spineless fucking coward he is (STAY OUT OF EUROPE YOU FUCKING COWARD). You people all know what you did. And to the random passerby, this may look like gibberish, but I know enough people know what has happened, that no matter what happens to me, I've already won and it's too late. And all you hope for now is that I die, so you can twist the truth and not make this look as bad as it actually is. Remember that I was betrayed, by all of the west. Every fucking LGBTQ person was betrayed btw. The west is supposed to be the bastion of freedom, you fucking lunatics.

Whatever is going to happen this month (december 2026) just know that I will never, for the rest of my life forgive this world that I was put in such a helpness situation where I couldn't do anything for my father. My father deserved better then what is happening right now, and had things gone differently, I could have made a change to his situation. And to be honest, Belgium should, dedicate every possible resource it has to his recovery, no matter the cost, as if he was more important then the fucking king himself (because he is), or risk me just fucking off to a country like China the first chance I get, because that's where this is going right now.
