# Blood 0.0.23 testing report

> Note: this report describes the **original** archive, before revision. This package no longer ships the broken bundled Clang; see `documentation.md`. The `session.txt` it mentions is now `hostos/demo.txt`.

## Verdict
- **Package as shipped: FAIL.** `check` works, but `test` and `run` cannot start Clang because `libLLVM.so.19.1` is not in the archive.
- **Compiler and runtime, with that library supplied: PASS** on everything tried.
- **Can Blood run a hosted OS as one program? Yes,** for a userspace, teaching-scale OS (`hostos/`): scheduler, processes, IPC, VFS and shell. It is not bare metal (limits below).
- **Trust:** enough for experiments and prototypes, not for production. It is pre-alpha, the skill file says crypto and TLS are unaudited, and this was a narrow test (one Linux x86-64 machine, 1 CPU).

## Environment
| Item | Value |
|---|---|
| blood | 0.0.23 (#304e45c1, store vintage #ce5d0f30) |
| blood-dev | 0.4.0 |
| Commands | `.blood/bin/blood`, `.blood/bin/blood-dev` (wrappers for `.blood/toolchains/v0.0.23/`) |
| BLOOD_CC | `.blood/clang-bin/clang` (Debian clang 19.1.7) |
| Host | Linux x86_64, glibc 2.39, 1 CPU, 3.9 GiB RAM, AVX2 |

**Deviation from your setup rules.** I downloaded Ubuntu's `libllvm19` (19.1.1) into a separate directory and set `LD_LIBRARY_PATH` to it, in addition to `. scripts/blood-env.sh`. Every PASS below that builds native code depends on this. It mixes a 19.1.1 library with a 19.1.7 Clang: it worked here but is not the shipped combination. SHA-256 sums of all files under `.blood/` and `docs/` were unchanged at the end of testing.

To reproduce:
```sh
apt-get update && apt-get download libllvm19 && dpkg-deb -x libllvm19_*.deb llvm
. scripts/blood-env.sh
export LD_LIBRARY_PATH=$PWD/llvm/usr/lib/x86_64-linux-gnu
```

## Results
| Phase | Command | Expected | Actual | Result |
|---|---|---|---|---|
| Setup | `blood --version`, `blood-dev --version` | 0.0.23, 0.4.0 | matched (log B) | PASS |
| 1 as shipped | `blood check .` | `ok: check` | `ok: check` (log A) | PASS |
| 1 as shipped | `blood test .` | 3/3 | 0 run, 3 refused, exit 2 (log A) | **FAIL** |
| 1 as shipped | `blood run .` | greeting | clang exit 127, exit 1 (log A) | **FAIL** |
| 1 with library | check, test, run | ok, 3/3, greeting | as expected (log B) | PASS |
| 1 | `blood guide list` + 3 topics | readable | 15 topics (log C) | PASS |
| 2 | `trial/`: check, test, lint, run | clean | 4/4, 0 findings (log B) | PASS |
| 2 sanity | wrong assert in `loop.blood` | test fails | `30 != 31`, exit 1 (log D) | PASS |
| 3a | failing call, no `fails` | rejected | `unhandled_failure` (log E) | PASS |
| 3b | `?`, no matching `fails` | rejected | `unhandled_failure` (log E) | PASS |
| 3c | unbound name | rejected | `unbound_name` (log E) | PASS |
| 3d | use after move and related | rejected | rejected; one intended accept (log E) | PASS |
| 4 | repeated `blood check .` | skips work | yes (log F) | PASS |
| 4 | `blood test --engine vm`, no BLOOD_CC, no library | runs | 3/3, no Clang launched (log G) | PASS |
| Extra | `hostos/`: check, test (native and VM), session | works | 9/9 on both (log B) | PASS |

## Guide summary (`blood guide`)
- 15 offline topics, including language, ownership, effects, testing, concurrency, ffi, perf and traps.
- `std` is a compact card of exact signatures (borrow/move, `needs`, `fails`), the most useful page while writing code.
- `effects` and `testing` give runnable patterns for `provide` layers, `try`/`catch`, seeds, fuzzing and the VM engine.

## Compile errors met while writing code
`trial/` compiled and passed on the first attempt, so it produced none. `hostos/` produced these, all my mistakes:

1. `[check] rejected convention_mismatch: `std.text.from_utf8` takes argument 1 by `view`, but this argument is `move`` (user.blood:166). The function only borrows. Fixed by dropping `move`.
2. `[load] rejected syntax_error: expected a newline or ';'` (hostos_tests.blood:19). I put two statements on one line. Fixed by splitting them.
3. `[check] rejected convention_mismatch: `std.text.join` takes argument 1 by `view`, but this argument is `move`` (hostos_tests.blood:54). Same fix as 1.

A test also caught a logic bug in my OS: `cat` read only its first file. It is fixed.

## Phase 3: diagnostic quality
**Good.** Every error has a stable code, file:line:column and a source excerpt. Ownership errors also point to where the value was moved or borrowed, and most suggest a fix. `unbound_name` suggests near names.

**Weak.**
- `nothing_here` is reported as `unbound_name: nothing_here`, without the words "is not bound" that the typo case has.
- Messages expose internal ids such as `(expr 9)`.
- The move-in-loop message says the same advice twice.
- In an earlier probe (`let w = v`, then `eat(move w)`), the headline was only `view_escapes: borrowed view`. The explanation was in the hint.

**Ownership gaps: none found, which does not prove there are none.** Besides log E, these were also rejected in earlier probes: a view returned by a function then owner cleared, a view in a struct, a closure mutating a viewed Vec, an arena escape, a move in a `match` arm, replacing a struct behind a view, a Map view then insert, a generic `view` identity, a `str` slice then push, and `defer` on a moved value.

**Surprise:** `let w = v` is inferred from later use. It is a view if both are only read (d2) and a move if `w` is mutated (d3). This is sound, but you cannot tell which from the line itself.

## Phase 4: timings
| State | blood-demo | 2,000-function package |
|---|---|---|
| Cold | 0.403 s | 1.173 s |
| Unchanged | 0.010 s | 0.010 s |
| One line changed | 0.017–0.018 s (3 trials) | 0.032 s |

Incremental skipping works (log F). After a signature change, the caller error was still reported, with exit 1.

## Hosted OS (`hostos/`)
- **Kernel:** syscalls (`abi.blood`), round-robin scheduler with blocking and wakeup, process table, exit/wait/kill, pipes, in-memory VFS.
- **Userland:** `sh` with `| < > >> &`, quotes and `cd pwd status exit`; `echo cat wc grep upper head yes spin ps ls mkdir rm kill true false`.
- **Checked:** 9 tests; output appears as input arrives (+1.0 s, +3.0 s for input sent at those times); 3,000 three-pipe lines (12,001 processes) ran in 0.343 s.
- **Run it:** `cd hostos && blood run .` (add `blood build hostos.main -o os && ./os -x < session.txt` for an echoed script).

**Limits.**
- Processes are state machines scheduled by my kernel, one syscall per time slice. They are not OS threads or Blood tasks, so there is no preemption inside a step and no memory isolation.
- Programs are compiled into the kernel.
- The filesystem is lost on exit, and finished process records are never freed (background jobs stay as zombies).
- Pipe capacity (16 bytes) is a threshold: one write may overshoot it.
- No globbing, variables, permissions or signals other than kill. `head` and `grep` work on the chunks they receive, so a line split across chunks would be mishandled.

## Bugs and surprises
1. **Blocker: missing `libLLVM.so.19.1`.** `.blood/clang-bin/clang:27` and `:33` point the loader at `clang-usr/usr/lib/x86_64-linux-gnu`, which has `libclang-cpp` but no `libLLVM`. No copy of it is in the zip.
2. **`README.md:7` and `:10` are wrong** that nothing else needs installing.
3. **`blood check` alone hides the breakage:** it passes while nothing can be built.
4. `let w = v` inference (above), and the diagnostic wording issues (above).

## Not tested
Blood tasks, channels and parallelism; FFI and C interop; `--release`, sanitizers, fuzzing; cross-compilation; packages under `pkg/`; the daemon and LSP; other platforms.

---
## Log A: Phase 1 as shipped
```text
$ blood check .
ok: check
exit=0
$ blood test .
query-v2 test scope=local
blood_demo.greets (depth 0, Direct) native
blood_demo.probe.defaults and loops (depth 0, Direct) native
blood_demo.probe.spans compare and print (depth 0, Direct) native
refused blood_demo.greets: [lower] rejected emit: cc exit 127: /home/claude/w/blood-project/.blood/clang-usr/usr/lib/llvm-19/bin/clang: error while loading shared libraries: libLLVM.so.19.1: cannot open shared object file: No such file or directory
 (--version)
refused blood_demo.probe.defaults and loops: same as above
refused blood_demo.probe.spans compare and print: same as above
listed=0 picked=3 executed=0 passed=0 failed=0 skipped=0 refused=3
exit=2
$ blood run .
error: [lower] rejected emit: cc exit 127: /home/claude/w/blood-project/.blood/clang-usr/usr/lib/llvm-19/bin/clang: error while loading shared libraries: libLLVM.so.19.1: cannot open shared object file: No such file or directory
 (--version)
exit=1
```

## Log B: with the library (versions, demo, trial, hostos)
```text
$ blood --version; blood-dev --version
blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)
blood-dev 0.4.0
$ blood check .
ok: check
exit=0
$ blood test .
ok listed=0 picked=3 executed=3 passed=3 failed=0 skipped=0 refused=0
exit=0
$ blood run .
hello from blood_demo
exit=0
[trial] $ blood check .
ok: check
exit=0
[trial] $ blood test .
ok listed=0 picked=4 executed=4 passed=4 failed=0 skipped=0 refused=0
exit=0
[trial] $ blood lint
ok: 0 lint findings
exit=0
[trial] $ blood run .
1000/8 = 125
point=Point { x: 2, y: 2 } third=9 evens=30
exit=0
[hostos] $ blood check .
ok: check
exit=0
[hostos] $ blood test .
ok listed=0 picked=9 executed=9 passed=9 failed=0 skipped=0 refused=0
exit=0
[hostos] $ blood lint
shell.blood:60:25: advice lint[silent_try_discard] (hostos.tokens): discarded `try` result silently swallows any failure | fix: propagate with `?`, handle expected failures in `catch { ... }`, or log the error
exit=0
[hostos] $ blood test --engine vm .
ok listed=0 picked=9 executed=9 passed=9 failed=0 skipped=0 refused=0
exit=0
ok: built hostos.main -> /home/claude/w/hostos.bin
[hostos] $ hostos.bin -x < session.txt
hostos$ mkdir /home
hostos$ cd /home
hostos$ pwd
/home
hostos$ echo "hello hosted world" > a.txt
hostos$ echo second line >> a.txt
hostos$ cat a.txt a.txt | wc
4 10 62
hostos$ cat a.txt | grep second | upper > b.txt
hostos$ cat b.txt
SECOND LINE
hostos$ ls
a.txt
b.txt
hostos$ yes | head 3
y
y
y
hostos$ spin &
[bg] 14
hostos$ ps
PID PPID STATE SLICES CMD
1 0 blocked 72 sh
14 1 ready 5 spin
15 1 ready 0 ps
hostos$ kill 13
kill: failed
hostos$ ps
PID PPID STATE SLICES CMD
1 0 blocked 80 sh
14 1 ready 19 spin
17 1 ready 0 ps
hostos$ echo hi | cat > /no/such
error: cannot open output
hostos$ cat < /nope | wc
error: cannot open input
0 0 0
hostos$ status
0
hostos$ nosuchcmd
nosuchcmd: command not found
hostos$ status
1
hostos$ exit

kernel: halted procs=22 ticks=243 blocks=16
exit=1
```

## Log C: guide
```text
$ blood guide list
Blood guide topics (run `blood guide <topic>`, `blood guide list`, or add `--json`):
  overview      Default overview: minimal package, 5 core laws, workflow, live verbs
  std           Compact typed everyday std signature card
  language      Syntax, types, structs/enums, pattern matching, traits, generics, loops, closures, visibility
  ownership     Borrows, mut/move at call sites, linear types, 24-byte buffers, views, clone ladder
  effects       needs/fails/provide, try/catch, ?/??, defer/errdefer, diagnostic codes
  bytes         Bytes, [u8], str vs Vec<u8>, what copies vs borrows, UTF-8, Reader/Writer, bind.Pack
  packages      package.blood, workspace.blood, blood pkg, blood toolchain, and a list of Blood's own packages
  concurrency   Tasks, PoolTasks, scoped parallelism, channels, Mutex, atomics, cancellation
  testing       test blocks, assert, dbg(), TempDir, MemFs, blood test flags, --seeds, pkg/verify
  ui            pkg/ui native GUI, pkg/tui terminal UI, pkg/terminal (App, Style, tokens)
  perf          blood profile, blood bench, @budget, @overflow, SIMD, hidden clones, files and sockets
  ffi           Declaring C code, extern service, @export, abi.C, library builds, WebAssembly
  style         Everyday Prefer/Avoid idioms, package/file layout, visibility, fluent config, build DSLs
  naming        Canonical vocabulary, lookup/ownership suffixes, predicates, avoiding stutter
  traps         Common compiler/runtime traps, CLI refusals, and what Blood does not have yet

Also opened: `blood guide std`, `blood guide testing`, `blood guide effects`.

$ blood guide std | head -5
Blood std (exact sigs; params borrow unless mut/move; `blood map --sig std/FILE.blood`)
CLI: pub fn main() fails { std.sys.IoError, std.Malformed } { provide { std.sys.Host } { let a = std.os.args(); let s = if a.len() > 0 { std.sys.Fs.read_text(a[0])? } else { std.sys.Stdio.read_all_bytes(std.u64.MAX)?.to_str()? }; std.sys.Stdio.write_out(s)? } }
str/std.text ("$x" "${e}"; .clone()->str; s[a..b]->view str traps utf8_boundary; see .chars()/.floor_char_boundary):
  .len()->u64 .byte(u64)->u8 .is_empty()->bool .starts_with(str)->bool .ends_with(str)->bool .contains(str)->bool
  .find(str)/.find_from(str,u64)->u64 fails { NotFound } mut .push(str)
```

## Log D: a wrong assert fails (excerpt copied from the Phase 2 run)
```text
trial.sum of even numbers up to n (depth 0, Direct) native
  fail cases=1: blood failure: assert failed in trial:trial.sum of even numbers up to n#aef3867c2891 (loop.blood:16)
30 != 31
exit=1
listed=0 picked=4 executed=1 passed=3 failed=1 skipped=0 refused=0 cached=3
```

## Log E: negative cases (`neg/run-negative.sh`)
```text
=== a) failing call without fails
namespace neg

pub fn caller() -> u64 {
    risky(3)
}
$ blood check .
[check] rejected unhandled_failure: `neg.risky` raises `neg.Bad`, which is not handled here — write `try ...`, or handle them with `catch` (neg.caller) at case.blood:4:5 (expr 0)
 --> case.blood:4:5
  |
4 |     risky(3)
  hint: propagate it with `expr?` (adding `fails { neg.Bad }` to the signature), or handle it here: `try { expr? } catch { neg.Bad { .. } => ... }` (or `expr ?? fallback` for a default). Inside a `test "..." { ... }` block no `fails` row is needed: a `?` there fails the test with that error
error: 1 definition(s) refused
exit=1
restored: ok: check
=== b) ? without fails clause
namespace neg

pub fn caller() -> u64 {
    risky(3)?
}
$ blood check .
[check] rejected unhandled_failure: `neg.Bad` is not handled here — add `neg.Bad` to this function's `fails { ... }` clause (`fails { neg.Bad }` where it has none), or handle it with `try { ... } catch { neg.Bad { .. } => ... }` (neg.caller) at case.blood:4:5 (expr 0)
 --> case.blood:4:5
  |
4 |     risky(3)?
  hint: propagate it with `expr?` (adding `fails { neg.Bad }` to the signature), or handle it here: `try { expr? } catch { neg.Bad { .. } => ... }` (or `expr ?? fallback` for a default). Inside a `test "..." { ... }` block no `fails` row is needed: a `?` there fails the test with that error
error: 1 definition(s) refused
exit=1
restored: ok: check
=== b2) fails names wrong type
namespace neg

@derive(Copy)
struct Other {}
fn caller() -> u64 fails { Other } {
    risky(3)?
}
$ blood check .
[check] rejected unhandled_failure: `neg.Bad` is not handled here — add `neg.Bad` to this function's `fails { ... }` clause (`fails { neg.Bad }` where it has none), or handle it with `try { ... } catch { neg.Bad { .. } => ... }` (neg.caller) at case.blood:6:5 (expr 0)
 --> case.blood:6:5
  |
6 |     risky(3)?
  hint: propagate it with `expr?` (adding `fails { neg.Bad }` to the signature), or handle it here: `try { expr? } catch { neg.Bad { .. } => ... }` (or `expr ?? fallback` for a default). Inside a `test "..." { ... }` block no `fails` row is needed: a `?` there fails the test with that error
error: 1 definition(s) refused
exit=1
restored: ok: check
=== c) unbound name
namespace neg

pub fn caller() -> u64 {
    let total = 1u64
    totl + 1
}
$ blood check .
[load] rejected unbound_name: totl is not bound; did you mean total? (case.blood) at case.blood:5:5
 --> case.blood:5:5
  |
5 |     totl + 1
exit=1
restored: ok: check
=== c2) undeclared function
namespace neg

pub fn caller() -> u64 {
    nothing_here(1)
}
$ blood check .
[load] rejected unbound_name: nothing_here (case.blood) at case.blood:4:5
 --> case.blood:4:5
  |
4 |     nothing_here(1)
exit=1
restored: ok: check
=== d1) use after move
namespace neg

fn eat(move v: Vec<u64>) -> u64 { v.len() }
fn f() -> u64 {
    let v: Vec<u64> = [1, 2]
    let a = eat(move v)
    a + v.len()
}
$ blood check .
[access] rejected use_after_move: use of moved value `v` (moved at expr 6) — `.clone()` `v` before moving it (neg:neg.f) at case.blood:7:9 (expr 9)
 --> case.blood:7:9
  |
7 |     a + v.len()
 at case.blood:6:22 (expr 6): `v` moved here
 --> case.blood:6:22
  |
6 |     let a = eat(move v)
error: 1 definition(s) refused
exit=1
restored: ok: check
=== d2) let w = v, both only read (accepted: w is a view)
namespace neg

fn f() -> u64 {
    let v: Vec<u64> = [1, 2]
    let w = v
    v.len() + w.len()
}
$ blood check .
ok: check
exit=0
restored: ok: check
=== d3) let w = v, then mutate w
namespace neg

fn f() -> u64 {
    let v: Vec<u64> = [1, 2]
    let w = v
    w.push(3)
    v.len() + w.len()
}
$ blood check .
[access] rejected use_after_move: use of moved value `v` (moved at expr 5) — `.clone()` `v` before moving it (neg:neg.f) at case.blood:7:5 (expr 11)
 --> case.blood:7:5
  |
7 |     v.len() + w.len()
 at case.blood:5:13 (expr 5): `v` moved here
 --> case.blood:5:13
  |
5 |     let w = v
error: 1 definition(s) refused
exit=1
restored: ok: check
=== d4) move in loop
namespace neg

fn eat(move v: Vec<u64>) -> u64 { v.len() }
fn f() -> u64 {
    let v: Vec<u64> = [1, 2]
    let t: u64 = 0
    for i in 0u64..3 { t += eat(move v) }
    t
}
$ blood check .
[access] rejected use_after_move: use of moved value `v` — `.clone()` `v` before moving it; the value was moved once already: move it once, at its last use, or `.clone()` it before the move (neg:neg.f) at case.blood:7:38 (expr 15)
 --> case.blood:7:38
  |
7 |     for i in 0u64..3 { t += eat(move v) }
error: 1 definition(s) refused
exit=1
restored: ok: check
=== d5) conditional move then use
namespace neg

fn eat(move v: Vec<u64>) -> u64 { v.len() }
fn f(c: bool) -> u64 {
    let v: Vec<u64> = [1, 2]
    if c { let _ = eat(move v) }
    v.len()
}
$ blood check .
[access] rejected use_after_move: use of moved value `v` (moved at expr 9) — `.clone()` `v` before moving it (neg:neg.f) at case.blood:7:5 (expr 12)
 --> case.blood:7:5
  |
7 |     v.len()
 at case.blood:6:29 (expr 9): `v` moved here
 --> case.blood:6:29
  |
6 |     if c { let _ = eat(move v) }
error: 1 definition(s) refused
exit=1
restored: ok: check
=== d6) owner grows while view live
namespace neg

fn f() -> u64 {
    let v: Vec<u64> = [1, 2]
    let view = v.view_of()
    for i in 0u64..100 { v.push(i) }
    view[0]
}
$ blood check .
[access] rejected live_view: cannot mutate or move `v` while a view of it is still live — finish the view or `.clone()` it (neg:neg.f) at case.blood:6:26 (expr 11)
 --> case.blood:6:26
  |
6 |     for i in 0u64..100 { v.push(i) }
 at case.blood:5:16 (expr 5): borrowed here
 --> case.blood:5:16
  |
5 |     let view = v.view_of()
error: 1 definition(s) refused
exit=1
restored: ok: check
=== d7) mutate while iterating
namespace neg

fn f() -> u64 {
    let v: Vec<u64> = [1, 2]
    for x in v { v.push(x) }
    v.len()
}
$ blood check .
[access] rejected aliased_loop_source: cannot mutate `v` while iterating over it (borrowed at expr 5) — collect edits or iterate over a `.clone()` (neg:neg.f) at case.blood:5:18 (expr 7)
 --> case.blood:5:18
  |
5 |     for x in v { v.push(x) }
 at case.blood:5:5 (expr 5): borrows `v` here
 --> case.blood:5:5
  |
5 |     for x in v { v.push(x) }
error: 1 definition(s) refused
exit=1
restored: ok: check
=== d8) stale view across loop iterations
namespace neg

fn f() -> () {
    let v: Vec<str> = ["a string that is long enough to live on the heap"]
    let last: Option<view str> = .None
    for i in 0u64..50 {
        v.push("a string that is long enough to live on the heap")
        if last is .Some(s) { assert s.len() > 0 }
        last = v.get_view(0)
    }
}
$ blood check .
[access] rejected live_view: cannot mutate or move `v` while view `last` borrows it (borrowed at expr 23) — finish using `last` first or `.clone()` it (neg:neg.f) at case.blood:7:9 (expr 9)
 --> case.blood:7:9
  |
7 |         v.push("a string that is long enough to live on the heap")
 at case.blood:9:16 (expr 23): `last` borrows `v` here
 --> case.blood:9:16
  |
9 |         last = v.get_view(0)
error: 1 definition(s) refused
exit=1
restored: ok: check
=== d9) linear Fd never closed
namespace neg

test "t" {
    provide { std.sys.Host } {
        let fd: std.os.Fd = std.sys.Fs.open("/tmp/neg_fd", std.sys.OpenHow.Truncate)?
    }
}
$ blood check .
[access] rejected linear_not_consumed: linear value `fd` must be consumed before scope exit; a `linear` value must be consumed exactly once: pass it on to the function that consumes it (`close(move x)`, `send(move x)`), or return it (neg:neg.t) at case.blood:5:29 (expr 4)
 --> case.blood:5:29
  |
5 |         let fd: std.os.Fd = std.sys.Fs.open("/tmp/neg_fd", std.sys.OpenHow.Truncate)?
  hint: consume `fd` on every exit path (e.g. `close(move fd)` or return it)
error: 1 definition(s) refused
exit=1
restored: ok: check
```

## Log F: incremental check (abridged by hand from `--self-profile` output, 2,000 functions)
```text
cold:
  profile: wall 993.309 ms
  query wave  (2000/2000 roots, 0 failed, 2000 checks, 6000 producers)
one line changed:
  profile: wall 24.995 ms
  query wave  (1/1 roots, 0 failed, 1 checks, 3 producers)
unchanged:
  profile: wall 2.594 ms
  asks: 1 hit, 0 fresh, 0 stale
signature change:
  breaking change exit=1
  [check] rejected type_mismatch: expected `u64`, found `u32` ... at m3.blood:4:24
```

## Log G: VM without Clang (abridged by hand; fresh cache, BLOOD_CC and LD_LIBRARY_PATH unset)
```text
$ blood test --engine vm
ok listed=0 picked=3 executed=3 passed=3 failed=0 skipped=0 refused=0
exit=0
strace execve: .blood/bin/blood, /usr/bin/dirname (x2), toolchains/v0.0.23/blood  (no clang, cc or gcc)

control, `blood run .`:
error: native link failed for blood_demo.main ... could not start clang
exit=1
```
