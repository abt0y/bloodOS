#!/bin/bash
# Each case is written to case.blood, checked, then removed. All should be rejected except d2.
cd "$(dirname "$0")" && . ../scripts/blood-env.sh || exit 1
run() { echo "=== $1"; printf 'namespace neg\n\n%b\n' "$2" > case.blood; cat case.blood; echo '$ blood check .'; blood check . 2>&1; echo "exit=$?"; rm case.blood; echo "restored: $(blood check . 2>&1)"; }
EAT='fn eat(move v: Vec<u64>) -> u64 { v.len() }\n'
LONG='"a string that is long enough to live on the heap"'
run "a) failing call without fails" 'pub fn caller() -> u64 {\n    risky(3)\n}'
run "b) ? without fails clause" 'pub fn caller() -> u64 {\n    risky(3)?\n}'
run "b2) fails names wrong type" '@derive(Copy)\nstruct Other {}\nfn caller() -> u64 fails { Other } {\n    risky(3)?\n}'
run "c) unbound name" 'pub fn caller() -> u64 {\n    let total = 1u64\n    totl + 1\n}'
run "c2) undeclared function" 'pub fn caller() -> u64 {\n    nothing_here(1)\n}'
run "d1) use after move" "${EAT}fn f() -> u64 {\n    let v: Vec<u64> = [1, 2]\n    let a = eat(move v)\n    a + v.len()\n}"
run "d2) let w = v, both only read (accepted: w is a view)" 'fn f() -> u64 {\n    let v: Vec<u64> = [1, 2]\n    let w = v\n    v.len() + w.len()\n}'
run "d3) let w = v, then mutate w" 'fn f() -> u64 {\n    let v: Vec<u64> = [1, 2]\n    let w = v\n    w.push(3)\n    v.len() + w.len()\n}'
run "d4) move in loop" "${EAT}fn f() -> u64 {\n    let v: Vec<u64> = [1, 2]\n    let t: u64 = 0\n    for i in 0u64..3 { t += eat(move v) }\n    t\n}"
run "d5) conditional move then use" "${EAT}fn f(c: bool) -> u64 {\n    let v: Vec<u64> = [1, 2]\n    if c { let _ = eat(move v) }\n    v.len()\n}"
run "d6) owner grows while view live" 'fn f() -> u64 {\n    let v: Vec<u64> = [1, 2]\n    let view = v.view_of()\n    for i in 0u64..100 { v.push(i) }\n    view[0]\n}'
run "d7) mutate while iterating" 'fn f() -> u64 {\n    let v: Vec<u64> = [1, 2]\n    for x in v { v.push(x) }\n    v.len()\n}'
run "d8) stale view across loop iterations" "fn f() -> () {\n    let v: Vec<str> = [$LONG]\n    let last: Option<view str> = .None\n    for i in 0u64..50 {\n        v.push($LONG)\n        if last is .Some(s) { assert s.len() > 0 }\n        last = v.get_view(0)\n    }\n}"
run "d9) linear Fd never closed" 'test "t" {\n    provide { std.sys.Host } {\n        let fd: std.os.Fd = std.sys.Fs.open("/tmp/neg_fd", std.sys.OpenHow.Truncate)?\n    }\n}'
