// Raw DEFLATE (RFC 1951, no zlib header) for the High-Resolution Art packs off Apple platforms, where Foundation has no compression:
// the same format as Apple's COMPRESSION_ZLIB and Python's zlib with wbits -15. miniz 3.1.2 (MIT, vendored unmodified) does the work.
#pragma once
#include <stddef.h>

/// `src` compressed at level 9; the result (`*out_len` bytes) is freed with bf_free. NULL on failure.
void *bf_deflate_raw(const void *src, size_t len, size_t *out_len);

/// `src` inflated into `dst`; the number of bytes written, or -1 when it isn't valid raw DEFLATE or doesn't fit in `cap`.
long long bf_inflate_raw(const void *src, size_t len, void *dst, size_t cap);

void bf_free(void *p);
