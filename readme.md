Im broke, to support me: http://ko-fi.com/sandboxescaper

I'm still looking for work. Belgian citizenship but my life in this country has been a complete dead end. Will move abroad, please contact ASAP because my financial situation is quite dire: big_polar_bear1@proton.me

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
To run: python3 run_qs.py -keysize 30 -base 100 -debug 0 -lin_size 10 -quad_size 1

Pronounced the fuck you algorithm

Update:  Going to do a full rewrite. My findings is that this way of setting it up isn't getting that boost that psieve did. Even psieve_old was much faster and barely optimized. But I do think the multiple vertice/left-over approach combined with latttice sieving is correct. I just need to merge both ideas the proper way. Give me a few days... getting very close now...

Also it doesn't matter if they restrict AI. I'll just write the skeleton myself because I fucking invented all this math.. and add things like bit sieving and lattice sieving using weaker models. It literally doesn't change a thing for me. Assholes. Cope harder losers. Few days, watch what will happen with my next upload now that I've zeroed in on what to do.. and after that hard pivot into DLP and diophantine equations...

Update: Going for a run.. will upload something either later tonight or tomorrow. Just merging both ideas from psieve and this one.... some weird shit though, 2 days ago some car was acting weird again stopping in the middle of the road while I was running only continueing when more cars showed up.. might have been that same fcker who did that same shit some weeks back. Might be someone looking for trouble. Might be hypervigilance on my part as well. Just stressful man. Almost holidays... bunch of family members who will come over too.. if people are willfully putting my family in danger.. I swear.. I will be on the first plane to China and ask them to do what my own country obviously is failing to do.

Update: Shit day. I cannot break mentally. Because I know that is what people want. Its like ultra marathon running. Ignoring the pain is easy. But eventually your legs grow heavy and slow and no amount of willpower can compensate for it. Its the same with my mental health. Especially because of what happened to my father. When you're young, you often wonder why older people are the way they are... and its just because many of them have been battered by grief and loss. There's a lot of people who really want me to have a full blown mental break down right now, I'm sure that would be very convenient to a lot of people. Wont let them win. Tomorrow let me do psieve.... generate real leftovers in Z and calculate the residues for every prime factor and sieve the leftover as modulus (I guess thats a lattice sieve aswell.. although along a single line).. and then try and compute a modular root using the quadratic with the discriminant root as linear coefficient... and then leverage that leading coefficient. I should be able to sieve that.. let me try that first.. otherwise I'll try to sieve multiple leftovers at the same time.. create like a proper lattice, not just a single line. 

Update: Didn't get anything done today. Another shit day. Also rip nightmare eclipse... still confused what really transpired.. but seeing talent wasted is just tragic. Especially in times of war... imagine being at one of the most pivotal times in the history of mankind, and just fucking wasting talent. Starting to wonder if half the decision makers in the west arnt spineless cunts taking russian money. Fck russia... all those lunatics who were spewing anti-lgbtq propaganda were taking russian money and getting invited to moscow.. fuck russia. Russia ruined my life together with their american puppets. And now I'm stuck in this fucking belgian shithole where I'm wasting my life being useless and probably burning western cryptanalytic secrets. Idiocracy. Meanwhile when I was telling everyone about my work for years, nobody listened and everyone acted like I was insane. YOU PEOPLE ARE FUCKING INSANE. FUCKING TRAITORS.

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
