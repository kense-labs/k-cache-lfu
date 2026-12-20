import std;
import cache_lfu from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for f0 in 1..3 {
        for f1 in 1..3 {
            for t0 in 1..3 {
                for key in 0..4 {
                    var c = cache_lfu::LfuCache { cap: 2, len: 2, .. };
                    c.keys[0] = 1; c.freq[0] = f0; c.ts[0] = t0;
                    c.keys[1] = 2; c.freq[1] = f1; c.ts[1] = 1;
                    let exp = key > 0;
                    var wev: i64 = -1;
                    if exp && key == 3 {
                        if f1 < f0 || (f1 == f0 && 1 < t0) { wev = 2; } else { wev = 1; }
                    }
                    let r = cache_lfu::evict_rare(c, key, 10);
                    let post = if exp {
                        r.rc == 0 && r.evicted_key == wev && c.len == 2
                    } else {
                        r.rc > 0 && c.len == 2 && r.evicted_key == -1
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
