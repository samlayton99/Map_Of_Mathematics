# Consider New Ideas — four follow-up messages from Sam

Source chat ID `01a20ba3-fbc9-7f50-abde-83b394c21b09`. The headings are turn IDs. Text below is copied from the user messages, including original spelling and HTML entities. The separate tenth note interprets these messages alongside the current project brief.

## 01a22098-7753-7422-9f2d-9ea3bbab15d6

Okay, walk me through this cross real quick. 

We have four options on one axis: fixed hypothesis, loose conclusions (FH/LC); (FH,FC); (LH,FC); (LH,LC). The last one is irrelevant. That would be all of math. 

The one with both fixed is only the three outcomes (true, false, unknown).

The other axis is add h, add C, subtract H, subtract C. 

So if we have an input H set, and an output C set, where elements of these sets are statements, then we can expand on this 3 by 4 table. 

I am wondering about what it means to add a hypothesis to something when it is loose. Does this mean that we restrict the space of answers to the sets that the hypothesis we gave has a matching element? What about when the hypothesis is fixed, well we add that then. 

Adding a hypothesis to a fixed set will only expand the number of potential conclusion set size. (More hypothesis means more things can be proven)

Okay, fill out this 3 by 4 table. Tell me if any of the answers are trivial, if any should not be allowed or don’t make sense here

## 01a22470-a7c2-7792-a3ad-64be3bc2ccf2

okay, one thing to add:

I need to figure out better the structure here of hypothesis and conclusions. rather than thinking of a list of sets, I should be thinking about a list of dags (because order matters here).&#x20;

so the idea is that if I specify a conclusion, and I have some structure, I would want to know what list of hypotheses dags would actually work. basically I need to think about this more. echo this back to me (in a slightly more elegant way) so that I know what to think about next time I come back to it.&#x20;

The old idea that i have an unordered list is premature. what really holds is that I must construct a hypothesis dag, a conlcusion dag, and a proof term dag. definitions themselves are a dag unfolding back down to the primtives. proofs can also rely on and invoke other previously proven theorems and that creates a second dag itself. definition dag can also depend on proofs (i.e. something exists).

remember the 4 primitives of a formal language. think about the space of these dags that are constructed (what building blocks are used to construct them and how). and think about how to diff these dags so that the most relevant ones come up when you fix one or don't fix another.

## 01a22478-2c75-7201-a4a7-f4468d45d0bb

also repeat this back to me:

explore hash consid storing as the data structure used for your dags

## 01a2257d-2dc0-7553-9e77-b1fa2d1f7828

repeat back to me:

express hypothesis and conclusion dags as python style blocks. very intuitive to show dependencies.
