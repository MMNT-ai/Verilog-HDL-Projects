# 60-Second Cascaded BCD Counter with 7-Segment Display

A synchronous 2-digit digital counter implemented in Verilog HDL. The design counts from `00` to `59` seconds, automatically rolling over to `00`, and decodes the counts to dual 7-segment displays (Common Cathode).

---

## 📌 Features
* **Modular Hierarchical RTL:** Separated units counter, tens counter, and display decoders.
* **Synchronous Enable / Carry Logic:** Uses combinational carry generation to prevent transition clock-delays.
* **Self-Checking Testbench:** Automated reference model verification displaying clear success/error statuses.

---

## 🏗️ Block Diagram

                 +-------------------------------------------------+
                 |                   Seconds_CTR                   |
                 |                                                 |
clk ------------>|--------+-----------------------+                |
rst ------------>|---+----+------------------+----+                |
                 |   |    |                  |    |                |
                 |   v    v                  v    v                |
                 | +------------+  en_out  +---------------+       |
                 | |  BCD_CTR   |--------->| ZERO_TO_5_CTR |       |
                 | |  (0 to 9)  |          |   (0 to 5)    |       |
                 | +------------+          +---------------+       |
                 |      | units_ctr               | tens_ctr       |
                 |      v                         v                |
                 | +-------------+          +-------------+        |
                 | |  seg7_dec   |          |  seg7_dec   |        |
                 | +-------------+          +-------------+        |
                 |      |                         |                |
                 +------|-------------------------|----------------+
                        v                         v
                   units[6:0]                 tens[6:0]
```

---

## 📁 File Organization

* `rtl/`
  * `BCD_CTR.v` : Mod-10 synchronous counter with immediate carry output.
  * `ZERO_TO_5_CTR.v` : Mod-6 synchronous counter.
  * `seg7_decoder.v` : BCD-to-7-segment decoder (Common Cathode).
  * `Seconds_CTR.v` : Top-level module integrating all sub-blocks.
* `sim/`
  * `Seconds_CTR_tb.v` : Self-checking testbench.
* `docs/`
  * `waveform.png` : ModelSim waveform capture.

---

## 🧪 Simulation & Results

Verified using **Mentor Graphics ModelSim**. The self-checking testbench verifies all state transitions and outputs:

```text
==================================================
>> SUCCESS: DONE WITH NO ERRORS <<
==================================================

Waveform Snapshot:
🛠️ Tools
HDL: Verilog-2001

Simulation: ModelSim - Intel FPGA Starter Edition

Synthesis Target: Intel Quartus Prime / Cyclone IV & V FPGAs

