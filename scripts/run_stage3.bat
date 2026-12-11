
@echo off
rem Stage 3 - Extended Parallel Experiments (Windows)
rem Usage: scripts\run_stage3.bat "Your Name"
rem Output: results\stage3\<Your_Name>.csv

setlocal EnableExtensions
cd /d "%~dp0.."

set "MEMBER=%~1"
if "%MEMBER%"=="" set /p "MEMBER=Your name in English: "
if "%MEMBER%"=="" (
    echo Error: a name is required.
    goto :fail
)

if "%RUNS%"=="" set "RUNS=10"
if "%THREADS%"=="" set "THREADS=1 2 4 8"

set "VERSIONS=race critical atomic reduction"
set "SEED=42"
set "DEG=3"

rem ---- Compiler ----
where g++ >nul 2>nul
if errorlevel 1 (
    echo Error: g++ not found on the PATH.
    goto :fail
)
set "CXX=g++"

rem ---- CPU model ----
set "CPU="
for /f "usebackq delims=" %%i in (`powershell -NoProfile -Command "(Get-CimInstance Win32_Processor | Select-Object -First 1).Name.Trim()"`) do set "CPU=%%i"
if not defined CPU set "CPU=unknown"

rem ---- Output file ----
set "SAFE_NAME=%MEMBER: =_%"
if not exist results\stage3 mkdir results\stage3
set "OUT=results\stage3\%SAFE_NAME%.csv"

if exist "%OUT%" (
    echo Error: output file already exists: %OUT%
    echo Rename or move the existing file before running again.
    goto :fail
)

echo Stage 3 - Extended Experiments
echo Member  : %MEMBER%
echo CPU     : %CPU% (%NUMBER_OF_PROCESSORS% logical CPUs)
echo Threads : %THREADS%
echo Runs    : %RUNS%
echo Output  : %OUT%

rem ---- Compilation ----
echo Compiling with %CXX% -O2 -fopenmp ...

%CXX% -std=c++17 -O2 -fopenmp -Isrc src\main.cpp src\generator.cpp src\trace.cpp src\parallel_trace.cpp src\parallel_sync.cpp -o food_trace_stage3.exe

if errorlevel 1 (
    echo Error: compilation failed.
    goto :fail
)

rem ---- Stage 3 graph sizes ----
call :workload 10000 1000   || goto :fail
call :workload 50000 1000   || goto :fail
call :workload 100000 1000  || goto :fail
call :workload 500000 1000  || goto :fail
call :workload 1000000 1000 || goto :fail
call :workload 2000000 1000 || goto :fail

rem ---- Additional workload from Assignment 2 ----
call :workload 100000 10000 || goto :fail

echo.
echo Done. Stage 3 results saved to %OUT%
exit /b 0

:workload
echo.
echo Running workload: %1 nodes, %2 reported batches

call :run %1 %2 seq 1 || exit /b 1

for %%V in (%VERSIONS%) do (
    for %%T in (%THREADS%) do (
        call :run %1 %2 %%V %%T || exit /b 1
    )
)
exit /b 0

:run
food_trace_stage3.exe --nodes %1 --reported %2 --seed %SEED% --deg %DEG% --runs %RUNS% --version %3 --threads %4 --member "%MEMBER%" --cpu "%CPU%" --out "%OUT%"
exit /b %errorlevel%

:fail
exit /b 1
