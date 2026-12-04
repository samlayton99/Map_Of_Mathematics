# Sam’s August map discussions in Claude Code

These are verbatim excerpts of user prompts from the local project history for Map_Of_Mathematics. Entries are identified by their original timestamp in Pacific time. The first paragraph of a two-paragraph prompt and selected paragraphs of longer prompts appear below. The local history contains user input only.

## Readable theorems and optional proof detail

2026-08-19 18:24:30 PDT

> okay, create a little browser based interface for the stuff you want me to review. You should give the full theorem statements in english (not leanglish), and also give the moves in english too. then have the actual proof written down (hidden, that I can unhide) so that I can see how helpful the score gave me.

## Definitions in the same map

2026-08-19 18:43:03 PDT

> /btw definitions are included in this dag right? not just theorems right? like the dag is representative of all theorems and definitions right?

## Stable foundations as the library grows

2026-08-21 00:00:42 PDT

> okay, a few constraints. This map will be added iteratively. anything that is globablly added to, cannot change the foundation it is built upon. (I fear that knocks some things down. I would be fine choosing like anything below depth x we do a global calculuation, that way as it grows, thoerems automatically will sit at a higher depth, so it doesn't change the underlying structure really, or something else creative like that. but the point is it can't be global, the ground can't shift once we add new things on the edge)

## Local inclusion and ranking

2026-08-21 13:58:04 PDT

> okay, remember the inclusion policy vs the ranking policy? those are two different axes. it seems like we have a good ranking, but like how does this change things? like top-4 is pretty crude. is there not a better inclusion policy that is also local (new harmonic anlaysis proof doesn't change probability proof) that obviously separates the actual mathematics from the relative plumbing? see what I mean? this is the next push

## Which paths help a mathematician

2026-08-21 14:26:31 PDT

> Okay, lets think about how I do math... I basially unfold the definitions, look at my goal, and ask myself, what do I know about these statements unfolded in the definition. I recall other proofs, thoerems, or ways I have solved something before. How do I proove compactness, convexity, continuity, etc. I think of other proofs that I have done. I say, what else is known to be done to manipulate this statement or object? what other constructions work well in an analaysis proof (adding 0, multiplying by 1, etc.). so mentally I am basically following this graph that I have built in my mind. I don't think: oh I do addition in linear algebra, lets think about addition, oh I also do addition in number theory, lets look at number theory proofs now. That's not great nor very helpful. I want to build this graph of what is connected by what strength.

> so like there should be this local property that moving to foundational things that are shared is a notion of expensive. going from linear algebra, down to addition, and back up to number theory, is not super useful. but going from linear algebra, and the fact that matrix multiplication is associative but not commutative, that is useful to lead me to other fields in abstract algebra. Maybe that wasn't the perfect analogy, but what I am thinking is this. if we start up in the branhes of some part of the map at the edge, then have to go all the way to the foundations of addition, to go back up to another part, that is super not useful (thats why I think depth is maybe a good proxy? down and up. just a hypothesis tho). so in summary, there is a penalty for going down and up, but not moving laterally. and so we would want some sort of signal that would reflect this in the graph, so that it is even easier for any traversal algorithm or agent to take this in as an input. genius math moves are in finding these lateral connections. I think a lot of the machinery does serve as an unhelpful connection.
