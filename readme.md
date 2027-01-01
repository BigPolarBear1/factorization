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

Update: I'll add a full example using a larger example semiprime in the final chapter of the paper accomplishing a lift to Z and then fix the code... all the math is here... just assembling the pieces now. 

As long as my father doesn't die and I can finish my math in time, then I can save my father somehow. I know if I can pull this off, the world will be a better place. So incredibly hard to focus with everything going on.

Bit slow going on the math. Been running a lot, because it feels dumb to sit behind my computer while my father is fighting for his life. I'll finish it eventually... it's a matter of time. I know what I got. And all the people who mock me, or don't believe I can pull it off, are just stupid people. Even if it happens 20 years from now, it is still going to happen. The day I succeed will happen. I don't really care much about 0days anymore, just too much trauma surrounding that.. math is the next level anyway, and AI won't ever beat true creativity, because AI doesn't suffer the way humans do, AI doesn't have an artist's soul. And besides, atleast I have lived my life with passion, given it my everything. That's more then those whiny cunt stalkers can say who keep sending me harassment emails. I don't regret anything when it comes to my work. Eventually people will see it too, I have a feeling people are already starting to see it. 

Update: Did some more thinking about my math. If I try to keep it as simple as possible, I can absolutely just use the two sided setup, and the residue maps (resmaps and resmaps2 in the code) to simply figure out where all our vertices line up. It really should be as simple as that.. I'll give the code a shot in the new year.

Update: Atleast the new cryptanalysis breakthroughs those AI labs announced don't see to be remotely related to semiprime factorization... so that's a good thing, means I still got time to finish my own work. That was giving me a lot of sudden anxiety. 

Update: Worked out the full details now, so the "psieve" algorithm below can be perfectly adapted to solve DLP. Let me start by adapting psieve_old for it... then I believe since N will be prime for DLP I can use some shortcuts since there's no hidden legendre symbols obscured by unknown factors of N.. I'll do that first... because if I can make it work better against DLP, then I can carry those insights over to improve the semiprime approach. I'll try and upload it in the coming weeks. Its a stressful time with my father clinging to life and I feel like I should be there for my father as often as I can because any day can be the last day. 

Update: Actually digging even deeper, using this approach to solve DLP is much easier then semiprime factorization, because we are given one of the binomial terms and the base for the other binomial term... and the same thing with vertexes holds true like in the last chapter of the paper.. so we can find that correct multiple of N really quickly... using a toy example, every angle I look at it.. I don't see why it wouldn't work. I had a similar PoC in this repo a few weeks ago, where we used multiple vertexes and  p^e as a starting discriminant root.. it didn't work great for semiprime factorization.. but I can repurpose a lot of that to solve DLP. Easy. 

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
