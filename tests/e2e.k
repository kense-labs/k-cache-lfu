import std;
import cache_lfu from "..";

fn main() {
    var c = cache_lfu::LfuCache { cap: 2, .. };
    assert(cache_lfu::evict_rare(c, 1, 1).ok);
    assert(cache_lfu::evict_rare(c, 2, 2).ok);
    assert(cache_lfu::evict_rare(c, 1, 3).ok); // key 1 freq=2, key 2 freq=1
    let r = cache_lfu::evict_rare(c, 3, 4);
    assert(r.ok && r.evicted_key == 2 && r.len_after == 2);

    let bad = cache_lfu::evict_rare(c, 0, 5);
    assert(!bad.ok && bad.rc == 1);
    assert(cache_lfu::lfu_diagnostic(bad.rc) == "invalid cache capacity or key");
    // diagnostic coverage
    assert(cache_lfu::lfu_diagnostic(0) == "ok");
    assert(cache_lfu::lfu_diagnostic(1) == "invalid cache capacity or key");
    assert(cache_lfu::lfu_diagnostic(99) == "cache empty nothing to evict");
    assert(cache_lfu::lfu_diagnostic(-1) == "cache empty nothing to evict");
    print("E2E OK");
}
