::  json-codec: Zuse JSON decode + encode roundtrip (de:json:html / en:json:html)
::
::    Subject is [std=..zuse raw=wain] loaded from /bar/src/events-json/txt
::    (~25 KB nested API payload of 80 event objects).  Runs 3,500 decode +
::    encode roundtrips exercising pdjson / u3we_json_en and noun allocation.
::
/*  raw  %txt  /bar/src/events-json/txt
=>  [std=..zuse raw=`wain`raw]
:-  .
!=
=,  std
=/  jtxt=@t  (of-wain:format raw)
=|  i=@ud
=|  acc=@ud
|-
?:  =(i 3.500)  acc
=/  jon=json  (need (de:json:html jtxt))
=/  enc=@t    (en:json:html jon)
$(i +(i), acc (add acc (met 3 enc)))
