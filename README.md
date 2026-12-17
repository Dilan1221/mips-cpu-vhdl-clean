# MIPS Processor in VHDL

A modular **32-bit, single-cycle MIPS processor** written in VHDL for educational use. It implements a subset of the classic MIPS instruction set: **R-type `add`, `sub`, `and`, `or`**, plus **`lw`**, **`sw`**, and **`beq`**.

The project was originally developed in **Xilinx ISE**. The repository is intentionally flat: all 14 VHDL files and this README are stored in the root directory. Tool-generated files such as executables, simulation outputs, logs, and `*.xise` files are excluded from the listed repository contents.

## ✨ Features

- 32-bit datapath with separate modules for the ALU, control logic, memories, register file, and PC-related logic.
- Supported instructions: `add`, `sub`, `and`, `or`, `lw`, `sw`, and `beq`.
- 32 × 32-bit register file with two read ports and one write port.
- 64 × 32-bit data memory with synchronous writes and combinational reads.
- 64 × 32-bit instruction ROM.
- ALU control driven by `ALUOp` and the 6-bit `funct` field.
- Sign extension and branch-offset shift logic.
- Two testbenches: `TEST.vhd` and `testbench.vhd`.

## 🗂️ Repository contents

All files are in the repository root; no `src/`, `sim/`, or `tb/` folders are required.

| File | Description |
| --- | --- |
| `ADDER32.vhd` | 32-bit unsigned adder used for `PC + 4` and branch-target calculation. |
| `ALU.vhd` | ALU supporting ADD, SUB, AND, and OR; exposes a `zero` flag. |
| `ALUControl.vhd` | Decodes `ALUOp` and the 6-bit `funct` field into a 3-bit ALU control value. |
| `CONTROL_UNIT.vhd` | Main control unit; generates control signals from the 6-bit opcode. |
| `DATA_MEMORY.vhd` | 64 × 32-bit data memory; synchronous write and combinational read. |
| `FINAL_CPU.vhd` | Top-level processor: entity `MIPS_Processor`, architecture `Structural`. |
| `InstructionMemory.vhd` | 64 × 32-bit instruction ROM. |
| `MUX_2t01.vhd` | 2-to-1 multiplexer; parameterized width with a default of 32. |
| `PROGRAM_COUNTER.vhd` | Rising-edge-clocked program-counter register. |
| `REG_FILE.vhd` | 32 × 32-bit register file with two read ports and one write port. |
| `ShiftLeft2.vhd` | Left shift by two for branch-offset calculation. |
| `SignExtend.vhd` | 16-to-32-bit sign extension. |
| `TEST.vhd` | Testbench entity `TopCPU_tb`; basic instruction sequence. See the naming caveat below. |
| `testbench.vhd` | Testbench entity `tb_MIPS_All`; structural datapath simulation. |
| `README.md` | Project documentation. |

## 🧩 Architecture overview

The design follows a classic single-cycle MIPS datapath. The diagram below is conceptual rather than a pin-level schematic.

```text
PC -> Instruction Memory -> instruction fields
                              |-> Main Control / ALU Control
                              |-> Register File -> ALU
                                                   |-> Data Memory
                                                   |-> Write-back mux
Data Memory ---------------------------------------> Write-back mux
Write-back mux -> Register File

PC + 4 / branch target -> PC selection -> PC
```

Branch selection uses the branch control signal and the ALU `zero` flag. The data-memory result or ALU result is selected for register write-back.

### Main control (`CONTROL_UNIT.vhd`)

| Opcode | Instruction | RegDst | ALUSrc | MemtoReg | RegWrite | MemRead | MemWrite | Branch | ALUOp |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `000000` | R-type | 1 | 0 | 0 | 1 | 0 | 0 | 0 | `10` |
| `100011` | LW | 0 | 1 | 1 | 1 | 1 | 0 | 0 | `00` |
| `101011` | SW | X | 1 | X | 0 | 0 | 1 | 0 | `00` |
| `000100` | BEQ | X | 0 | X | 0 | 0 | 0 | 1 | `01` |
| Others | — | 0 | 0 | 0 | 0 | 0 | 0 | 0 | `00` |

`X` denotes don't-care values in the supplied control description. They are not required for SW or BEQ behavior; use explicit `0` values if simulation warnings are undesirable and the signals are confirmed to be unused for those instructions.

### ALU control (`ALUControl.vhd`)

| ALUOp | Funct | ALU_Ctrl_Out | Operation |
| --- | --- | --- | --- |
| `00` | — | `010` | ADD for LW/SW |
| `01` | — | `110` | SUB for BEQ |
| `10` | `100000` | `010` | ADD |
| `10` | `100010` | `110` | SUB |
| `10` | `100100` | `000` | AND |
| `10` | `100101` | `001` | OR |
| `10` | Others | `010` | ADD default |

### Top-level entity (`FINAL_CPU.vhd`)

- Entity: `MIPS_Processor`
- Architecture: `Structural`

| Port | Direction | Width | Purpose |
| --- | --- | --- | --- |
| `clk` | in | 1 | System clock |
| `reset` | in | 1 | Declared reset input; currently not connected to components |
| `OUT_PC` | out | 32 | Current program counter |
| `OUT_Instruction` | out | 32 | Fetched instruction word |
| `OUT_ALU_Result` | out | 32 | ALU result |
| `OUT_ReadData1` | out | 32 | Register-file read port 1 |
| `OUT_ReadData2` | out | 32 | Register-file read port 2 |
| `OUT_Mux_ALUSrc` | out | 32 | ALU second operand after the ALUSrc mux |
| `OUT_Mux_RegDst` | out | 5 | Write-register index after the RegDst mux |
| `OUT_Mux_MemToReg` | out | 32 | Write-back data after the MemtoReg mux |
| `OUT_Adder_PC4` | out | 32 | `PC + 4` |
| `OUT_Zero` | out | 1 | ALU zero flag |

## ▶️ Simulation

The original environment is **Xilinx ISE / ISim**. The commands below are examples based on the listed files; no simulation output is included in the repository contents.

### Option 1 — Xilinx ISE / ISim

1. Open Xilinx ISE and create a new project. Choose an FPGA target or a simulation-only project as appropriate.
2. Add the 14 `.vhd` files from the repository root.
3. Select `MIPS_Processor` in `FINAL_CPU.vhd` for synthesis.
4. For simulation, select `tb_MIPS_All` in `testbench.vhd`. Use `TopCPU_tb` in `TEST.vhd` only after resolving the `TopCPU` naming mismatch described below.
5. Run **Behavioral Simulation** with ISim.

### Option 2 — GHDL (Linux/macOS)

Analyze dependencies before the top-level and testbench:

```bash
ghdl -a ADDER32.vhd ALU.vhd ALUControl.vhd CONTROL_UNIT.vhd \
        DATA_MEMORY.vhd InstructionMemory.vhd MUX_2t01.vhd \
        PROGRAM_COUNTER.vhd REG_FILE.vhd ShiftLeft2.vhd SignExtend.vhd \
        FINAL_CPU.vhd testbench.vhd

ghdl -e tb_MIPS_All
ghdl -r tb_MIPS_All --wave=waves.ghw
```

If your GHDL installation requires an explicit VHDL standard, add the matching flag consistently, for example `--std=93c` or `--std=08`. Keep generated simulation files out of version control.

For `TEST.vhd`, first align its `TopCPU` reference with `MIPS_Processor` and check the port mapping. Then analyze and run it separately:

```bash
ghdl -a TEST.vhd
ghdl -e TopCPU_tb
ghdl -r TopCPU_tb
```

### Option 3 — ModelSim / QuestaSim

Compile the dependency modules first, followed by `FINAL_CPU.vhd` and the selected testbench. In the simulator, run:

```tcl
vsim tb_MIPS_All
```

Use `vsim TopCPU_tb` only after resolving the `TopCPU` mismatch in `TEST.vhd`.

## 🧪 Testbenches

### `TEST.vhd` — `TopCPU_tb`

The supplied description lists three sequential instructions, each held for 20 ns, with a 10 ns clock period.

| # | Binary instruction | Decoded instruction |
| --- | --- | --- |
| 1 | `000000 01001 01010 01000 00000 100000` | `add $t0, $t1, $t2` |
| 2 | `000000 01001 01010 01000 00000 100010` | `sub $t0, $t1, $t2` |
| 3 | `000000 01001 01010 01000 00000 100100` | `and $t0, $t1, $t2` |

The destination field `01000` is register 8 (`$t0`). If `$t2` was intended as the destination, the binary field would need to be `01010` instead.

### `testbench.vhd` — `tb_MIPS_All`

The supplied description lists a structural datapath testbench that instantiates `PC`, `ControlUnit`, `RegisterFile`, `SignExtend`, `ALUControl`, `ALU`, and `DataMem`.

| # | Instruction | Description |
| --- | --- | --- |
| 1 | `add $1, $2, $3` | R-type ADD, funct `100000` |
| 2 | `lw $1, 4($2)` | Load word |
| 3 | `beq $1, $1, +2` | Branch if equal; offset is in words |

Each instruction is held for 20 ns; the clock toggles every 5 ns.

## ⚠️ Known limitations

- **`TEST.vhd` naming mismatch:** it references `TopCPU`, while the supplied top-level entity is `MIPS_Processor`. Align the testbench entity/component name and port mapping before running it.
- **Unconnected reset:** `MIPS_Processor` declares `reset`, but it is not wired to the components. The project relies on VHDL initialization values at startup; reset behavior should not be assumed.
- **Don't-care signals:** SW and BEQ use `X` for some control outputs. These are don't-cares, but they can produce simulation warnings.
- **Word-aligned addressing:** addresses are interpreted as byte addresses; `addr(7 downto 2)` selects one of 64 words. The low two address bits are not used, so accesses are expected to be word-aligned.
- **Instruction ROM initialization:** the supplied notes say the ROM is initialized to zeros. Edit the `mem` initialization in `InstructionMemory.vhd` to load a real program.

## 🚧 Possible extensions

- Add instructions such as `j`, `jal`, `jr`, `bne`, `slt`, and `sltu`.
- Wire a synchronous reset through the processor and its stateful components.
- Extend the design to a five-stage pipeline.
- Add hazard detection and forwarding.
- Increase memory sizes or add a program loader.
- Add self-checking assertions and repeatable simulation tests.

## 📜 License / usage notice

This project is provided as-is for educational purposes. You are free to use, modify, and redistribute it.

## Author

Dilan Jamini — B.Sc. Student in Computer Engineering, University of Kurdistan  
Contact: [dilan.1021.dilan@gmail.com](mailto:dilan.1021.dilan@gmail.com)
