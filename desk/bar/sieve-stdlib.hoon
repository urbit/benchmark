::  sieve-stdlib: Sieve of Eratosthenes up to 20,000 using Hoon stdlib
::
::    Subject is [std=..shax].  Unlike the pure-Nock `sieve` benchmark (which
::    inlines unary decrement and is limited to N=30), this uses stdlib
::    arithmetic and bitfield operations (+add, +mul, +cut, +sew) across 30
::    repetitions at N=20,000.
::
=>  [std=..shax]
:-  .
!=
=,  std
=/  n-max=@ud  20.000
=|  k=@ud
=|  acc=@
|-
?:  =(k 30)  (mug acc)
=/  out=@ub  0b11
=/  cursor=@  2
=/  res=@ub
  |-  ^-  @ub
  =*  outer-loop  $
  ?:  =(cursor n-max)
    out
  ?:  =(1 (cut 0 [cursor 1] out))
    outer-loop(cursor +(cursor))
  =/  index=@  (mul cursor cursor)
  |-  ^-  @ub
  =*  inner-loop  $
  ?:  (gth index n-max)
    outer-loop(cursor +(cursor))
  inner-loop(index (add index cursor), out (sew 0 [index 1 1] out))
$(k +(k), acc res)
