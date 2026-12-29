::  http-url: Eyre/Zuse URL path/query parsing and percent-encoding
::
::    Subject is [std=..zuse urls=wain] loaded from /bar/src/urls/txt
::    (40 realistic API URLs with query strings and percent escapes).  Runs
::    40 rounds of apat/yque parsing plus en-urlt/de-urlt roundtripping.
::
/*  urls  %txt  /bar/src/urls/txt
=>  [std=..zuse urls=`wain`urls]
:-  .
!=
=,  std
=|  i=@ud
=|  acc=@ud
|-
?:  =(i 40)  acc
=/  res
  %+  turn  urls
  |=  u=@t
  =/  pr  (fall (rush u ;~(plug apat:de-purl:html yque:de-purl:html)) [[~ ~] ~])
  =/  rt  (en-urlt:html (trip u))
  =/  dt  (need (de-urlt:html rt))
  (add (lent dt) (lent +.pr))
=/  tot  (roll res add)
$(i +(i), acc (add acc tot))
