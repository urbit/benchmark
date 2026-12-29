::  clay-diff: Zuse Hunt-McIlroy diff + patch roundtrip (loss/lusk/lurk)
::
::    Subject is [std=..zuse old=wain new=wain] loaded from /bar/src/diff-old
::    and /bar/src/diff-new (~400-line Hoon source slices with insertions,
::    deletions, and modifications).  Runs 1,800 rounds of the Clay %txt diff
::    and pact pipeline (loss -> lusk -> lurk), verifying exact reconstruction.
::
/*  old  %txt  /bar/src/diff-old/txt
/*  new  %txt  /bar/src/diff-new/txt
=>  [std=..zuse old=`wain`old new=`wain`new]
:-  .
!=
=,  std
=|  i=@ud
=|  acc=@ud
|-
?:  =(i 1.800)  acc
=/  lcs  (loss:differ old new)
=/  dif  (lusk:differ old new lcs)
=/  pat  (lurk:differ old dif)
?>  =(pat new)
$(i +(i), acc (add acc (lent dif)))
