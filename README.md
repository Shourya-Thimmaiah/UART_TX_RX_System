# UART Transmitter and Receiver using SystemVerilog

## Project overview
A parameterised UART transmitter and receiver implemented in SystemVerilog and integrated in a loopback design. The transmitter output is connected directly to the receiver input in the top-level module.

## UART configuration
- Frame format: 8 data bits, no parity, 1 stop bit (8N1)
- Data order: least-significant bit (LSB) first
- Default clock frequency: 100 MHz
- Default baud rate: 9600

## Source files
- `uart_tx.sv` — UART transmitter
- `uart_rx.sv` — UART receiver
- `uart_top.sv` — synthesizable top-level module connecting TX and RX
- `uart_loopback_tb.sv` — loopback simulation testbench

## Simulation and verification
The loopback testbench reports five passing test cases:
- `01000001` (ASCII `A`)
- `10101010`
- `00000000`
- `11111111`
- `11001100`

The simulation console reports that all five loopback tests completed successfully.

## Synthesis
The Vivado utilisation report for `uart_top` shows:

| Resource | Utilisation |
|---|---:|
| Slice LUTs | 68 |
| Slice Registers | 67 |
| Bonded IOBs | 24 |
| BUFGCTRL | 1 |

Target FPGA family: AMD/Xilinx Artix-7 (device shown in the Vivado project: `xc7a35tcpq236-1`).

## Timing note
A timing summary was generated, but no user-specified timing constraints were applied. Therefore, timing closure has not been verified.

## Tools
- SystemVerilog
- AMD Vivado 2026.2
- Vivado Simulator (XSim)

## Future improvements
- Add optional parity generation and checking.
- Add framing and parity error reporting.
- Verify communication on physical FPGA hardware.
- Test communication between two independent UART devices.

## Project status
Simulation and synthesis completed. Physical FPGA testing is not documented in this repository.
