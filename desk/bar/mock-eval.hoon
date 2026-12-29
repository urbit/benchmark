::  mock-eval: virtualized Nock execution via +mink (scries + trapped exits)
::
::    Subject is [std=..mink work-fol=* crash-fol=*].  Evaluates realistic
::    stateful computations inside +mink with a live Nock 12 scry handler
::    (table lookup), plus trapped %exit crashes ([%2 trace]) and scry blocks
::    ([%1 path]), repeated 10,000 rounds.  Exercises road virtualization,
::    scry callbacks, and error-stack trapping.
::
=/  work-sub-tpl  [seed=0 core=..shax]
=/  work-fol=*
  =>  work-sub-tpl
  !=
  =,  core
  =|  i=@ud
  =|  sum=@ud
  |-
  ?:  =(i 64)  sum
  =/  key=@ud  (mod (add i seed) 256)
  =/  raw=*    .*(key [12 [1 %read] [0 1]])
  ?>  ?=(@ raw)
  $(i +(i), sum (add sum raw))
=/  crash-fol=*
  =>  work-sub-tpl
  !=
  =,  core
  =|  i=@ud
  |-
  ?:  =(i 10)  ~_(leaf+"bad-step" !!)
  $(i +(i))
=>  [std=..mink work-fol=work-fol crash-fol=crash-fol]
:-  .
!=
=,  std
=/  store=(map @ud @ud)
  =|  k=@ud
  =|  m=(map @ud @ud)
  |-
  ?:  =(k 256)  m
  $(k +(k), m (~(put by m) k (mul (add k 17) 31)))
=/  scry
  |=  [ref=* pax=*]
  ^-  (unit (unit *))
  ?.  ?=(@ pax)  [~ ~]
  =/  got  (~(get by store) pax)
  ?~  got  ~
  [~ ~ u.got]
=/  block-fol=*  [12 [1 %read] [1 999]]
=|  round=@ud
=|  acc=@ud
|-
?:  =(round 10.000)  acc
=/  r1  (mink [[[round ..shax:std] work-fol] scry])
?>  ?=([%0 @] r1)
=/  r2  (mink [[[round ..shax:std] crash-fol] scry])
?>  ?=([%2 *] r2)
=/  r3  (mink [[0 block-fol] scry])
?>  ?=([%1 *] r3)
$(round +(round), acc (add acc +.r1))
