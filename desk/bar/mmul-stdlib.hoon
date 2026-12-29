::  mmul-stdlib: 30x30 dense matrix multiplication using Hoon stdlib
::
::    Subject is [std=..shax].  Unlike the pure-Nock `mmul` benchmark (which
::    inlines unary decrement and is limited to 3x3), this uses stdlib +add
::    and +mul across 60 repetitions of 30x30 matrix multiplication.
::
=>  [std=..shax]
:-  .
!=
=,  std
=/  n=@ud  30
|^
=/  mat=(list (list @))  (mk-mat n)
=|  k=@ud
=|  acc=(list (list @))
|-
?:  =(k 60)  (mug acc)
$(k +(k), acc (mul-mat mat mat))
::
++  mk-mat
  |=  s=@ud  ^-  (list (list @))
  =|  r=@ud
  =|  out=(list (list @))
  |-
  ?:  =(r s)  (flop out)
  =/  row=(list @)
    =|  c=@ud
    =|  ro=(list @)
    |-
    ?:  =(c s)  (flop ro)
    $(c +(c), ro [(add (mul r s) +(c)) ro])
  $(r +(r), out [row out])
::
++  mul-mat
  |=  [a=(list (list @)) b=(list (list @))]
  ^-  (list (list @))
  =/  bt  (transpose b)
  |-  ^-  (list (list @))
  ?~  a  ~
  [(mul-row i.a bt) $(a t.a)]
::
++  mul-row
  |=  [row=(list @) cols=(list (list @))]
  ^-  (list @)
  ?~  cols  ~
  [(dot row i.cols) $(cols t.cols)]
::
++  transpose
  |=  m=(list (list @))
  ^-  (list (list @))
  ?~  m  ~
  ?~  i.m  ~
  [(heads m) $(m (tails m))]
::
++  heads
  |=  m=(list (list @))
  ^-  (list @)
  ?~  m  ~
  ?~  i.m  ~
  [i.i.m $(m t.m)]
::
++  tails
  |=  m=(list (list @))
  ^-  (list (list @))
  ?~  m  ~
  [?~(i.m ~ t.i.m) $(m t.m)]
::
++  dot
  |=  [a=(list @) b=(list @)]
  ^-  @
  =+  s=0
  |-
  ?~  a  s
  ?~  b  s
  $(a t.a, b t.b, s (add s (mul i.a i.b)))
--
