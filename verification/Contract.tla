---- MODULE Contract ----
\* sync: 31ceb506a0ed22ff9193a674505f0bd9b9c45474
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@31ceb50
\* anchor accepted: verification/model.k:5@31ceb50
\* anchor post: verification/model.k:5@31ceb50
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39,41,43,45,47}
Observed == {9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39,41,43,45,47}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@31ceb50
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
