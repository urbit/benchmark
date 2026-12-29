::  json-marshal: Zuse dejs/enjs typed struct marshaling on nested JSON
::
::    Subject is [std=..zuse raw=wain] loaded from /bar/src/events-json/txt
::    (~25 KB nested API payload of 80 event objects).  Parses JSON once, then
::    runs 200 rounds of typed dejs decoding (ar/ot/ni/so/bo) and enjs encoding
::    (pairs/numb) matching real Gall/Eyre agent marshaling.
::
/*  raw  %txt  /bar/src/events-json/txt
=>  [std=..zuse raw=`wain`raw]
:-  .
!=
=,  std
=/  jtxt=@t     (of-wain:format raw)
=/  jparsed=json  (need (de:json:html jtxt))
=/  item-dejs
  =,  dejs:format
  %-  ar
  %-  ot
  :~  [%id ni]
      [%ship so]
      [%active bo]
      [%score ni]
      [%title so]
      [%tags (ar so)]
      [%meta (ot ~[[%seq ni] [%retries ni] [%region so] [%note so]])]
  ==
=/  item-enjs
  |=  it=[id=@ud ship=@t active=? score=@ud title=@t tags=(list @t) meta=[seq=@ud retries=@ud region=@t note=@t]]
  =,  enjs:format
  %-  pairs
  :~  [%id (numb id.it)]
      [%ship s+ship.it]
      [%active b+active.it]
      [%score (numb score.it)]
      [%title s+title.it]
      [%tags a+(turn tags.it |=(t=@t s+t))]
      [%meta (pairs ~[[%seq (numb seq.meta.it)] [%retries (numb retries.meta.it)] [%region s+region.meta.it] [%note s+note.meta.it]])]
  ==
=|  i=@ud
=|  acc=@ud
|-
?:  =(i 200)  acc
=/  dc        (item-dejs jparsed)
=/  enc=json  a+(turn dc item-enjs)
$(i +(i), acc (add acc (lent dc)))
