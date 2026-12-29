::  base64-codec: Zuse base64 encode + decode roundtrip on 4 KB binary blob
::
::    Subject is [std=..zuse].  Builds a deterministic 4,096-byte octs blob
::    and runs 120 encode + decode roundtrips via en:base64:mimes:html and
::    de:base64:mimes:html, verifying exact roundtrip equality.
::
=>  [std=..zuse]
:-  .
!=
=,  std
=/  blob=octs
  :-  4.096
  =|  k=@ud
  =|  acc=@
  |-
  ?:  =(k 4.096)  acc
  =/  byt=@  (mod (add (mul k 73) 19) 256)
  $(k +(k), acc (add acc (lsh [3 k] byt)))
=|  i=@ud
=|  acc=@ud
|-
?:  =(i 120)  acc
=/  e=@t     (en:base64:mimes:html blob)
=/  d=octs   (need (de:base64:mimes:html e))
?>  =(d blob)
$(i +(i), acc (add acc (add p.d (met 3 e))))
