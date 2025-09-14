
# 8×8 Systolic Array Matrix Multiplier (SystemVerilog)

This project implements an **8×8 systolic array accelerator** for matrix multiplication in **SystemVerilog**.  
It demonstrates parallel multiply-accumulate operations using a grid of **Processing Elements (PEs)**, a fundamental building block for modern ML/AI hardware such as Google TPUs and GPU tensor cores.

## 🚀 Features
- Fully implemented **8×8 systolic array** architecture.
- Modular components:
  - `processing_element.sv` → Multiply-accumulate unit.
  - `a_feed.sv` and `b_feed.sv` → Dataflow modules to stream matrices into the array.
  - `systolic_array.sv` → Core systolic array implementation.
  - `top_systolic.sv` → Top-level integration.
- **Five dedicated testbenches** to verify individual modules and top-level behavior.
- Generates `.vcd` waveforms for debugging and visualization.
- Designed for easy parameterization and scalability.

---

## 📂 Repository Structure
src/
├── a_feed.sv # Streams rows of matrix A
├── b_feed.sv # Streams columns of matrix B
├── processing_element.sv # Core PE: multiply + accumulate
├── systolic_array.sv # 8×8 systolic array grid
└── top_systolic.sv # Top-level wrapper

tb/
├── tb_a_feed.sv # Testbench for a_feed
├── tb_b_feed.sv # Testbench for b_feed
├── tb_pe.sv # Testbench for single PE
├── tb_systolic_array.sv # Testbench for systolic array
└── tb_top_systolic.sv # End-to-end testbench

## 🛠️ Tools & Requirements
- **Icarus Verilog** (for simulation)  
  Install: `sudo apt-get install iverilog`
- **GTKWave** (for waveform viewing)  
  Install: `sudo apt-get install gtkwave`
- Alternatively: **Verilator** for high-performance simulation.

---

## 🔧 Build & Run

### 1. Compile
```bash
# Example: test top_systolic
iverilog -g2012 -o top_systolic.vvp src/*.sv tb/tb_top_systolic.sv
2. Run simulation
bash

vvp top_systolic.vvp
3. Open waveform
bash

gtkwave tb_top_systolic.vcd
