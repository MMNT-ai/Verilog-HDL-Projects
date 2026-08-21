# 60-Second Cascaded BCD Counter with 7-Segment Display

A synchronous 2-digit digital counter implemented in Verilog HDL. The design counts from `00` to `59` seconds, automatically rolling over to `00`, and decodes the counts to dual 7-segment displays.

---

### 📌 Key Features
* **Modular RTL Architecture:** Structured into dedicated sub-modules for units, tens, and display decoders.
* **Synchronous Enable Logic:** Implements combinational carry-out signaling to prevent multi-cycle delay issues.
* **Self-Checking Testbench:** Automated verification with dynamic reference modeling and zero-error validation.

---

### 🏗️ Block Diagram

```text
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

### 📁 File Organization

* **`RTL/`**
  * `BCD_CTR.v`: Mod-10 synchronous counter (0–9) with immediate carry generation.
  * `ZERO_TO_5_CTR.v`: Mod-6 synchronous counter (0–5).
  * `7SEG_DEC.v`: BCD-to-7-segment decoder.
  * `SECONDS_CTR.v`: Top-level structural integration module.
* **`Testbench/`**
  * `SECOND_CTR_tb.v`: Self-checking testbench module.
* **`Docs/`**
  * `waveform_simulation.png`: ModelSim waveform capture.

---

### 🧪 Simulation & Results

The module functionality was validated using **ModelSim**:

```text
==================================================
>> SUCCESS: DONE WITH NO ERRORS <<
==================================================
```

#### Simulation Waveform:
![ModelSim Waveform](Docs/waveform_simulation.png)

---

### 🛠️ Toolchain
* **HDL:** Verilog-2001
* **Simulation:** ModelSim - Intel FPGA Starter Edition
* **Target Hardware:** Intel Cyclone IV / V FPGAs
