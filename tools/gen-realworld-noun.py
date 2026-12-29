#!/usr/bin/env python3
"""Build and verify .noun jamfiles for the Tier 1 (ivory) and Tier 2 (Zuse)
real-world benchmarks without booting a ship.

Each benchmark's .hoon file under desk/bar/<name>.hoon is the single source of
truth for both Dojo `-build-file /=benchmark=/bar/<name>/hoon` and offline
generation here:
  - Tier 1 (`ivory`): embeds ..shax or ..mink from Vere's ivory pill (~50-120 KB).
  - Tier 2 (`zuse`): embeds ..zuse compiled from arvo.hoon + lull.hoon +
    zuse.hoon (~1.2 MB), with `/*  <face>  %txt  /bar/src/<file>/txt` imports
    resolved via `(to-wain:format ...)` to match desk/mar/txt.hoon bit-for-bit.

Usage:
  tools/gen-realworld-noun.py --all
  tools/gen-realworld-noun.py --mug --all
  tools/gen-realworld-noun.py --tier ivory treap-ho
  tools/gen-realworld-noun.py --mug json-codec --arvo-sys /path/to/arvo/sys

Set URBIT to point to the urbit binary if not on PATH.
"""

import argparse
import os
import re
import subprocess
import sys
import tempfile

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BAR_DIR = os.path.join(REPO_ROOT, "desk", "bar")
URBIT = os.environ.get("URBIT", "urbit")
DEFAULT_ARVO_SYS = os.environ.get(
    "ARVO_SYS", "/Users/neal/Code/urbit/urbit/pkg/arvo/sys"
)

IVORY_BENCHMARKS = [
    "treap-ho",
    "packet-router",
    "jam-cue-dag",
    "merkle-shax",
    "mock-eval",
    "sieve-stdlib",
    "mmul-stdlib",
]

ZUSE_BENCHMARKS = [
    "json-codec",
    "json-marshal",
    "base64-codec",
    "http-url",
    "xml-sail",
    "clay-diff",
]

FORD_TXT_RE = re.compile(r"^/\*\s+([a-z0-9-]+)\s+%txt\s+/bar/src/([a-z0-9-]+)/txt\s*$")


def hoon_hex(byts: bytes) -> str:
    """Render bytes as a Hoon @ux literal, dot-separated every four digits."""
    if not byts:
        return "0x0"
    hex_c = format(int.from_bytes(byts, "little"), "x")
    lead = len(hex_c) % 4 or 4
    return "0x" + ".".join(
        [hex_c[:lead]] + [hex_c[i : i + 4] for i in range(lead, len(hex_c), 4)]
    )


def load_bench_hoon(name: str):
    """Read desk/bar/<name>.hoon and extract any `/* face %txt /bar/src/...` imports."""
    path = os.path.join(BAR_DIR, f"{name}.hoon")
    imports = []
    body_lines = []
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            m = FORD_TXT_RE.match(line.rstrip("\r\n"))
            if m:
                face, src_stem = m.groups()
                src_path = os.path.join(BAR_DIR, "src", f"{src_stem}.txt")
                imports.append((face, src_path))
            else:
                body_lines.append(line)
    return imports, "".join(body_lines)


def eval_urbit(hoon: str, out_noun_path: str = None):
    """Run `urbit eval`, optionally writing the jammed noun to out_noun_path."""
    args = [URBIT, "eval"] + (["--jam", "--newt"] if out_noun_path else [])
    with tempfile.NamedTemporaryFile("w", suffix=".hoon", delete=False) as inp:
        inp.write(hoon)
        inp_path = inp.name
    raw_path = None
    try:
        if out_noun_path:
            with tempfile.NamedTemporaryFile("wb", suffix=".newt", delete=False) as raw:
                raw_path = raw.name
            with open(inp_path, "rb") as stdin_f, open(raw_path, "wb") as out_f:
                proc = subprocess.run(
                    args, stdin=stdin_f, stdout=out_f, stderr=subprocess.PIPE
                )
            if proc.returncode != 0:
                sys.stderr.write(proc.stderr.decode("utf-8", errors="replace"))
                sys.exit(f"urbit eval failed ({proc.returncode})")
            framed = open(raw_path, "rb").read()
            if len(framed) < 5:
                sys.stderr.write(proc.stderr.decode("utf-8", errors="replace"))
                sys.exit(f"eval: empty/short newt frame ({len(framed)} bytes)")
            length = int.from_bytes(framed[1:5], "little")
            jam = framed[5:]
            if framed[:1] != b"\x00" or len(jam) != length:
                sys.exit(f"eval: truncated output, {len(jam)} of {length} bytes")
            with open(out_noun_path, "wb") as f:
                f.write(jam)
            return len(jam), proc.stderr.decode("utf-8", errors="replace")
        else:
            with open(inp_path, "rb") as stdin_f:
                proc = subprocess.run(
                    args, stdin=stdin_f, stdout=subprocess.PIPE, stderr=subprocess.PIPE
                )
            out_s = proc.stdout.decode("utf-8", errors="replace")
            err_s = proc.stderr.decode("utf-8", errors="replace")
            if proc.returncode != 0:
                sys.stderr.write(err_s)
                sys.stderr.write(out_s)
                sys.exit(f"urbit eval failed ({proc.returncode})")
            return out_s, err_s
    finally:
        if os.path.exists(inp_path):
            os.remove(inp_path)
        if raw_path and os.path.exists(raw_path):
            os.remove(raw_path)


def build_ivory_hoon(name: str, mug_mode: bool) -> str:
    imports, body = load_bench_hoon(name)
    if imports:
        sys.exit(f"ivory benchmark {name} unexpectedly has %txt imports")
    if not mug_mode:
        return body
    return f"""=/  ben
{body}
?>  ?=(^ ben)
=/  out  ~>(%bout .*(-.ben +.ben))
:*  name=%{name}
    noun-mug=(mug ben)
    result-mug=(mug out)
    result-atom=?:(?=(@ out) out 0)
    jam-bytes=(met 3 (jam ben))
==
"""


def zuse_prelude_hoon(arvo_sys: str) -> str:
    def hfile(fn):
        p = os.path.join(arvo_sys, fn)
        if not os.path.exists(p):
            sys.exit(f"missing {p}; pass --arvo-sys /path/to/arvo/sys")
        return hoon_hex(open(p, "rb").read())

    return f"""=/  arvo-src=@t  `@t`{hfile('arvo.hoon')}
=/  lull-src=@t  `@t`{hfile('lull.hoon')}
=/  zuse-src=@t  `@t`{hfile('zuse.hoon')}
=/  arv  (slap !>(..ride) (rain /sys/arvo arvo-src))
=/  lul  (slap arv (rain /sys/lull lull-src))
=/  zus  (slap lul (rain /sys/zuse zuse-src))
"""


def build_zuse_bench_expr(name: str) -> str:
    imports, body = load_bench_hoon(name)
    binds = []
    for face, src_path in imports:
        raw_bytes = open(src_path, "rb").read()
        binds.append(f"=/  {face}=wain  (to-wain:format `@t`{hoon_hex(raw_bytes)})")
    return "\n".join(binds + [body])


def run_zuse_batch(names: list[str], arvo_sys: str, mug_mode: bool):
    """For --mug mode, compile zuse ONCE and evaluate all requested Zuse benchmarks
    in a single urbit eval process so zuse compilation is paid only once."""
    prelude = zuse_prelude_hoon(arvo_sys)
    if mug_mode:
        blocks = []
        for idx, name in enumerate(names):
            expr = build_zuse_bench_expr(name)
            blocks.append(
                f"""~&  %bench-start-{name}
=/  b{idx}  q:(slap zus (rain /bar/{name} `@t`{hoon_hex(expr.encode('utf-8'))}))
?>  ?=(^ b{idx})
=/  o{idx}  ~>(%bout .*(-.b{idx} +.b{idx}))
~&  %bench-end-{name}
=/  r{idx}
  :*  name=%{name}
      noun-mug=(mug b{idx})
      result-mug=(mug o{idx})
      result-atom=?:(?=(@ o{idx}) o{idx} 0)
      jam-bytes=(met 3 (jam b{idx}))
  ==
"""
            )
        ret = "~[" + " ".join(f"r{i}" for i in range(len(names))) + "]"
        code = prelude + "\n".join(blocks) + "\n" + ret + "\n"
        out_s, err_s = eval_urbit(code)
        print(err_s)
        print(out_s)
    else:
        for name in names:
            expr = build_zuse_bench_expr(name)
            code = (
                prelude
                + f"q:(slap zus (rain /bar/{name} `@t`{hoon_hex(expr.encode('utf-8'))}))\n"
            )
            out_path = os.path.join(BAR_DIR, f"{name}.noun")
            nbytes, _ = eval_urbit(code, out_noun_path=out_path)
            print(f"{out_path}: {nbytes} bytes", flush=True)


def main():
    par = argparse.ArgumentParser(description=__doc__)
    par.add_argument("names", nargs="*", help="benchmark names to build/verify")
    par.add_argument("--all", action="store_true", help="run all ivory + zuse benchmarks")
    par.add_argument(
        "--tier",
        choices=["ivory", "zuse"],
        help="run all benchmarks in a tier",
    )
    par.add_argument(
        "--mug",
        action="store_true",
        help="run benchmarks under %%bout and report mugs/results instead of writing .noun",
    )
    par.add_argument(
        "--arvo-sys",
        default=DEFAULT_ARVO_SYS,
        help="path to arvo/sys directory containing arvo.hoon, lull.hoon, zuse.hoon",
    )
    args = par.parse_args()

    if args.all:
        selected = IVORY_BENCHMARKS + ZUSE_BENCHMARKS
    elif args.tier == "ivory":
        selected = list(IVORY_BENCHMARKS)
    elif args.tier == "zuse":
        selected = list(ZUSE_BENCHMARKS)
    elif args.names:
        selected = args.names
    else:
        par.error("specify benchmark names, --tier, or --all")

    ivory_sel = [n for n in selected if n in IVORY_BENCHMARKS]
    zuse_sel = [n for n in selected if n in ZUSE_BENCHMARKS]
    unknown = [n for n in selected if n not in IVORY_BENCHMARKS and n not in ZUSE_BENCHMARKS]
    if unknown:
        sys.exit(f"unknown benchmark(s): {', '.join(unknown)}")

    for name in ivory_sel:
        if args.mug:
            code = build_ivory_hoon(name, mug_mode=True)
            out_s, err_s = eval_urbit(code)
            # Extract took line
            took = [l.strip() for l in err_s.splitlines() if "took " in l]
            print(f"=== {name} ({', '.join(took)}) ===", flush=True)
            print(out_s.strip(), flush=True)
        else:
            code = build_ivory_hoon(name, mug_mode=False)
            out_path = os.path.join(BAR_DIR, f"{name}.noun")
            nbytes, _ = eval_urbit(code, out_noun_path=out_path)
            print(f"{out_path}: {nbytes} bytes", flush=True)

    if zuse_sel:
        run_zuse_batch(zuse_sel, args.arvo_sys, mug_mode=args.mug)


if __name__ == "__main__":
    main()
