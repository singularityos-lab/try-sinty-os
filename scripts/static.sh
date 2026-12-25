#!/bin/sh
# Builds try-sinty-os as one static file, which runs on every distribution.
# The compiler has no static link mode, so this emits C and links it with the
# runtime sources of the SDK and the native sources of the locked packages in
# an Alpine container: a static program of glibc loads the libraries of the
# system it runs on to look up names, and crashes where they differ.
#
# usage: static.sh [OUTPUT]
set -eu
output=$(realpath -m "${1:-try-sinty-os}")
mkdir -p "$(dirname "$output")"
cd "$(dirname "$0")/../try-sinty-os"
compiler=$(command -v "${FOUNDATIONC:-foundationc}")
sdk=${FOUNDATION_SDK_ROOT:-$(dirname "$(dirname "$(readlink -f "$compiler")")")}
cache=${FOUNDATION_PACKAGE_CACHE:-${FOUNDATION_HOME:-$HOME/.cache/foundation}/store}
engine=${CONTAINER_ENGINE:-podman}
work=$(mktemp -d "$(dirname "$output")/static.XXXXXX")
trap 'rm -rf "$work"' EXIT

"$compiler" emit-c . -o "$work/program.c"
cp -r "$sdk/runtime" "$work/runtime"
rm -f "$work"/runtime/src/*_windows*.c "$work"/runtime/src/*core_print*.c "$work"/runtime/src/*wamr*.c
for digest in $(sed -n 's/^package [^ ]* [^ ]* sha256:\([0-9a-f]*\) registry .*/\1/p' foundation.lock); do
    package=$cache/sha256/$digest
    sources=$(sed -n 's/^native_source \([^ ]*\).*/\1/p' "$package/foundation.package")
    [ -n "$sources" ] || continue
    mkdir -p "$work/native/$digest"
    cp -r "$package/native" "$work/native/$digest/"
    for source in $sources; do
        echo "native/$digest/$source" >> "$work/sources"
    done
done
# The TLS code of the SDK frees an empty address list, which musl does not
# allow.
cat > "$work/addresses.c" <<'SOURCE'
#include <netdb.h>
void __real_freeaddrinfo(struct addrinfo *list);
void __wrap_freeaddrinfo(struct addrinfo *list) { if (list) __real_freeaddrinfo(list); }
SOURCE
cat > "$work/link.sh" <<'LINK'
set -eu
apk add --quiet gcc musl-dev linux-headers openssl-dev openssl-libs-static zlib-static zstd-static
cd /work
gcc -O2 -flto=auto -static -D_GNU_SOURCE -Iruntime/include -Iruntime/src program.c addresses.c \
    runtime/src/*.c $(cat sources) -Wl,--wrap=freeaddrinfo -Wl,-z,stack-size=8388608 -o program -lssl -lcrypto -lz -lzstd -lpthread -lm -ldl
strip program
LINK
"$engine" run --rm -v "$work:/work" docker.io/library/alpine:3.22 sh /work/link.sh
mv "$work/program" "$output"
