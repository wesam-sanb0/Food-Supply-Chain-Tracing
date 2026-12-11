
# Food Supply Chain Tracing

**Parallel Computing Project — ARTI 503**

Imam Abdulrahman Bin Faisal University  
College of Computer Science and Information Technology  
Group 3 — Section 9FS02

**Instructor:** Dr. Rabab Alkhalifa

## Project Overview

This project uses Breadth-First Search (BFS) to trace upstream suppliers associated with reported food batches and identify shared suppliers within a food supply chain network.

The project investigates how parallel computing and OpenMP synchronization techniques improve performance while maintaining correctness.

## Team Members

- Wesam Kamal Senbo
- Loloah Abdullah Alaqeel
- Lama Ibrahim Alzahrani
- Lama Abdulgeni Almohsin
- Lama Salem Aseeri
- Reemas Marwan Alshraim
- Nouf Abdulsalam Alsalloum
- Noor Ribhi Almahuzi
- Jory Turki Altwijry
- Mariyyah Naaser Lajami
- Jori Khalid Alkhanferi

## Project Stages

| Stage | Description |
|---|---|
| Assignment 1 | Sequential BFS implementation, testing, and benchmarking |
| Assignment 2 | OpenMP parallelization, synchronization, and performance evaluation |
| Stage 3 | Extended scalability experiments, cross-platform benchmarking, and cloud cost comparison |

## Project Structure

```text
Food-Supply-Chain-Tracing/
├── src/
│   ├── generator.cpp
│   ├── generator.h
│   ├── trace.cpp
│   ├── trace.h
│   ├── parallel_trace.cpp
│   ├── parallel_trace.h
│   ├── parallel_sync.cpp
│   ├── main.cpp
│   └── timer.h
├── scripts/
│   ├── run_all.bat
│   ├── run_all.sh
│   ├── run_parallel.bat
│   ├── run_parallel.sh
│   ├── run_stage3.bat
│   └── run_stage3.sh
├── tests/
│   ├── test_trace.cpp
│   ├── test_role4.cpp
│   ├── test_parallel_sync.cpp
│   ├── phase_check.cpp
│   ├── role4_test_results.txt
│   ├── role4_additional_test_results.txt
│   └── evidence/
├── results/
│   ├── parallel/
│   └── stage3/
└── README.md
```

## Requirements

- C++17-compatible compiler
- Windows, macOS, or Linux
- GCC with OpenMP support for parallel execution
- Apple Clang with `libomp` or an equivalent OpenMP-compatible compiler on macOS

For macOS, install `libomp` if required:

```bash
brew install libomp
```

---

## Assignment 1 — Sequential BFS

### Implementation

- Synthetic food supply chain graph generation.
- Reverse graph construction.
- Sequential BFS for upstream supplier tracing.
- Shared supplier identification and counting.
- Correctness testing and performance benchmarking.

### Benchmark Configurations

| Nodes | Reported Batches |
|---:|---:|
| 10,000 | 1,000 |
| 100,000 | 1,000 |
| 500,000 | 1,000 |
| 1,000,000 | 1,000 |
| 100,000 | 100 |
| 100,000 | 10,000 |

### How to Run

Run from the repository root.

**Windows:**

```powershell
.\scripts\run_all.bat "Your Name"
```

**macOS / Linux:**

```bash
bash scripts/run_all.sh "Your Name"
```

### Results

- All eight main correctness tests passed.
- Additional Role 4 correctness test passed.
- Six benchmark workloads with ten timed runs each.
- Sequential execution established as the reference for parallel implementations.

Benchmark results: [`results/`](results/)

Test results: [`tests/`](tests/)

---

## Assignment 2 — OpenMP Parallelization

### Implementation

The sequential BFS implementation was extended using OpenMP with four parallel implementation variants.

| Version | Description |
|---|---|
| Sequential | Original BFS reference |
| Race | Unsynchronized shared counter updates |
| Critical | OpenMP critical sections |
| Atomic | OpenMP atomic operations |
| Reduction | Private per-thread counters and merging |

### Benchmark Configurations

| Nodes | Reported Batches |
|---:|---:|
| 100,000 | 1,000 |
| 1,000,000 | 1,000 |
| 100,000 | 10,000 |

Parallel thread counts: **1, 2, 4, and 8**.

Each configuration uses one warm-up and ten timed runs.

### How to Run

**Windows:**

```powershell
.\scripts\run_parallel.bat "Your Name"
```

**macOS / Linux:**

```bash
bash scripts/run_parallel.sh "Your Name"
```

### Results

- Parallel synchronization tests: 8/8 passed.
- Additional smoke tests: 16/16 passed.
- Critical, Atomic, and Reduction matched the sequential reference in the completed correctness tests.
- Race conditions were demonstrated through unsynchronized execution.
- ThreadSanitizer investigation was inconclusive.
- Execution time, speedup, efficiency, and synchronization overhead were evaluated.

Benchmark results: [`results/parallel/`](results/parallel/)

Test results: [`tests/`](tests/)

---

## Stage 3 — Extended Experimental Evaluation

### Implementation

Stage 3 extends the previous experiments without modifying the existing sequential and parallel algorithms.

- Additional graph sizes.
- Extended scalability testing.
- Cross-platform and CPU architecture comparison.
- Local and Azure VM performance comparison.
- Cloud computing cost evaluation.

### Benchmark Configurations

| Nodes | Reported Batches |
|---:|---:|
| 10,000 | 1,000 |
| 50,000 | 1,000 |
| 100,000 | 1,000 |
| 500,000 | 1,000 |
| 1,000,000 | 1,000 |
| 2,000,000 | 1,000 |
| 100,000 | 10,000 |

### Experimental Settings

| Parameter | Value |
|---|---|
| Workloads | 7 |
| Implementations | Sequential, Race, Critical, Atomic, Reduction |
| Sequential Threads | 1 |
| Parallel Threads | 1, 2, 4, 8 |
| Warm-Up Runs | 1 |
| Timed Runs | 10 per configuration |
| Random Seed | 42 |
| Average In-Degree | 3 |
| Compiler Optimization | `-O2` |
| Expected Timed Results | 1,190 per device |

### Experimental Platforms

- Intel x86-64
- AMD x86-64
- Apple ARM64
- Microsoft Azure VM

### How to Run

Switch to the Stage 3 branch:

```bash
git fetch origin
git switch stage-3
```

**Windows:**

```powershell
.\scripts\run_stage3.bat "Your Name"
```

**macOS / Linux:**

```bash
bash scripts/run_stage3.sh "Your Name"
```

The scripts automatically compile the project and execute all benchmark configurations.

### Results

The extended experiments evaluate:

- Execution time.
- Speedup and parallel efficiency.
- Graph-size scalability.
- Synchronization overhead.
- Correctness across workloads.
- Cross-platform performance.
- Cloud execution costs.

Benchmark results: [`results/stage3/`](results/stage3/)

**Status:** Extended benchmark collection and comparative analysis are in progress.

---

## Benchmark Output

Benchmark results are stored as CSV files containing graph configurations, processor information, execution times, and checksums.

Parallel benchmark files also include implementation versions, thread counts, and correctness indicators.

All experiments use the sequential implementation as the correctness reference.

## Project Deliverables

- Sequential and parallel implementations.
- Correctness tests and benchmark scripts.
- Experimental results and performance analysis.
- Literature review.
- Project poster and video.
- Final project report.

## Repository Branches

| Branch | Purpose |
|---|---|
| `main` | Main project repository |
| `assignment-2` | OpenMP parallel implementation |
| `stage-3` | Extended experimental evaluation |

---

**Imam Abdulrahman Bin Faisal University — CCSIT**  
**Academic Year 2026–2027**
