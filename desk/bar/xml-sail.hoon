::  xml-sail: Zuse XML/HTML parse + render roundtrip (de-xml:html / en-xml:html)
::
::    Subject is [std=..zuse raw=wain] loaded from /bar/src/telemetry-xml/txt
::    (~14 KB HTML/XML table document with attributes and entities).  Runs 25
::    decode + encode roundtrips exercising Sail/DOM tape and parser code.
::
/*  raw  %txt  /bar/src/telemetry-xml/txt
=>  [std=..zuse raw=`wain`raw]
:-  .
!=
=,  std
=/  xtxt=@t  (of-wain:format raw)
=|  i=@ud
=|  acc=@ud
|-
?:  =(i 25)  acc
=/  mx=manx  (need (de-xml:html xtxt))
=/  tx=tape  (en-xml:html mx)
$(i +(i), acc (add acc (lent tx)))
