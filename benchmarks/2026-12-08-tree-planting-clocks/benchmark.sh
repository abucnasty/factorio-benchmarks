#!/bin/bash
# Run timed session A or B with belt: unclocked reference (5 runs), session saves in random order (10 runs), reference (5 runs).
# Each run is 109,680 ticks (first 73,320 ticks trimmed, leaving one 36,360-tick clock period).
# Set FACTORIO_LAUNCHER to point directly at a Factorio binary instead of launchers/factorio-mimalloc.
set -u
cd "$(dirname "$0")" || exit 1
S="${1:-}"
reference=unclocked-random
case "$S" in
    A) session_saves=("$reference" clocked-random-12060t clocked-spiral-6060t) ;;
    B) session_saves=(clocked-random-12060t clocked-random-11500t clocked-spiral-6060t clocked-spiral-5800t) ;;
    *) echo "usage: benchmark.sh <A|B>" >&2; exit 64 ;;
esac
ticks="109680"
launcher="${FACTORIO_LAUNCHER:-$PWD/launchers/factorio-mimalloc}"

for save in "$reference" "${session_saves[@]}"; do
    [ -f "maps/$save.zip" ] || { echo "benchmark.sh: maps/$save.zip is missing. Nothing was started." >&2; exit 1; }
done

for d in "results-$S" "results-$S"-*; do
    [ -e "$d" ] && { echo "benchmark.sh: $d exists; move it aside first. Nothing was started." >&2; exit 73; }
done

tmp_maps="temp-maps-$$"
mkdir "$tmp_maps" || exit 1
trap 'rm -rf "$tmp_maps"' EXIT

stage() {
    local folder="$tmp_maps/$1" save
    shift
    mkdir "$folder" || return
    for save in "$@"; do
        cp "maps/$save.zip" "$folder/" || return
    done
}

stage ref "$reference" || exit 1
stage "$S" "${session_saves[@]}" || exit 1

part() { # <maps folder> <runs> <output folder> [extra belt options]
    local maps="$1" runs="$2" out="$3"; shift 3
    belt --factorio-path "$launcher" --headless \
        benchmark "$maps" \
        --ticks "$ticks" \
        --runs "$runs" \
        "$@" \
        --template-path ../../scripts/results.md.hbs \
        --pattern "*" \
        --output "$out" \
        --compress \
        --record-cpu \
        --verbose-metrics all
    local status=$?
    if [ "$status" -ne 0 ]; then echo "benchmark.sh: $out: belt exited $status; the session stops" >&2; exit "$status"; fi
    printf 'date %s\nsession %s\nruns %s\nticks %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$S" "$runs" "$ticks" > "$out/COMPLETE"
}

part "$tmp_maps/ref" 5 "results-$S-ref-first"
part "$tmp_maps/$S" 10 "results-$S" --run-order random
part "$tmp_maps/ref" 5 "results-$S-ref-last"
