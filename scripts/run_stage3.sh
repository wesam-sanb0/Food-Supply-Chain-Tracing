
#!/usr/bin/env bash
# Stage 3 - Extended Parallel Experiments (Mac / Linux)
# Usage: bash scripts/run_stage3.sh "Your Name"
# Output: results/stage3/<Your_Name>.csv
#
# Mac requirement: brew install libomp

set -euo pipefail
cd "$(dirname "$0")/.."

MEMBER="${1:-}"
if [ -z "$MEMBER" ]; then
    read -r -p "Your name in English: " MEMBER
fi
[ -z "$MEMBER" ] && { echo "Error: a name is required."; exit 1; }

RUNS="${RUNS:-10}"
THREADS="${THREADS:-1 2 4 8}"
VERSIONS="race critical atomic reduction"
SEED=42
DEG=3

# ---- Compiler + OpenMP flags ----
CXX="${CXX:-}"
OMP_FLAGS=()

case "$(uname -s)" in
    Darwin)
        CXX="${CXX:-clang++}"
        if ! command -v brew >/dev/null 2>&1 || ! brew --prefix libomp >/dev/null 2>&1; then
            echo "Error: OpenMP (libomp) not found. Run: brew install libomp"
            exit 1
        fi
        OMP="$(brew --prefix libomp)"
        OMP_FLAGS=(-Xpreprocessor -fopenmp -I"$OMP/include" -L"$OMP/lib" -lomp)
        ;;
    *)
        if [ -z "$CXX" ]; then
            for c in g++ clang++ c++; do
                if command -v "$c" >/dev/null 2>&1; then
                    CXX="$c"
                    break
                fi
            done
        fi
        OMP_FLAGS=(-fopenmp)
        ;;
esac

if [ -z "$CXX" ]; then
    echo "Error: no C++ compiler found. Linux: install g++."
    exit 1
fi

# ---- CPU model and logical CPUs ----
CPU="unknown"
LOGICAL="?"

case "$(uname -s)" in
    Darwin)
        CPU="$(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo unknown)"
        LOGICAL="$(sysctl -n hw.logicalcpu 2>/dev/null || echo '?')"
        ;;
    Linux)
        CPU="$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2 | sed 's/^ *//' || true)"
        if [ -z "$CPU" ] && command -v lscpu >/dev/null 2>&1; then
            CPU="$(lscpu | grep -m1 'Model name' | cut -d: -f2 | sed 's/^ *//' || true)"
        fi
        [ -z "$CPU" ] && CPU="unknown"
        LOGICAL="$(nproc 2>/dev/null || echo '?')"
        ;;
esac

# ---- Output file ----
SAFE_NAME="$(printf '%s' "$MEMBER" | tr -c 'A-Za-z0-9_-' '_')"
mkdir -p results/stage3
OUT="results/stage3/${SAFE_NAME}.csv"

if [ -e "$OUT" ]; then
    echo "Error: output file already exists: $OUT"
    echo "Rename or move the existing file before running again."
    exit 1
fi

echo "Stage 3 - Extended Experiments"
echo "Member  : $MEMBER"
echo "CPU     : $CPU ($LOGICAL logical CPUs)"
echo "Threads : $THREADS"
echo "Runs    : $RUNS"
echo "Output  : $OUT"

# ---- Compilation ----
echo "Compiling with $CXX -O2 ${OMP_FLAGS[*]} ..."

"$CXX" -std=c++17 -O2 -Isrc src/main.cpp src/generator.cpp src/trace.cpp \
       src/parallel_trace.cpp src/parallel_sync.cpp "${OMP_FLAGS[@]}" \
       -o food_trace_stage3

run() {
    ./food_trace_stage3 --nodes "$1" --reported "$2" \
        --seed "$SEED" --deg "$DEG" --runs "$RUNS" \
        --version "$3" --threads "$4" \
        --member "$MEMBER" --cpu "$CPU" --out "$OUT"
}

# ---- Stage 3 workloads ----
for W in \
    "10000 1000" \
    "50000 1000" \
    "100000 1000" \
    "500000 1000" \
    "1000000 1000" \
    "2000000 1000" \
    "100000 10000"
do
    set -- $W

    echo
    echo "Running workload: $1 nodes, $2 reported batches"

    run "$1" "$2" seq 1

    for V in $VERSIONS; do
        for T in $THREADS; do
            run "$1" "$2" "$V" "$T"
        done
    done
done

echo
echo "Done. Stage 3 results saved to $OUT"
