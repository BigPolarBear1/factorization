I'm broke, to support me: http://ko-fi.com/sandboxescaper

Note: This project is pro-lgbtq, so fck off haters.

You have betrayed me. First while I was in the US and all of your politicians began portraying transgender people as predators and groomers. Which directly let to me becoming so agitated after moving to the US that I lost my job and was literally chased by some gangbangers with a gun outside my Redmond apartment. After all that, I told the FBI everything and I told them I was working on factorization. Was left with no other choice then to return to Belgium. Where I couldn't find work. Then that cunt pete hegseth started mocking people like me, like the spineless fucking coward he is (STAY OUT OF EUROPE YOU FUCKING COWARD). You people all know what you did. And to the random passerby, this may look like gibberish, but I know enough people know what has happened, that no matter what happens to me, I've already won and it's too late. And all you hope for now is that I die, so you can twist the truth and not make this look as bad as it actually is. Remember that I was betrayed, by all of the west. Every fucking LGBTQ person was betrayed btw. The west is supposed to be the bastion of freedom, you fucking lunatics.

Update: My father got a complication again last night. AGAIN. SOMEONE IS DOING THIS ON PURPOSE IN THIS SHIT BELGIAN HOSPITAL. If I hadnt been denied employment like this I could have paid for proper care myself. Gotten him into private care. If my father dies, see what happens. I'm going to get revenge when that happens. I'm going to die with a roar. I'll make sure that roar will be heard. I'll fucking assault a NATO base if I have to. FUCK YOU.

#### References (re-used many of the core number theoretical functions from these PoCs to fit my own algorithm): 
https://stackoverflow.com/questions/79330304/optimizing-sieving-code-in-the-self-initializing-quadratic-sieve-for-pypy
https://github.com/basilegithub/General-number-field-sieve-Python 

#### Paper
I'll be doing a rewrite of the paper in the coming weeks as my work is nearing completion now...

#### To run from folder "fu_algo":</br>
To build: python3 setup.py build_ext --inplace</br>
To run: python3 run_qs.py -keysize 20 -base 5000 -debug 0 -lin_size 10 -quad_size 1

Pronounced the fuck you algorithm

Update: Pushed an update which merges the psieve approach with this one... its very slow because its basically doing a brute-force search for a very specific point.. this search shouldn't be done brute force.. and we should have the tools to atleast narrow it down.. so let me focus on that next.. code is also still a mess... not using AI and the way I do research is a bit chaotic.. will push updates in the coming days..

First I'll add support for square multiples:

I.e if the difference of squares is:

189^2-4387\*8 = 25^2

and vertex value = 25^2-4387 = -3762
Then 189^2-4387\*(8+1) = -3762
But we also see the following pattern:
(25\*2)^2-4387 = -3762/2
(189\*2)^2-4387\*(8\*4+1) = -3762/2

This is kind of the geometry the original psieve tried to abuse. So let me generalize what I got right now to catch all these cases as well... that way we're not doing a brute force search for a single point.

Uodate: I may actually be able to just calculate the solution with hensel over mod_prime**mod_exp in psieve().. just figuring out a solution where the we have a knowm distancw betweem the k value of the difference of squares ans vertex point. I have to finish this tomorrow. Its the only way I can get my father out of that belgian butcher shop. Someome there is trying to murder my father, there is no way he is this unlucky. Its statistically impossible. This is malice at work.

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

