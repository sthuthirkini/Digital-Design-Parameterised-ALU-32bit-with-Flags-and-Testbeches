# Parameterized 32-Bit ALU with NZCV Flags

## Overview

This project implements a parameterized Arithmetic Logic Unit (ALU) using SystemVerilog. The ALU supports arithmetic and bitwise logical operations using a shared adder/subtractor datapath.

The design also generates four status flags: Negative (N), Zero (Z), Carry (C), and Overflow (V).

The default configuration is 32-bit. Functional verification has been performed using two testbenches with 10 test cases each.

## Features

- Parameterized data width (default: 32 bits).
- Addition and subtraction using a shared adder/subtractor.
- Bitwise AND and OR operations.
- Conditional inversion of operand B for subtraction.
- NZCV status flag generation.
- Self-checking verification using SystemVerilog.
- External binary test vectors loaded using `$readmemb`.

## ALU Operations

The 2-bit `ALUControl` signal selects the operation.

| ALUControl | Operation | Description |
|---|---|---|
| 00 | ADD | A + B |
| 01 | SUB | A - B |
| 10 | AND | Bitwise AND |
| 11 | OR | Bitwise OR |

## Datapath Design

A shared adder is used for both addition and subtraction.

For addition:

`A + B`

For subtraction, the two's complement method is used:

`A + (~B) + 1`

The `ALUControl[0]` bit controls conditional inversion of operand B and the carry-in to the adder.

The intermediate sum is one bit wider than the operands to retain the carry-out.

## Status Flags

The ALU generates four status flags in the following order:

`{N, Z, C, V}`

| Flag | Meaning |
|---|---|
| N | Negative: MSB of the result |
| Z | Zero: Set when the result is zero |
| C | Carry: Carry-out for arithmetic operations; for subtraction, 1 indicates no borrow |
| V | Overflow: Indicates signed arithmetic overflow |

For logical operations, Carry and Overflow are set to zero.

## Repository Structure

| File | Description |
|---|---|
| `alu32bit.sv` | Parameterized ALU RTL design |
| `alu32bit_sc_tb.sv` | Directed self-checking testbench |
| `alu32bit_tv_tb.sv` | Clocked test-vector testbench |
| `alu32bit.tv` | External binary test-vector file |
| `alu32bit_tv_waveform.gtkw` | Saved GTKWave signal layout |
| `.gitignore` | Excludes generated simulation files |

## Verification

Two verification approaches are used.

### 1. Directed Self-Checking Testbench

`alu32bit_sc_tb.sv` applies predefined test cases and compares the actual result and status flags against expected values.

It uses case inequality (`!==`) to detect mismatches, including unknown values.

### 2. File-Based Testbench

`alu32bit_tv_tb.sv` reads binary test vectors from `alu32bit.tv` using `$readmemb`.

Each 102-bit vector contains:

`{a, b, ALUControl, expected_result, expected_flags}`

The testbench applies inputs on the positive clock edge and checks outputs on the negative clock edge.

### Test Coverage

The test cases cover:

- Normal addition and subtraction.
- Unsigned carry generation.
- Subtraction borrow.
- Signed addition overflow.
- Signed subtraction overflow.
- Bitwise AND and OR.
- Zero-result conditions.

### Verification Results

| Testbench | Tests | Passed | Failed |
|---|---:|---:|---:|
| Self-checking | 10 | 10 | 0 |
| File-based | 10 | 10 | 0 |

**Result: All 20 test executions passed.**

Verification was performed using the default 32-bit configuration.

## Simulation Instructions

### Tools

- SystemVerilog
- Icarus Verilog (`iverilog`)
- VVP simulation runtime
- GTKWave (optional, for waveform inspection)

### Run the Self-Checking Testbench

Compile:

```bash
iverilog -g2012 -s alu32bit_sc_tb -o alu_sc alu32bit.sv alu32bit_sc_tb.sv
```

Run:

```bash
vvp alu_sc
```

### Run the File-Based Testbench

Compile:

```bash
iverilog -g2012 -s alu32bit_tv_tb -o alu_tv alu32bit.sv alu32bit_tv_tb.sv
```

Run:

```bash
vvp alu_tv
```

### View Waveforms

After running a simulation, open its generated waveform file:

```bash
gtkwave alu32bit_tv_waveform.vcd
```

The waveform files are generated locally and excluded from version control.

## Author

Sthuthi R Kini

B.Tech – Electronics and Communication Engineering