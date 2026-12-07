I'm broke, to support me: http://ko-fi.com/sandboxescaper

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

Update: This is still missing one thing. So it calculates a correct root inside  vmod now. Which steeply increases the chance taking the gcd will work. But I need to figure out how to divide out that residue because its going to be some multiple of either p or q.. but the problem is that that multiple can be much larger then vmod so that needs to get divided out.. let me do some thinking when I get back from my run. I dont just want to be sieving for a square discriminant because in essense thats what psieve below already does... I want to solve this using residues.. 

Update: In the final chapter in the paper I gave an example where k = 3240 and thus divisible by the modulus. So we could just make it non-monic by moving the modulus into the leading coefficient.. I wonder if it is as simple as that... hmm. I'll go for a run and experiment when I'm back.

Update: OOOOOOOOOOOOOOOOOOOOOOOOOOOOOH. Oh yea that is it. Let me fix my PoC either tonight or tomorrow. So that example in the final chapter of the paper where k = 3240 and where we can move some multiple of 9 as leading coefficient.. That's very predictable when we can do that. I know exactly where to go from here. God damnit. Better late then never.

Update: A 0 mod p root can be divided out using the leading coefficient.... thats probably the final key I needed.. I'll upload a first attempt tomorrow... it's time to finish this.. I have no sympathy for the assholes trying to write me out of history like this, not after they literally gaslighted me for years as insane. Congrats shitheads, you all know what you did, and fuck everyone else for staying silent.

Update: I just had this thought.. I should probably focus on finding vertices that have atleast one 0 mod p root .. that will dramatically increase the chance when I divide them out to the leading coefficient that what remains will be p or q with a multiple (or just p or q completely divided out) that fits inside the modulus. And you know.. that completes my work finally.. so tomorrow I should upload a near final version (minus optimizations) .. by the end of the week it will be optimized.. and then straight to diophantine equations to attack ECC.. because fuck them. Years of my work and people are saying AI did it... wtf, traitors. I'm neither stupid nor blind. 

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
