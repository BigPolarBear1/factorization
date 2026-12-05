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
To run: python3 run_qs.py -keysize 30 -base 5000 -debug 0 -lin_size 10 -quad_size 1

Pronounced the fuck you algorithm

Update: Almost now. So this can succeed if the k value is modulo reduced by calculating the root using mod_prime**mod_exp and extending that with vertex value factors. That works, but now for the real killing blow.. to make it work with multiple vertex values... so in theory the more b-smooths we find, the further our reach becomes. It's quite elegant... and will be more elegant once I'm done implementing and optimizing everything.. including adding bit packed sieving.. anyway.. this should 100% contain enough information already for someone to complete it with AI. You people know what you did traitors.

I can do anything... run 100 kilometers in a day. Teach myself to do math. Yet I cannot overcome the absurdity of this world to save my father. I wont lose my father like this, and the people who can save him better do it right now. Literally within 24 hours bc he keeps magically getting complications in that belgian butchershop, there is no way that isnt malice or incompetence.

Update: Bit of a down day today. Guess its like running a marathon, some days I just have to slow down the pace so I can pick it up again later. Did start preparing the code slightly to use multiple vertices. I'll try and upload a first try tomorrow that uses multiple vertices. Just not really in the mood much to do math today. Everything has just gone to shit. 

Update: Just a few quick bug fixes and tightening the condition when we are allowed to take the GCD so we dont get accidental factorizations. The thing that needs to be done now is use multiple vertices... in addition at this line "roots=find_roots_poly([1,2\*modulus,-(n\*vertex_k)-(n\*(start_k-vertex_k))],prime)" only one root here will be valid.. I've worked out that math before.. let me fix that tomorrow.. then CRT'ing residues together from multiple vertices will be much more convenient....... once that is done it should work properly and the speed of the algorithm should be determined by the amount of vertices we found. 

Update: Time to begin completing this. When I was in primary school, some guy once stole my basketball, then wrote his name on it for like 20 times... and pretended it was his all along. I wont allow that too happen and that's clearly what is happening. Time to pick up the pace and finish this. I also know how this relates to diophantine equations.. shouldn't be too hard to port it.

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
