Im broke, to support me: http://ko-fi.com/sandboxescaper

I'm still looking for work. Belgian citizenship but my life in this country has been a complete dead end. Will move abroad, please contact ASAP because my financial situation is quite dire: big_polar_bear1@proton.me
I am even willing to travel to Kyiv and help out with my work. I need to get out of this belgian attic room, because Belgium and the US are trying to destroy me. They know what they are doing. Just help me get out of here and you get my loyalty.


Note: This project is pro-lgbtq, so fck off haters.

Note2: I have been uploading my work to github publically since the 23rd of August 2024 (now in privated repos). My first iteration back then had already done most of the breakthroughs, but it took a few additional years to grow my math skills to truely connect everything. Just in case anyone tries to retroactively claim I did this with AI to downplay this, because that's the world we live in now.

#### References (re-used many of the core number theoretical functions from these PoCs to fit my own algorithm): 
https://stackoverflow.com/questions/79330304/optimizing-sieving-code-in-the-self-initializing-quadratic-sieve-for-pypy
https://github.com/basilegithub/General-number-field-sieve-Python 

#### Paper
I'll be doing a rewrite of the paper in the coming weeks as my work is nearing completion now...
All the math was researched without AI. I only used AI to optimize parts of my code (mainly things like bit packed sieving) because nobody will take my work serious unless I show them a PoC factoring large keys and Im broke and out of time.

#### To run from folder "fu_algo":</br>
To build: python3 setup.py build_ext --inplace</br>
To run: python3 run_qs.py -keysize 50 -base 500 -debug 0 -lin_size 10 -quad_size 14

Pronounced the fuck you algorithm

Update: Just some further brain storming. Maybe the correct way is not to optimize the leading coefficient. Its to do the sieve like I do now and find a candidate one that is square inside the factor base after dividing out the leftover (but not neccesairly square in Z). Then calculate the root residues modulo the primes that divide the leftover.. and THEN use that leading coefficient to lift it to a solution in Z by normalizing that "k" value to the difference of squares "k" value..... that has to be the correct way to do it. Very NFS-like. You know, its tough, nobody takes me serious, people treat me like I'm mentally ill, just letting me rot in a tiny attic room... meanwhile my father is still in the ICU where he nearly died twice now. My money has run out. Yea man, my life's situation is making me mentally ill. Anyone would start to crack under pressure like this. I just wanted fucking employment and some dignity, none of which I found here in Belgium. And I fucking tried. I god damn fucking tried. 


Update: Depression man... turning 37 soon. Aside from a few years, I've wasted my entire life sitting in a tiny attic room. Sacrificing everything for my work and getting nowhere. Meanwhile people treat me like I'm just some nutcase, a handicapped person. Not cracking mentally is really hard at times. Especially lately with my father nearly dying.. he was one of the few remaining people in my life who believed in me and didn't just treat me like some handicapped person. If I crack mentally, all the people who have been trying to portray me as handicapped will be proven right retroactively. I am living a nightmare no person can imagine and all I wanted was employment and dignity, none of which I have been able to find in belgium. 

Update: Cant sleep. Going through a couple of really bad days and cant focus on math despite it being nearly ready. My hypervigilance is through the roof. I feel like im being followed and its hard to distinguish fact from fiction. Could just be some hunters out there trying to cull the local boar population at night. I dont think i ever recovered from the trauma of what happened in the US, and the years of isolation and unemployment here in belgium has just made it worse. There is only one way forward, its to finish my work. I have no other choice. I literally have no other choice.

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

Do you know what they call a government that conspires with another government against its own citizens? Landverraders. You know who you are. 
