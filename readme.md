Im broke, to support me: http://ko-fi.com/sandboxescaper

Im protected by lazer shooting dinosaurs you dumbfuck cunts https://youtu.be/SqpqsJ69bIY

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

Update: Taking further work private for a while. Just tired of this humiliation here. Still looking for work, big_polar_bear1@proton.me

Update: I hate these holidays. Its good that I learned to withdraw into my own inner world from a young age when I spent sometimes weeks at a time tied to beds in isolation cells, because Belgian is a psychopatic country. I often like to think back to those years I spent living at the sea wall in Vancouver, near Stanley's park. Those were the best years of my life.

Update: Shit day. People are saying that even if my father gets better, he may never again be able to come home and needs care for the rest of his life. And if I hadn't been dirt poor I could have gotten him private care to increases his chances. There is no worse feeling then losing everyone and everything and now also lose my father like this and not be able to do anything at all about it. When you're young, life is a lot easier. Sometimes I miss the days when the world seemed a lot more innocent and everyone around me was going to live forever. 

Maybe if I can finish my math I can earn money to help my father. Ill give it my all as soon as the new year begins. One more valiant effort.

I can see why people so desperately need to believe in an afterlife. The human experience can be tremendous suffering. As grim as the world can be at times, I do think fondly of my times in the Arctic and sub-Arctic regions. Walking all day under the midnight sun in the most unbelievable landscapes. There is a paradise here on earth aswell, where we can be free of suffering and once again experience the joy and wonder we once had when we where younger.

I'm going to go run to Nordkapp come spring. If my father is fighting for his life, I'm going to do the same. I'll figure out how to fund it somehow. I'm not going to perish like this while losing everything. As long as I can find enough money to buy food, I can sleep in a bivy and manage to cross the distance somehow.

People are talking again about letting my father die because he is making very little progress. I have lost everything and now also my father. If I had all the money in the world, I could save my father, but stuck in this attic room, functionally broke, and I know everyone is just waiting for me to commit suicide. Literally everyone is waiting for it. Like I cant read between the lines of whats going on. Someone please just get me in touch with the Chinese embassy. I'll do whatever, math, 0days... I'll come run ultra marathons. I don't want to die like this here losing everything that mattered in my life.

Someone just do something. Any one of these days people can decide to just euthanize my father. Someone save him while there is still time. I'm willing to give up my laptop with years of research for it. I'm sure someone can save my father, even if its just to help with his fighting spirit. Just do something. If my father dies now, nothing is ever going to fix it. There will be grief that can never be fixed. 

I am mentally not feeling ok anymore because I cannot safe my father. He is dying in a most gruesome way for a misdiagnosed benign tumor. Im starting to think this is the one traumatic event in my life that I simply cannot overcome. Me and my father did archeological surveying with a magnetometer the day before he went into the hospital for a surgery that was unlikely to kill him, but somehow left him like this for 4 months in the ICU. If there is any greater power out there, just save my father somehow, I would do anything, I would give anything, just to go do some more archeological surveying with my father.

Update: I believe I have figured out the details on how to properly use singular roots to lift the solution to Z. So if we have some leftover a, for y^2 = ab^2 mod N ... for any prime in the factor base where a is a quadratic residue and it survives marking on the interval... then we can use that prime to find some nearby multiple of N where that prime is a divisor of the discriminant to use it as an auxiliary point to lift that solution. I don't know, I can see it in my head how it works.. let me write out a full example and change the final chapter a little in the paper and then write the code... I just got to finish this, if I finish this maybe someone will try to save my father. I don't care if he's paralyzed on one side, there's always technology to make him indepedent again, I just need to find money somehow so I can help him.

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
