# SiliconLite – 5-Stage Pipelined RISC-V CPU

## Project Overview

SiliconLite is a 5-stage pipelined RISC-V processor implemented in SystemVerilog.

## Pipeline Stages

- Instruction Fetch (IF)
- Instruction Decode (ID)
- Execute (EX)
- Memory Access (MEM)
- Write Back (WB)

## Implemented Features

- ALU operations
- Register file
- Data forwarding
- Load-use hazard detection
- Stall and bubble insertion
- Load/store operations
- Branch instructions
- Pipeline flushing
- Hazard handling

## Verification

- Full CPU functional test: PASS
- Load/store and hazard test: PASS
- Branch and pipeline flush test: PASS
- Hazard unit test: PASS
- Stall/bubble test: PASS
- Randomized instruction test: PASS
- Instruction coverage: 100%

## Synthesis

- Tool: Yosys 0.33
- Clean flattened synthesis: 429 cells
- Wires: 323
- Wire bits: 3496
- Structural check: 0 problems

## Timing

Technology-dependent timing was not characterized because no target standard-cell library or STA/OpenROAD environment was available.

Critical-path candidate: Forwarding MUX -> ALU -> zero detection -> branch decision -> PC update

## Final Status

Functional verification: PASS
Randomized verification: PASS
Instruction coverage: 100%
Structural synthesis: PASS
Clean flattened synthesis: 429 cells

## Project Repository

GitHub:
https://github.com/Swaraaa303/SiliconLite-RISC-V-CPU

## Submission Contents

- PPT — Project presentation
- REPORT — Major project report
- SOURCE_CODE — SystemVerilog RTL
- VERIFICATION — Directed and randomized testbenches
- SYNTHESIS — Synthesis results and logs

## Verification Status

- Functional verification: PASS
- Randomized verification: PASS
- Instruction coverage: 100%
- Structural synthesis check: 0 problems
- Clean flattened synthesis: 429 cells
