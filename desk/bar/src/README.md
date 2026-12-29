#  Vendored benchmark inputs

Inputs for the compiler and Zuse application benchmarks; see the repository
README.  None of these files is compiled by the desk — `.hoon` files are read
as raw text, and `.txt` files are read via the `%txt` (`wain`) mark.

| File | Used by | Origin |
| --- | --- | --- |
| `hoon-135.hoon` | `hoon` | [urbit/urbit](https://github.com/urbit/urbit) `pkg/arvo/sys/hoon.hoon` @ `64bc785` (%135) |
| `hoon-138.hoon` | `prelude` | [zorp-corp/nockchain](https://github.com/zorp-corp/nockchain) `hoon/common/hoon.hoon` @ `5228bfb` (%138) |
| `events-json.txt` | `json-codec`, `json-marshal` | Deterministic 80-item nested JSON API payload (21.5 KB) |
| `telemetry-xml.txt` | `xml-sail` | Deterministic 80-row HTML/XML telemetry table (13.5 KB) |
| `urls.txt` | `http-url` | 40 realistic Landscape/Eyre API URLs with queries and percent escapes (4.9 KB) |
| `diff-old.txt`, `diff-new.txt` | `clay-diff` | 400-line slice of `hoon-135.hoon` and a deterministic edited version (0.864 similarity) |

Replacing any compiler input means regenerating the matching `.noun` and
refreshing its hashes in `tests.json`:

```
tools/gen-hoon-noun.py desk/bar/src/hoon-135.hoon desk/bar/hoon.noun
tools/gen-hoon-noun.py --mug desk/bar/src/hoon-135.hoon
```

Replacing any Tier 1 (`ivory`) or Tier 2 (`zuse`) benchmark or payload means
regenerating its `.noun` and refreshing its hashes with:

```
tools/gen-realworld-noun.py --all
tools/gen-realworld-noun.py --mug --all
```
