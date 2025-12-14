#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${BUILD_DIR:-"$ROOT_DIR/build"}"
JOBS="${JOBS:-8}"
TEMPLATE="${TEMPLATE:-Time Profiler}"

BENCH_BIN="$BUILD_DIR/bin/benchmark"
OUT_DIR="$BUILD_DIR/profiles/time_profiler"

benchmarks=(
  joint_grid
  large_pyramid
  many_pyramids
  rain
  smash
  spinner
  tumbler
  washer
)

cmake -S "$ROOT_DIR" -B "$BUILD_DIR" -DCMAKE_BUILD_TYPE=Release \
  -DBOX2D_SAMPLES=OFF -DBOX2D_BENCHMARKS=ON -DBOX2D_DOCS=OFF -DBOX2D_UNIT_TESTS=OFF
cmake --build "$BUILD_DIR" -j "$JOBS"

if [[ ! -x "$BENCH_BIN" ]]; then
  echo "benchmark binary not found at $BENCH_BIN" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"

echo "Writing traces to: $OUT_DIR"
echo "Template: $TEMPLATE"
echo "Mode: single-threaded only (-t=1, -r=1)"
echo

for i in "${!benchmarks[@]}"; do
  name="${benchmarks[$i]}"
  trace_path="$OUT_DIR/${name}.trace"

  echo "Profiling benchmark $((i + 1))/${#benchmarks[@]}: $name"
  rm -rf "$trace_path"

  # `xctrace record --launch` can hang some unsigned binaries in dyld. Instead, record all processes and
  # run the benchmark normally, then stop the recording once the benchmark exits.
  xcrun xctrace record \
    --no-prompt \
    --template "$TEMPLATE" \
    --output "$trace_path" \
    --all-processes \
    --quiet &
  xctrace_pid=$!
  sleep 1

  stop_xctrace() {
    kill -INT "$xctrace_pid" 2>/dev/null || true
    wait "$xctrace_pid" 2>/dev/null || true
  }

  trap stop_xctrace EXIT INT TERM

  (
    cd "$OUT_DIR"
    "$BENCH_BIN" "-b=$i" "-t=1" "-r=1"
  )

  stop_xctrace
  trap - EXIT INT TERM

  echo "Wrote: $trace_path"
  echo
done

echo "Done."
