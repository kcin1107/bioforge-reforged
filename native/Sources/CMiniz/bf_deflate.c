#include "bf_deflate.h"
#include "miniz.h"

void *bf_deflate_raw(const void *src, size_t len, size_t *out_len) {
    int flags = (int)tdefl_create_comp_flags_from_zip_params(9, -MZ_DEFAULT_WINDOW_BITS, MZ_DEFAULT_STRATEGY);      // negative window bits: no zlib header
    return tdefl_compress_mem_to_heap(src, len, out_len, flags);
}

long long bf_inflate_raw(const void *src, size_t len, void *dst, size_t cap) {
    size_t n = tinfl_decompress_mem_to_mem(dst, cap, src, len, 0);      // no TINFL_FLAG_PARSE_ZLIB_HEADER: raw
    return n == TINFL_DECOMPRESS_MEM_TO_MEM_FAILED ? -1 : (long long)n;
}

void bf_free(void *p) { mz_free(p); }
