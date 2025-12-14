# Box2D (local) agent notes

## Build prerequisites
- CMake >= 3.22
- C/C++ toolchain (macOS: Xcode CLT / AppleClang)

## Unit tests
Box2D unit tests are a C executable built by CMake as target `test`.

Build (Release, tests only):
```sh
rm -rf build-test
cmake -S . -B build-test -DCMAKE_BUILD_TYPE=Release \
  -DBOX2D_SAMPLES=OFF -DBOX2D_BENCHMARKS=OFF -DBOX2D_DOCS=OFF -DBOX2D_UNIT_TESTS=ON
cmake --build build-test -j 8
```

Run:
```sh
./build-test/bin/test
```

## Benchmarks
Benchmarks are built by CMake as target `benchmark`.

Build (Release, benchmark only):
```sh
rm -rf build-bench
cmake -S . -B build-bench -DCMAKE_BUILD_TYPE=Release \
  -DBOX2D_SAMPLES=OFF -DBOX2D_BENCHMARKS=ON -DBOX2D_DOCS=OFF -DBOX2D_UNIT_TESTS=OFF
cmake --build build-bench -j 8
```

Run:
```sh
./build-bench/bin/benchmark
```

## Profiling (macOS / Instruments Time Profiler)
If Xcode is installed, `xctrace` can record Instruments traces from the CLI.

Single-threaded, one trace per benchmark (writes into `build/`):
```sh
./perf/profile_benchmarks_time_profiler.sh
```

Open a trace:
```sh
open build/profiles/time_profiler/joint_grid.trace
```
