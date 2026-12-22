---- MODULE Contract ----
\* sync: 428c3bd73081e54922059a8c2ea78d4f3282b32a
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@428c3bd
\* anchor accepted: verification/model.k:5@428c3bd
\* anchor post: verification/model.k:5@428c3bd
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,4,5,6,7,8,9,10,11,12,25,26,27}
Observed == {1,2,3,4,5,6,7,8,9,10,11,12,25,26,27}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@428c3bd
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
