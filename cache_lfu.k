namespace cache_lfu;

import std;
import .internal.cache_lfu_core;

struct LfuCache {
    cap:  i64     = 4,
    len:  i64     = 0,
    keys: i64[16] = [0; 16],
    freq: i64[16] = [0; 16],
    ts:   i64[16] = [0; 16],
}

struct EvictResult {
    ok:          bool = false,
    rc:          i64  = 0,
    evicted_key: i64  = -1,
    len_after:   i64  = 0,
}

fn lfu_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid cache capacity or key"; }
    return "cache empty nothing to evict";
}

fn evict_rare(c: LfuCache&, key: i64, now: i64) -> EvictResult {
    if c.cap <= 0 || c.cap > 16 || key <= 0 || now < 0 {
        return EvictResult { ok: false, rc: 1, evicted_key: -1, len_after: c.len };
    }
    let pos = cache_lfu_core::find_key(c.keys[..], c.len, key);
    if pos >= 0 {
        c.freq[pos] += 1;
        c.ts[pos] = now;
        return EvictResult { ok: true, rc: 0, evicted_key: -1, len_after: c.len };
    }
    if c.len < c.cap {
        let idx = c.len;
        c.keys[idx] = key;
        c.freq[idx] = 1;
        c.ts[idx] = now;
        c.len = idx + 1;
        return EvictResult { ok: true, rc: 0, evicted_key: -1, len_after: c.len };
    }
    var victim: i64 = 0;
    var best_freq = c.freq[0];
    var best_ts = c.ts[0];
    for i in 1..c.len {
        let better_freq = c.freq[i] < best_freq;
        if better_freq || (c.freq[i] == best_freq && c.ts[i] < best_ts) {
            victim = i;
            best_freq = c.freq[i];
            best_ts = c.ts[i];
        }
    }
    let evicted = c.keys[victim];
    c.keys[victim] = key;
    c.freq[victim] = 1;
    c.ts[victim] = now;
    return EvictResult { ok: true, rc: 0, evicted_key: evicted, len_after: c.len };
}
