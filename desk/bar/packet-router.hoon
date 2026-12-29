::  packet-router: Ames-style binary packet framing, shax checksum, map state, jam/cue
::
::    Subject is [std=..shax].  Builds 256 deterministic 48-byte framed packets
::    and runs 1,200 routing rounds: header slicing (cut/end), SHA-256 checksum
::    verification (shax), per-connection map updates (~(get/put by)), ack
::    framing (can), and full connection-table jam/cue serialization.
::
=>  [std=..shax]
:-  .
!=
=,  std
=/  mk-pkt
  |=  [cid=@ud seq=@ud]
  =/  pay=@  (shax (mix cid (lsh [3 4] seq)))
  =/  hdr=@  (can 3 ~[[2 0x55aa] [4 cid] [4 seq] [2 32] [32 pay]])
  =/  chk=@  (end [3 4] (shax hdr))
  (can 3 ~[[44 hdr] [4 chk]])
=/  pkts=(list @)
  =|  k=@ud
  =|  out=(list @)
  |-
  ?:  =(k 256)  out
  $(k +(k), out [(mk-pkt (mod k 32) k) out])
=|  round=@ud
=|  acc=@ud
|-
?:  =(round 1.200)  acc
=/  conns=(map @ud [seq=@ud bytes=@ud digest=@ux])  ~
=/  rem=(list @)  pkts
=/  acks=(list @)  ~
|-
?~  rem
  =/  snap  (cue (jam conns))
  ^$(round +(round), acc (add acc (add (lent acks) (mug snap))))
=/  pkt=@    i.rem
=/  magic=@  (cut 3 [0 2] pkt)
=/  cid=@    (cut 3 [2 4] pkt)
=/  seq=@    (cut 3 [6 4] pkt)
=/  plen=@   (cut 3 [10 2] pkt)
=/  pay=@    (cut 3 [12 plen] pkt)
=/  chk=@    (cut 3 [44 4] pkt)
=/  exp=@    (end [3 4] (shax (end [3 44] pkt)))
?.  &(=(magic 0x55aa) =(chk exp))
  $(rem t.rem)
=/  prev  (fall (~(get by conns) cid) [seq=0 bytes=0 digest=0x0])
=/  ndig  (shax (mix digest.prev pay))
=/  ncon  (~(put by conns) cid [seq (add bytes.prev plen) ndig])
=/  ack   (can 3 ~[[2 0xaa55] [4 cid] [4 seq] [4 (end [3 4] ndig)]])
$(rem t.rem, conns ncon, acks [ack acks])
