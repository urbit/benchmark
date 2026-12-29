::  treap-ho: map/set treap CRUD + higher-order callbacks (run/skim/sort/roll)
::
::    Subject is [std=..mink].  Builds a 1,000-entry (map @ud [@ud @t]) and a
::    500-entry secondary map, then executes 600 rounds of ~(run by ...),
::    ~(uni by ...), ~(dif by ...), ~(tap by ...), +skim, +sort, and +roll
::    with Hoon callback gates.  Exercises higher-order jet/Nock trampolines.
::
=>  [std=..mink]
:-  .
!=
=,  std
=/  bigmap=(map @ud [@ud @t])
  =|  k=@ud
  =|  m=(map @ud [@ud @t])
  |-
  ?:  =(k 1.000)  m
  $(k +(k), m (~(put by m) (mod (mul k 7.919) 10.000) [k (scot %ud k)]))
=/  patch=(map @ud [@ud @t])
  =|  k=@ud
  =|  m=(map @ud [@ud @t])
  |-
  ?:  =(k 500)  m
  $(k +(k), m (~(put by m) (mod (mul k 3.571) 10.000) [(add k 10.000) (scot %ud k)]))
=|  i=@ud
=|  acc=@ud
|-
?:  =(i 600)  acc
=/  m1  (~(uni by bigmap) patch)
=/  m2  (~(run by m1) |=([v=@ud s=@t] [(add (mul v 3) 1) s]))
=/  m3  (~(dif by m2) patch)
=/  lst  ~(tap by m3)
=/  flt  (skim lst |=([k=@ud v=@ud s=@t] =(0 (mod v 2))))
=/  srt  (sort flt |=([a=[@ud @ud @t] b=[@ud @ud @t]] (lth -.a -.b)))
=/  tot  (roll srt |=([[k=@ud v=@ud s=@t] sum=@ud] (add sum v)))
$(i +(i), acc (add acc tot))
