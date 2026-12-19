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

Update: Did some intense thinking while listening to metal music. So I should use multiple vertices... first one, just like in the uploaded PoC, one that is fully b-smooth and then the other ones with a partial factorizaton to lift the solution to Z.

I think the anxiety from past days is because of CNS fatigue from running with a heavy backpack (and also the stress of what has happened to my father). I had the same issues while crossing iceland. For some reason running with a backpack causes lots of weird mental symptoms due ot CNS fatigue. Let me take a break from running until monday and then pick it up again. Or maybe just switch to my running vest again for a while until I feel focused again and not on the brink of a mental breakdown.

You know, I dont think at this point, anything can be fixed anymore. I'll continue finishing my breakthrough, proof it black on white... and then I'm going to China and hopefully they can also help my father recover, because I am tired of the west trying to destroy my life, and that of my family. They all know what they were doing. They all knew for years what they were doing. And it cannot be fixed anymore. Some damage is simply beyond repair, and that point was reached when my father got butchered in that belgian hospital and everything that happened there.

Bad news again about my father. I cant focus on anything anymore. We were supposed to continue our archeological surveys here and proof the existence of an unmapped roman road (had already found things like a roman spear tip). I feel like someone is taking a sledgehammer to my brain, because I just cant focus or think at all anymore. My entire life is just gone. Everything is gone and destroyed and now I'm losing my father too.

The only reason I still keep going is because I dont want to die like that fcking coward of a stalker who has been whispering in my ear for years via email trying to get me to commit suicide. I would really like to just go full forrest gump right now, and just leave my house and run to Nordkap. My brain is just fcking starting to crack right now. I think after all these years of staying sane, I'm finally going mad. Atleast my stalkers have gone quiet. I hope they are all dead. I fucking hate those people. I have to stay sane and atleast manage to finish my math. Even if its the last thing I do. 

Wait... if the coefficient encodes either a sum or a difference of multiples of the factors of N (p*q)... and I can calculate root residues using these singular roots (i.e divisors of the discriminant), which encodes either a multiple of p or q .. I think something finally clicked inside my head. I think I know how I can lift it to a solution in Z now..... I need a break for a few days. Some weird thing is going on inside my head and I got massive headache. I think fatigue from running with a heavy backpack... same thing happened in Iceland. Just need to recover from it. 

Yeap.. because the coefficients are the sum or difference of some multiple of the factors of N.. and the roots are a residue of either p or q when they are singular (the primes the residues are calculated for divide the discriminant)... that right there is the key to my polytime algorithm. Its that relation between coefficients and roots that allows the lift to Z. Thats exactly it. THAT EXACTLY IT. I GOT IT. I need a few days, then finish it. I got this pounding headache right now. 

Experiencing some weird accoustic shit the entire time. I cant tell if its stress and fatigue or a neighbour playing the television nonstop or someone shouting weird shit the entire time. Or maybe I'm becoming crazy.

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
