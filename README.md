# Verilog-HDL-Projects

Digital Logic Design and RTL projects implemented in Verilog HDL.

## Projects

- **[02-ITI-QBS — Bank Queue Management System](02-ITI-QBS/)** — a fully verified, synthesizable RTL system for bank branch queue control: occupancy management, dynamic waiting-time computation via a LUT ROM, boundary safety enforcement, and 7-segment display reporting. See its [readme](02-ITI-QBS/readme.md) for the full documentation.

## Related

- **[MC6809-Processor-Verilog](https://github.com/MMNT-ai/MC6809-Processor-Verilog)** — a multi-cycle Motorola MC6809 CPU core in Verilog-2001, in its own repository.

## Problem
Bank branches need a hardware controller that tracks how many customers are waiting, estimates the waiting time from the number of active tellers, and never lets the queue count overflow or underflow — without a processor or software in the loop.
## Solution
The Bank Queue Management System (ITI-QBS) is a synthesizable Verilog-2001 RTL design: edge detectors turn enter/leave sensor pulses into single-cycle events, a control FSM drives an up/down occupancy counter (0–7 customers, 0–3 tellers), and a 32×8 LUT ROM maps {tellers, queue count} directly to a packed-BCD waiting time, avoiding divider/multiplier hardware. Results are reported on 7-segment displays.
## Technologies
Verilog HDL (IEEE 1364-2001), RTL design, finite-state machines, LUT ROM ($readmemb), BCD encoding, 7-segment display decoding, ModelSim simulation.
## How to run
Open the 02-ITI-QBS/ folder, compile the Verilog sources in ModelSim (or any Verilog-2001 simulator) together with the testbench, making sure Docs/ROM_DATA.txt is reachable at the relative path used by $readmemb, then run the simulation and watch the occupancy count, waiting time, and 7-segment outputs. Full module-by-module documentation is in 02-ITI-QBS/readme.md.
## Result
A fully verified, synthesizable queue controller with boundary safety enforcement (the count saturates instead of wrapping), dynamic waiting-time computation with zero arithmetic latency, and distributed 7-segment reporting.

---
## Mohamed Mostafa Nasr
Electronics & Communications Engineering student working across Analog IC Design, Verilog/RTL, DSP, Embedded/IoT, and AI.
- GitHub: [github.com/MMNT-ai](https://github.com/MMNT-ai)
- LinkedIn: [linkedin.com/in/mohamed-mostafa-0b732234a](https://www.linkedin.com/in/mohamed-mostafa-0b732234a)
