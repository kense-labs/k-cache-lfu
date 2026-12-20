namespace cache_lfu_core;

import std;

fn find_key(keys: const i64[:], len: i64, k: i64) -> i64 {
    for i in 0..len {
        if keys[i] == k { return i; }
    }
    return -1;
}
