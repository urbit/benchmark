::  jam-cue-dag: jam and cue over wide maps and heavily shared DAGs
::
::    Subject is [std=..shax].  Constructs (1) a wide 1,000-entry map with
::    SHA-256 values and (2) a 24-level structurally shared DAG whose naive
::    tree expansion has 2^24 leaves, exercising jam/cue backreference tables.
::    Runs 250 roundtrips of each and verifies structural equality.
::
=>  [std=..shax]
:-  .
!=
=,  std
=/  wide=(map @ud [@ud @ux])
  =|  k=@ud
  =|  m=(map @ud [@ud @ux])
  |-
  ?:  =(k 1.000)  m
  $(k +(k), m (~(put by m) (mod (mul k 7.919) 10.000) [k (shax k)]))
=/  dag=*
  =/  node=*  [%leaf 0xdead.beef 'shared-payload-block']
  =|  d=@ud
  |-
  ?:  =(d 24)  node
  $(d +(d), node [d node node])
=/  std-dag=*  [dag wide dag]
=|  i=@ud
=|  acc=@ud
|-
?:  =(i 250)  acc
=/  jw=@  (jam wide)
=/  cw=*  (cue jw)
?>  =(cw wide)
=/  jd=@  (jam std-dag)
=/  cd=*  (cue jd)
?>  =(cd std-dag)
$(i +(i), acc (add acc (add (met 3 jw) (met 3 jd))))
