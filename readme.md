Im broke, to support me: http://ko-fi.com/sandboxescaper
Im protected by laser shooting dinosaurs you dumbfuck cunts https://youtu.be/SqpqsJ69bIY

I'm still looking for work. Belgian citizenship but my life in this country has been a complete dead end. Will move abroad, please contact ASAP because my financial situation is quite dire: big_polar_bear1@proton.me

Note: This project is pro-lgbtq, so fck off haters.

Note2: I have been uploading my work to github publically since the 23rd of August 2024 (now in privated repos). My first iteration back then had already done most of the breakthroughs, but it took a few additional years to grow my math skills to truely connect everything. Just in case anyone tries to retroactively claim I did this with AI to downplay this, because that's the world we live in now.

#### References (re-used many of the core number theoretical functions from these PoCs to fit my own algorithm): 
https://stackoverflow.com/questions/79330304/optimizing-sieving-code-in-the-self-initializing-quadratic-sieve-for-pypy
https://github.com/basilegithub/General-number-field-sieve-Python 

#### Paper
I'll be doing a rewrite of the paper in the coming weeks as my work is nearing completion now...
All the math was researched without AI. I only used AI to optimize parts of my code (mainly things like bit packed sieving) because nobody will take my work serious unless I show them a PoC factoring large keys and Im broke and out of time.

UPDATE: I have also added a quick chapter on attacking DLP since it can also be solved using the binomial expansion framework. This also means all the algorithms below can be trivially adapted to attack DLP. Plus there may even be a shortcut since N is prime now.. I think I know how to solve this because if N is prime, calculating legendre symbols is easier and there's no hidden stuff going on. I'll try and upload a PoC shortly.

#### To run from folder "fu_algo":</br>
To build: python3 setup.py build_ext --inplace</br>
To run: python3 run_qs.py -keysize 50 -base 500 -debug 0 -lin_size 10 -quad_size 14

Pronounced the fuck you algorithm

Update: I'll finish this soon. I was also able to make a link with DLP.. but after thinking these last few days.. I just don't have the time as I'm broke and also pressured to make money somehow. I'll continue my factorization research, any break there would automatically apply to DLP anyway.. and I think I know how to finish it anyway.. so I should just bridge that gap and get it over with when I can find a couple of days of good focus again. It's hard, when you're forced to work at a complete disadvantage.. and people know this.. that's why I've been unable to find employment.. to keep me at a disadvantage to prevent a breakthrough. People know what they are doing and everyone is a fcking coward. I have however nothing left in my life, and my father has been in the ICU for 4 months, I will see this work finished, even if it is the last thing I do on this planet. And I'm not stopping until I arrive at a polytime algorithm. Whatever it takes. I will never give up. And when I do succeed, I'm going to China, because fuck this place, and fuck how I've been treated here for years (refering to my country, my family has been supportive, but even with the support of my family, I'm still fighting an uphill battle in a system that discriminates against people like me).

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

I think its very important to recognize that every group of people has bad apples but that we must never make generalizations. There is people who want to weaponize this psychological tendency to make generalizations based on fear and anger. Because we used to live in tribes and this behavior is genetically encoded. Especially in the digital age, where the weaponization of this psychological trait is easier then ever we must speak up against it. If the fabric of society falls, we all fall. I'm not perfect. When encountered with traumatic experiences in life, I've often fallen into this trap. We all build a better future together or nobody gets to have a future at all, that's the stakes we're playing at.

If for whatever reason, my life in Belgian can never be more then being broke in an attic room, then atleast arrange for a contact in Ukraine so I can run to Ukraine in one final ultra marathon adventure and then join the frontline. Because I prefer that over perishing in an attic room while I lose everything around me.

Just thinking today. Its very important to just be apolitical in this world, because everyone is just full of shit and following another person's bullshit or vision is just stupid. All humans, aside from psychopaths like violent criminals and drug dealers go through the same struggles, feel the same pain, have the same challenges.. you cant ever alienate people because of who they are, because it can cause a cascade of misery for everyone. I'm not perfect. I've lost my temper to people who didn't deserve it, I've said things in the past (and probably will in the future) that I shouldn't say. Nobody is perfect, neither am I. Just got to learn to grow as a person and try to bring more beauty into this world then ugliness. For a better future, one without needless suffering. 

I should probably also wear more bright colors. I think I started dressing a certain way in Vancouver due to all the online harassment and the occasional irl insults. When you dress scary, it keeps people away from you and offers safety, but fear also makes people irrational. Ptsd, persistent harassment, it has greatly affected me as a person, I'm a much more bitter and angry person now, especially since there never was any justice for the endless harassment by people. I'm going to finish my math somehow, I'm going to fix this world and I'm going to try to keep the people around me safe, because I'm so sick and tired of all the destruction and loss of life around me. 
