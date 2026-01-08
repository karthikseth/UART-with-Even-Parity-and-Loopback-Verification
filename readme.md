# UART with Even Parity & Loopback Verification

## Project Overview
This project implements a robust **SystemVerilog** UART (Universal Asynchronous Receiver-Transmitter) featuring **Even Parity** for error detection. The design includes a complete transmitter (TX) and receiver (RX) pair, verified through a self-checking loopback testbench in **Xilinx Vivado**.

## Key Features
* **Protocol:** 8-N-1 with Even Parity (1 Start bit, 8 Data bits, 1 Parity bit, 1 Stop bit).
* **Baud Rate Control:** Parametrized `CLKS_PER_BIT` for easy adaptation to different clock frequencies (Default: 115200 baud @ 100MHz).
* **Error Detection:** Real-time parity checking logic to ensure data integrity across the serial line.
* **Self-Checking TB:** Testbench automatically compares transmitted vs. received data and monitors the `parity_error` flag.

## Hardware Debugging Experience
*Note: This design was informed by physical layer debugging on sensor integration projects.*
* **Voltage Stability:** Addressed potential brownouts by designing for stable power delivery (simulating decoupling capacitor effects).
* **Signal Integrity:** Logic levels tuned to prevent "floating" states, mimicking the resolution of bus contention/pull-up resistor issues in hardware.

## Verification
The design was verified using behavioral simulation in Vivado. To capture the full 11-bit frame at 115200 baud, the simulation must run for at least **250µs**.

### How to Run in Vivado
1.  Add `uart_tx.sv` and `uart_rx.sv` as **Design Sources**.
2.  Add `tb_uart_top.sv` as a **Simulation Source**.
3.  Set the simulation run time to **250us**.
4.  Run **Behavioral Simulation** and monitor the Tcl Console for `[TEST] PASS` logs.

