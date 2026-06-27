# Mini RISC Processor

A custom 32-bit RISC processor designed in Verilog and implemented on an FPGA (Xilinx). The processor features a custom ISA with support for R-type and I-type instructions, a 16-register bank, a simple ALU, BRAM-based instruction/data memory, and a control FSM.

## Project Structure

```
mini-risc-processor/
├── source_files/
│   └── new/                    # Verilog RTL source files
│       ├── top.v               # Top-level FPGA wrapper (buttons, LEDs, debouncing)
│       ├── top_all_inst.v      # Full processor integration with FSM and PC
│       ├── risc_processor.v    # Memory-access processor variant (load/store)
│       ├── control_path.v      # Control path (load/store decode)
│       ├── simple_alu.v        # 32-bit ALU (arithmetic, logic, shift, Hamming)
│       ├── register_bank.v     # 16 × 32-bit register file
│       ├── register_op.v       # Register operation module
│       ├── register_op_all_inst.v
│       ├── jump_and_all.v      # Branch/jump execution
│       ├── add_or_sub.v        # Adder/subtractor unit
│       ├── fulladder.v         # 1-bit full adder
│       ├── ripple_4.v          # 4-bit ripple carry adder
│       ├── logic_unit.v        # Bitwise logic operations
│       ├── shifter.v           # Barrel shifter
│       ├── clk_div.v           # Clock divider
│       ├── bram_ip_wrapper.v   # BRAM data memory wrapper
│       └── bram_ip_rom_wrapper.v # BRAM instruction ROM wrapper
├── sim_files/
│   ├── tb_top_module.v         # Testbench for the top-level module
│   └── tb_prog_1.v             # Testbench for a sample program
├── coe_files/                  # BRAM initialization files (.coe)
│   ├── booth_instr.coe         # Booth's algorithm — instruction memory
│   ├── booth_data1.coe         # Booth's algorithm — data memory (operand 1)
│   ├── booth_data2.coe         # Booth's algorithm — data memory (operand 2)
│   ├── hamming_instr.coe       # Hamming weight program — instruction memory
│   └── ham_data.coe            # Hamming weight program — data memory
├── constraints_files/
│   └── ports.xdc               # Xilinx constraints (pin assignments for Basys3/Nexys)
└── RISC_Processor_Report.pdf   # Full design report
```

## Architecture Overview

| Feature | Details |
|---|---|
| Word width | 32-bit |
| Register file | 16 general-purpose registers (R0–R15), 32-bit each |
| Instruction memory | BRAM-based ROM (1024 words, initialized via `.coe`) |
| Data memory | BRAM-based RAM (1024 words, initialized via `.coe`) |
| Instruction types | R-type (register-register), I-type (immediate) |
| ALU operations | Add, subtract, AND, OR, XOR, shifts, LUI, Hamming weight |
| Branch support | Unconditional, negative, positive, zero conditions |
| Special instructions | HALT (opcode 48) |
| Clock | Configurable clock divider for slow execution |
| FPGA I/O | 16 switches (input), 16 LEDs (output), 2 buttons (reset/execute) |

## ISA Summary

### R-type Instructions (opcode = `000000`)
The function field `[5:3]` selects the operation group:
- `000` — Arithmetic (add/sub via `func[2:0]`)
- `001` — Logic (AND, OR, XOR via `func[2:0]`)
- `010` — Shift
- `011` — Hamming weight (popcount)

### I-type Instructions
The opcode field `[5:3]` selects the operation group (same encoding as R-type but using an immediate operand). Opcode `011xx` encodes LUI (Load Upper Immediate).

### Memory Instructions
| Opcode | Instruction |
|---|---|
| 32 | LOAD |
| 33 | STORE |

### Branch Instructions (opcodes 40–43)
| Opcode bits `[27:26]` | Condition |
|---|---|
| `00` | Unconditional |
| `01` | Branch if negative (rs1 < 0) |
| `10` | Branch if positive (rs1 > 0) |
| `11` | Branch if zero (rs1 == 0) |

### Special
| Opcode | Instruction |
|---|---|
| 48 | HALT |

## Sample Programs

Two sample programs are provided as `.coe` initialization files:

- **Booth's Algorithm** — Multiplies two signed integers using Booth's multiplication algorithm.
- **Hamming Weight** — Counts the number of set bits (popcount) in a 32-bit value.

## Simulation

Testbenches are located in `sim_files/`:
- `tb_top_module.v` — Tests the full top-level module.
- `tb_prog_1.v` — Runs and verifies a sample program.

Simulate using Xilinx Vivado or any Verilog simulator (e.g., ModelSim, Icarus Verilog).

## FPGA Implementation

1. Open Xilinx Vivado and create a new project.
2. Add all `.v` files from `source_files/new/` as design sources.
3. Add the testbenches from `sim_files/` as simulation sources.
4. Add `constraints_files/ports.xdc` as the constraints file.
5. Configure the BRAM IP blocks and load the appropriate `.coe` files from `coe_files/`.
6. Run synthesis, implementation, and generate the bitstream.
7. Program the FPGA.

### FPGA Controls
| Control | Function |
|---|---|
| BTNU (reset button) | Reset the processor |
| BTNC (execute button) | Step / trigger execution |
| SW[15:0] | Input switches |
| LD[15:0] | Output LEDs (lower/upper 16 bits of result register, selectable) |
