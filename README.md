#   Nock Benchmarks

Benchmark code evaluations for comparing Nock evaluation performance.

Benchmarks include:

- `.hoon` source files for the Nock code.
- `.nock` files containing cells of `[subject formula]`.
- `.noun` jamfiles of the Nock code.
- `tests.json` with expected results for verification.

All benchmarks are self-contained as nouns; nothing is supplied externally at run time.  Most `.hoon` files inline every arm they need using the `|^` core pattern, with no dependency on `/sys/hoon` (see `ackermann.hoon` as the gold standard).  The two compiler benchmarks are the exception:  compiling Hoon is the whole point of them, so they carry the compiler in their subject.  See [Compiler benchmarks](#compiler-benchmarks).

##  Benchmarks

### Supplied

- [Ackermann function](https://en.wikipedia.org/wiki/Ackermann_function), `ackermann`
- [Sieve of Eratosthenes](https://en.wikipedia.org/wiki/Sieve_of_Eratosthenes), `sieve`
- [Naïve decrement](https://moronlab.blogspot.com/2010/01/decrement-in-reck.html), `dec`
- Naïve addition (similar), `add`
- Operations on direct atoms ($x < 2^{31}$), `atomcat`
- Operations on indirect atoms ($x > 2^{31}$), `atomdog`
- Operations on bignums ($x > 2^{63}$), `atomgmp`
- Addressing, `bigslot`
- [Fibonacci sequence (recursive generating function)](https://en.wikipedia.org/wiki/Fibonacci_sequence#Generating_function), `fibonacci`
- Factorial (tail-recursive), `factorial`

- [Matrix multiplication](https://en.wikipedia.org/wiki/Matrix_multiplication), `mmul`
- [SHA-512 hash](https://en.wikipedia.org/wiki/SHA-2), `sha512`

- Hoon compiler on the full `/sys/hoon.hoon`, `hoon`
- Hoon compiler on the abbreviated Nockchain prelude, `prelude`

#### Tier 1 — Ivory real-world kernels (`tier: "ivory"`)

Self-contained `[subject formula]` `.noun` jamfiles embedding only `..shax` (49 KB) or `..mink` (118 KB) from Hoon %135 — no Zuse dependency.  Each loops internally to run roughly 0.6–1.7 s on Vere 5.0 (Apple M4 Max).

- `treap-ho`: map/set treap CRUD (`uni`/`run`/`dif`/`tap`) + higher-order callbacks (`skim`/`sort`/`roll`), 600 rounds on a 1,000-entry map
- `packet-router`: Ames-style binary framing (`cut`/`end`/`can`), `shax` checksums, connection map state, and `jam`/`cue` snapshots (256 packets × 1,200 rounds)
- `jam-cue-dag`: `jam`/`cue` roundtrips on a 1,000-entry map and a 24-level shared DAG (250 rounds each)
- `merkle-shax`: 1,024-leaf SHA-256 Merkle tree construction + 64 inclusion-proof verifications (400 rounds)
- `mock-eval`: virtualized Nock execution via `+mink` with live Nock 12 scries, trapped `%2` exits, and `%1` scry blocks (10,000 rounds)
- `sieve-stdlib`: Sieve of Eratosthenes up to 20,000 using Hoon stdlib arithmetic and bit ops (30 rounds)
- `mmul-stdlib`: 30×30 dense matrix multiplication using Hoon stdlib arithmetic (60 rounds)

#### Tier 2 — Zuse `%408` application workloads (`tier: "zuse"`)

Self-contained `[subject formula]` `.noun` jamfiles (~1.2 MB each) embedding Zuse `%408` (`urbit/urbit` @ `2a6d5dd226`) paired with vendored payloads in `desk/bar/src/`.  Each loops internally to run roughly 1.3–1.9 s on Vere 5.0 (Apple M4 Max).

- `json-codec`: `de:json:html` + `en:json:html` roundtrip on a 21.5 KB nested API payload (3,500 rounds)
- `json-marshal`: `dejs:format` + `enjs:format` typed struct marshaling on 80 nested JSON objects (200 rounds)
- `base64-codec`: `en:base64:mimes:html` + `de:base64:mimes:html` on a 4,096-byte binary blob (120 rounds)
- `http-url`: Eyre URL path/query parsing (`apat`/`yque`) + `en-urlt`/`de-urlt` across 40 API URLs (40 rounds)
- `xml-sail`: `de-xml:html` + `en-xml:html` roundtrip on a 13.5 KB HTML/XML table (25 rounds)
- `clay-diff`: Hunt-McIlroy diff + patch roundtrip (`loss`/`lusk`/`lurk`) on 400-line Hoon slices (1,800 rounds)

### Real-world benchmarks (Tier 1 & Tier 2)

Like `hoon` and `prelude`, these benchmarks carry their required stdlib core (`..shax`, `..mink`, or `..zuse`) in the subject and ship only `.hoon` + `.noun` (omitting `.nock`).  The `.hoon` file under `desk/bar/` is the single source of truth for both Dojo `-build-file /=benchmark=/bar/<name>/hoon` and offline generation via `tools/gen-realworld-noun.py`:

```
tools/gen-realworld-noun.py --all
tools/gen-realworld-noun.py --mug --all
tools/gen-realworld-noun.py --tier ivory
tools/gen-realworld-noun.py --mug json-codec --arvo-sys /path/to/urbit/pkg/arvo/sys
```

Because `urbit eval` runs hashless against the ivory pill, Tier 1 (`ivory`) jamfiles match every `%fast` jet directly in both `urbit eval` and a live ship.  Tier 2 (`zuse`) jamfiles match all Zuse jets (`de:json`, `en:json`, `loss`) on a `%408` ship or when Zuse has been booted into cold state (as `tools/gen-realworld-noun.py --mug` does).  Every entry in `desk/bar/tests.json` carries a `"tier"` field (`"pure"`, `"compiler"`, `"ivory"`, or `"zuse"`) so runtimes can filter by dependency class.

### Compiler benchmarks

`hoon` and `prelude` compile Hoon source with the Hoon compiler — the compiler's own source, in the first case.  Their subject is not an atom but a cell of `[compiler source]`:  the compiler core, in which `+ride` is defined, paired with the text to be compiled.  The formula parses that text and compiles it against the `%noun` type, yielding a `[type nock]` pair.

The compiler comes from whatever subject the `.hoon` file is built against, so a ship of a different kelvin bakes a different compiler into the benchmark.  The shipped jamfiles hold Hoon %135 from Vere 4.3's ivory pill, and the hashes in `tests.json` pin that down; `tools/gen-hoon-noun.py --mug` rechecks them, and checks that the benchmark's product is exactly what `+ride` yields for the same source.

- `hoon` compiles `/sys/hoon.hoon` from [urbit/urbit](https://github.com/urbit/urbit), Hoon %135, 437 KB.
- `prelude` compiles `hoon/common/hoon.hoon` from [zorp-corp/nockchain](https://github.com/zorp-corp/nockchain), Hoon %138, 416 KB.

Both sources are vendored under `desk/bar/src/`.  These two benchmarks are much heavier than the rest — about 16 s and 18 s respectively under Vere 4.3 on an Apple M4 Max, against milliseconds for most of the suite — and they lean on the parser, the type system, and the `~+` memoization cache rather than on arithmetic.  They also lean on jets, unlike the rest of the suite:  the compiler in the subject is a jet-matched core, and a runtime that fails to match it is slower by orders of magnitude — the same compile took forty times as long unjetted under `urbit eval`, and on a ship of a mismatched kelvin had not finished after half an hour.

Since the subject embeds the entire compiler, these two ship only the `.noun` jamfile (about 1 MB each); the printed `.nock` text form would run to tens of megabytes, and is omitted.  Their products are likewise too large to write into `tests.json`, so the expected result is recorded as a `+mug` hash under `result_mug` rather than `result`.

To rebuild the jamfiles, or to check a product against the recorded hash:

```
tools/gen-hoon-noun.py desk/bar/src/hoon-135.hoon desk/bar/hoon.noun
tools/gen-hoon-noun.py --mug desk/bar/src/hoon-135.hoon
```

That script drives `urbit eval`, which evaluates Hoon against the ivory pill and so needs no ship; set `URBIT` if the binary is not on your path.

### Desired

- [Fibonacci sequence (Binet's formula)](https://en.wikipedia.org/wiki/Fibonacci_sequence#Relation_to_the_golden_ratio), `fibformula` (requires FP core)
- [Mandelbrot set](https://en.wikipedia.org/wiki/Mandelbrot_set), `mandelbrot` (easier with FP core)
- [MD5 hash](https://en.wikipedia.org/wiki/MD5), `md5`

##  Nock Reference Tests

The `norm/` directory contains a comprehensive test suite of Nock 4K opcodes (0–11 plus autocons).  See [`norm/README.md`](norm/README.md) and [`norm/REFERENCE.md`](norm/REFERENCE.md) for details.

##  Running

Nock benchmarks supply the subject and the formula as a cell; no arguments are externally specified.  In the Urbit Dojo, a benchmark may be run directly as:

```
=nok -build-file /=benchmark=/bar/ackermann/hoon
~>  %bout  .*(-.nok +.nok)
```

For cases for which a computation may run unreasonably long, the `%jinx` hint may be used to time-limit the computation:  `~>  %jinx.[~s100]`.

##  Reporting

A benchmark report should include the following data:

1. Hardware (CPU chipset):  `cat /proc/cpuinfo`, then report `model name` and number of cores (`siblings`)
2. Host OS:  `hostnamectl`, then report `Operating System` and `Kernel`.
3. Runtime version:  `urbit --version`, then report major version.  (With Vere and Ares developer builds, report the commit hash or release candidate number, etc.)
4. Statistics:  run a given calculation many times, and report $n$, $\max(t)$, $\min(t)$, and mean $\bar{t}$.  Include any critical details about the computation (such as range of input arguments).

