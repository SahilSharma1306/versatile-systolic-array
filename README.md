# VERSA Core — Reconfigurable Systolic Array in Verilog

A Verilog RTL implementation of the **VERSA** (Versatile and Efficient Reconfigurable Systolic Array) architecture, supporting both dense and sparse matrix computation modes.

## Architecture

| Module | File | Description |
|---|---|---|
| **PE** | `pe.v` | Processing Element — 32-bit MAC unit with weight-stationary dataflow |
| **Subarray** | `subarray.v` | 2×4 systolic array built from PE instances using `generate` |
| **IPB** | `ipb.v` | Inter-subarray Partial-sum Buffer with mode-selectable bypass |
| **VERSA Core** | `versa_core.v` | Top-level core: two subarrays joined through IPB buffers |
| **Testbench** | `versa_core_sim.v` | Simulation testbench demonstrating sparse-mode execution |

## Dataflow

```
Activations ──►  [Subarray Top (2×4 PEs)]
                        │
                   psum ▼
                  [IPB Buffers ×4]
                   mode ── 0: accumulate (dense)
                         ── 1: zero-out   (sparse)
                        │
                   psum ▼
                 [Subarray Bot (2×4 PEs)] ──► Output
```

## Modes

- **Dense mode** (`mode_select = 0`): Partial sums flow from the top subarray through the IPB into the bottom subarray for full 4×4 accumulation.
- **Sparse mode** (`mode_select = 1`): IPB zeroes partial sums, allowing both subarrays to operate independently on separate workloads.

## Running the Testbench

Use any Verilog simulator (Icarus Verilog, ModelSim, Vivado, etc.):

```bash
# Icarus Verilog example
iverilog -o versa_sim pe.v ipb.v subarray.v versa_core.v versa_core_sim.v
vvp versa_sim
```

## Reference

Based on the VERSA architecture described in the paper *"VERSA: A Versatile and Efficient Reconfigurable Systolic Array"* (Electronics, 2023).

## License

MIT
