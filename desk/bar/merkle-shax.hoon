::  merkle-shax: 1,024-leaf SHA-256 Merkle tree build and proof verification
::
::    Subject is [std=..shax].  Hashes 1,024 leaf preimages into a binary
::    SHA-256 Merkle tree, extracts inclusion proofs for 64 leaves, and
::    verifies every proof against the root, repeated 400 rounds.
::
=>  [std=..shax]
:-  .
!=
=,  std
=/  hash-pair
  |=  [a=@ b=@]  ^-  @
  (shax (cat 8 a b))
=/  leaves=(list @)
  =|  k=@ud
  =|  out=(list @)
  |-
  ?:  =(k 1.024)  (flop out)
  $(k +(k), out [(shax (add 1.000.000 k)) out])
=/  build-levels
  |=  cur=(list @)
  ^-  (list (list @))
  =|  lvls=(list (list @))
  |-
  ?~  cur  (flop lvls)
  ?~  t.cur  (flop [cur lvls])
  =/  nxt=(list @)
    =/  rem=(list @)  cur
    =|  acc=(list @)
    |-
    ?~  rem  (flop acc)
    ?~  t.rem  (flop [(hash-pair i.rem i.rem) acc])
    $(rem t.t.rem, acc [(hash-pair i.rem i.t.rem) acc])
  $(cur nxt, lvls [cur lvls])
=/  verify
  |=  [leaf=@ idx=@ud root=@ proof=(list @)]
  ^-  ?
  =/  h=@  leaf
  |-
  ?~  proof  =(h root)
  =/  sib=@  i.proof
  =/  nh=@   ?:(=(0 (mod idx 2)) (hash-pair h sib) (hash-pair sib h))
  $(proof t.proof, idx (div idx 2), h nh)
=/  extract-proof
  |=  [lvls=(list (list @)) idx=@ud]
  ^-  (list @)
  =|  out=(list @)
  |-
  ?~  lvls  (flop out)
  ?~  t.lvls  (flop out)
  =/  sib-idx=@ud  ?:(=(0 (mod idx 2)) +(idx) (dec idx))
  =/  sib=@  (snag sib-idx i.lvls)
  $(lvls t.lvls, idx (div idx 2), out [sib out])
=|  round=@ud
=|  acc=@ud
|-
?:  =(round 400)  acc
=/  lvls  (build-levels leaves)
=/  top   (snag (dec (lent lvls)) lvls)
=/  root=@  ?~(top !! i.top)
=/  ok=@ud
  =|  j=@ud
  =|  cnt=@ud
  |-
  ?:  =(j 64)  cnt
  =/  idx=@ud  (mul j 16)
  =/  lf=@     (snag idx leaves)
  =/  prf      (extract-proof lvls idx)
  ?>  (verify lf idx root prf)
  $(j +(j), cnt +(cnt))
$(round +(round), acc (add acc (add ok (end [3 4] root))))
