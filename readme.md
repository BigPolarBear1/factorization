Im broke, to support me: http://ko-fi.com/sandboxescaper

I'm still looking for work. Belgian citizenship but my life in this country has been a complete dead end. Will move abroad, please contact ASAP because my financial situation is quite dire: big_polar_bear1@proton.me
I am even willing to travel to Kyiv and help out with my work. I need to get out of this belgian attic room, because Belgium and the US are trying to destroy me. They know what they are doing. Just help me get out of here and you get my loyalty. I am also willing to go to China if the Embassy reaches out. Because it seems like the entire west has lost its mind and I do not want to waste my life like this here. I'll go to China, I'm ready to go right now.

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

Update: I'll continue in the new year. This needs multiple vertex points to perform a lift to Z. But having some mental distress because of whats going on with my father and just weird shit thats triggering mental alarms , but I'm probably just overreading stuff. Also sleep deprivation and caffein is probably not helping. 

Just pre-emptively writing this here because I'm nervous about some sudden changes in my environment and its hard to distinguish if its due to prolonged mental stress bc of my father being in the ICU for months, but if nobody threatens me with robbing me of my freedom (or tries to lure me into an environment where I cannot flee) or tries to humiliate me then nothing will happen, and at worst I'll try to make it across the border to head to a Chinese embassy and flee Europe.

It would be funny if all the weird shit is just a bunch of stupid drug dealers getting spooked bc I was shouting in the woods bc my father is dying. Fck them. Fck drug dealers. 

I think thats what I'm going to do if my father dies, just start scaring fcking drug dealers and pick fights with them. Seems as good of way to die as any.

Anyway, ready to flee belgium incase anyone is planning some humiliation again like last time. There is no higher level of treason then a country conspiring with another country against its own citizens. And im eager to visit the Chinese embassy incase they ever want me there bc im sick and tired of the treatment here.

Definitely just acute hypervigilance due to prolonged stress of whats happening to my father. Ill go full recovery mode amd try to manage it with nicotine gum.

I need some money soon, feeling nostalgic for my travels in the arctic region. As crazy as it sounds, being alone in the outdoors, especially when its cold and miserable and I know Im truely alone, thats my comfort zone. Ill probably just try running to Nordkap soon and raise money while running and keep going until I run out. 

You know, I have this nagging feeling that my main running route is completely compromised, because lately just too weird shit has been happening. But there also seems to be a bunch of people out there who arn't trying to provoke me with fcking fireworks and whatnot... also pretty sure I heard gunshots but didn't hear that secondary sound indicating it was aimed in my direction. Not sure what to do, I could change my route completely but that could also leave me exposed. Either way, I'm not surrendering to fear. Im still alive, and I will never be afraid of anyone. Thats how my father also lived and thats how I'm also going to live.

Anyway, if anyone has some issues to settle with me, come duel me with real life sharp epees if you have the balls for it. God damn cowards. I am tired of this world full of slimy cowardly men and women (not going to discriminate). The gay future will happen, come try to stop me you fucking cunts.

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

I'm not perfect. I can say crude and offensive shit at times, especially when I'm having difficulties with traumatic experiences. But we're all humans, regardless of religion, race or gender, and the vast majority is out there just trying to survive, barely clinging on. Social dynamics is a lot like math. Everything we do has the potential to cause a cascade of consequences for other people. Death and destruction only causes more death and destruction. It never ends. There is people who try to weaponize chaos like that. There's few things more dangerous then willfully spreading chaos. Unless its dropping 0days and trolling big tech.. thats just funny because fuck big tech, they deserve the chaos.
