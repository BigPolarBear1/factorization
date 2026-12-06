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
To run: python3 run_qs.py -keysize 30 -base 500 -debug 0 -lin_size 10 -quad_size 1

Pronounced the fuck you algorithm

Update: Almost there... I realized that the way the intervals are constructed now is that they are cyclic so that can be optimized with bitpacking and bitshifting until an index lines up in all of them. There should also be a trick to get that initial modulus higher.. probably using small primes + hensel because some solution sets will be more sparse.. and then both combined will produce a very powerful algorithm. Plus we dont really need fully b-smooth.. just enough needs to factorize to get a cycle of the size we need.

Update: Started implementing it... now that I've settled on the direction I can move very fast on this... so basically psieve on steriods using singular roots. Fuck it, if they try to write me out of history, then I'm picking up the pace. I know how this relates to diophantine equations as well. You'll have to kill me, but that would also make you traitors. Youre choice morrons.

Update: Ok.... very slowly starting to work. Now that I know I don't need full b-smooths... let me optimize the initial logic... so we can do a better search for some k_test value where a bunch of these vertices line up within a bound.

Update: I'll start adding some of the bit packed sieving and stuff tomorrow. I also need to investigate what makes intervals sparses vs not.. and whether or not adding hensel there would help. Plus that initial modulus that I'm using as root is still giving me a pain, because right now it seems to work better the smaller it is so I need to see if there is ever a point in making it bigger or if we can work p-adically toward a solution because previous analysis did show some patterns there.

Update: Just been nagging myself with this stupid mod_prime**mod_exp modulus. Is there really any point in it? Maybe I should just consider a range of small coefficients and build a 2d sieve... but still focusing on finding vertices so I can use singular roots to calculate the final solution. That might actually be much stronger. AND THEN adding bit math would push it into insane territory. Just get this ready to a point where I can factor 200-bit+ easily, which would be a first for this type of algo, and then immediatly start porting to diophantine equations.. because I see what people are doing... I wont let them write me out of history this trivially. Not to speak about the danger they are putting everyone around me in. Fcking lunatics. Funny thing is that I told the FBI WAY BEFORE ANYONE ELSE KNEW. Nobody took me serious. I did the initial drop in 2024 with the hopes that someone would finally recognize that potential.. but it looks like people got spooked like deer in the headlights. And now we are here. Fck. People really think I'm just going to quit huh? Come kill me then you cowards, I'm not afraid of anyone. I'll fight this entire fucking world until the bitter end. But fuck you for endangering my family.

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
