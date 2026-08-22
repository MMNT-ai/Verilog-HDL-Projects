# Bank Queue Management System (ITI-QBS) — Comprehensive Digital Hardware Documentation

A fully verified, synthesizable RTL digital system designed in **Verilog HDL (IEEE 1364-2001)** for intelligent bank branch queue control, occupancy management, dynamic waiting-time computation, boundary safety enforcement, and visual reporting across distributed 7-segment displays.

---

## 1. System Specifications & Mathematical Model

The queue controller monitors customer occupancy within a bounded linear buffer $0 \le N \le 7$ serviced by dynamic active counter tellers $0 \le T \le 3$.

### 1.1 Waiting Time Formulation & Memory Mapping
Waiting time ($W_t$) in minutes is determined as a non-linear transfer function dependent on active queue capacity and parallel service lines:
$$W_t = f(T, N) \quad \text{where } T \in \{0, 1, 2, 3\}, \; N \in \{0, 1, \dots, 7\}$$

To eliminate on-chip division/multiplication hardware latency and logic slice overhead, the system implements an asynchronous Look-Up Table (LUT) ROM of dimensions $32 \times 8 \text{ bits}$ loaded via `$readmemb("../Docs/ROM_DATA.txt", arom)`.
* **Addressing Vector (5-bit):** $\text{Addr}[4:0] = \{T[1:0], p\_count[2:0]\}$
* **Data Output Format (8-bit Packed BCD):** $\text{Data}[7:0] = \{W_{t,\text{tens}}[3:0], W_{t,\text{units}}[3:0]\}$

---

## 2. Hierarchical Hardware Architecture

The design follows a strictly partitioned modular hierarchy isolating input pulse conditioning, sequential control, arithmetic tracking, and display driving.

```
                                  =========================================
                                  |         Top-Level: ITI_BQS.v          |
                                  =========================================
                                                      |
    +-------------------------------------------------+-------------------------------------------------+
    |                                                 |                                                 |
    v                                                 v                                                 v
+------------------------+                        +------------------------+                        +------------------------+
|   EDGE_DETECT (Back)   |                        |  EDGE_DETECT (Front)   |                        |    Wait_ROM (LUT)      |
|  Instance: back_sensor |                        | Instance: front_sensor |                        |   Instance: ROM        |
+------------------------+                        +------------------------+                        +------------------------+
    |                                                 |                                                 |
    | enter (pulse)                                   | leave (pulse)                                   | wtime[7:0] (Packed BCD)
    v                                                 v                                                 |
================================================================================                        |
|                               controller_FSM.v (Instance: control)           |                        |
================================================================================                        |
    |                                                                                                   |
    +-----------------------------+-----------------------------+                                       |
    | en                          | up_down                     |                                       |
    v                             v                             |                                       |
+------------------------------------+                          |                                       |
|    UP_DOWN_CTR.v (Instance: counter)|                          |                                       |
+------------------------------------+                          |                                       |
    |                                                           |                                       |
    | pcount[2:0]                                               |                                       |
    +-----------------------------------------------------------+                                       |
    |                                                                                                   |
    v                                                                                                   v
+-------------------------+                                                 +-------------------------+ +-------------------------+
|    seg7_decoder.v       |                                                 |    seg7_decoder.v       | |    seg7_decoder.v       |
| (Queue Occupancy Bus)   |                                                 | (Wait Time Tens Digit)  | | (Wait Time Units Digit) |
+-------------------------+                                                 +-------------------------+ +-------------------------+
```

---

## 3. Sub-Module Micro-Architecture

### 3.1 Edge Detector (`EDGE_DETECTOR.v`)
Eliminates asynchronous button bounce and optical beam duration anomalies.
* **Storage Element**: Single-bit D-Flip-Flop (`DFF`) clocked on `posedge clk` with asynchronous reset (`negedge rst`).
* **Combinational Detection Circuit**:
  $$\text{out} = \overline{\text{in}} \cdot q_{\text{prev}}$$
* **Behavior**: Asserts a single-cycle high strobe ($T_{\text{pulse}} = 1\,T_{\text{clk}}$) upon recognizing an optical beam obstruction transition ($1 \to 0$).

### 3.2 System Supervisory FSM (`controller_FSM.v`)
A Mealy-Moore hybrid controller ensuring zero-latency boundary clamping.

#### State Space Definition:
* **`EMPTY` (`2'b00`)**: Counter equals $0$. Downward decrements are blocked; illegal leave events trip alarms.
* **`COUNT` (`2'b01`)**: Queue occupancy lies strictly within $[1, 6]$. Bidirectional counting enabled.
* **`FULL` (`2'b10`)**: Counter equals $7$. Upward increments are blocked; illegal entry events trip alarms.

#### State Transition & Output Matrix:

| Current State | Condition Vector (`enter`, `leave`, `p_count`) | Next State | `en` | `up_down` | State Transition Description |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **`EMPTY`** | `enter && !leave` | `COUNT` | `1'b1` | `1'b1` | First customer enqueued ($0 \to 1$) |
| **`EMPTY`** | `!enter \|\| leave` | `EMPTY` | `1'b0` | `1'b0` | Idle / Stalling / Blocked departure |
| **`COUNT`** | `(enter && !leave) && (p_count == 3'd6)` | `FULL` | `1'b1` | `1'b1` | Saturation transition ($6 \to 7$) |
| **`COUNT`** | `(enter && !leave) && (p_count != 3'd6)` | `COUNT` | `1'b1` | `1'b1` | Synchronous occupancy increment |
| **`COUNT`** | `(!enter && leave) && (p_count == 3'd1)` | `EMPTY` | `1'b1` | `1'b0` | Depletion transition ($1 \to 0$) |
| **`COUNT`** | `(!enter && leave) && (p_count != 3'd1)` | `COUNT` | `1'b1` | `1'b0` | Synchronous occupancy decrement |
| **`COUNT`** | `(enter == leave)` | `COUNT` | `1'b0` | `1'b0` | Idle / Simultaneous input suppression |
| **`FULL`** | `leave && !enter` | `COUNT` | `1'b1` | `1'b0` | Counter recovery transition ($7 \to 6$) |
| **`FULL`** | `!leave \|\| enter` | `FULL` | `1'b0` | `1'b0` | Full capacity / Blocked arrival |

#### Safety & Fault Logic:
* **`empty_flag`**: $\overline{p\_count[0]} \cdot \overline{p\_count[1]} \cdot \overline{p\_count[2]}$ (NOR implementation)
* **`full_flag`**: $p\_count[0] \cdot p\_count[1] \cdot p\_count[2]$ (AND implementation)
* **`empty_alarm`**: $\text{empty\_flag} \cdot \text{leave}$ (Asynchronous invalid departure strobe)
* **`full_alarm`**: $\text{full\_flag} \cdot \text{enter}$ (Asynchronous invalid arrival strobe)

### 3.3 Synchronous Up/Down Counter (`UP_DOWN_CTR.v`)
* Parameterized register width ($W = 3$).
* Operates on synchronous load enable:
  $$p\_count_{n+1} = \begin{cases} p\_count_n + 1 & \text{if } en = 1 \land up\_down = 1 \\ p\_count_n - 1 & \text{if } en = 1 \land up\_down = 0 \\ p\_count_n & \text{if } en = 0 \end{cases}$$

### 3.4 7-Segment Active-High Display Decoder (`seg7_decoder.v`)
Maps 4-bit binary/BCD values ($0 \text{ to } 9$) to 7-segment lines `seg[6:0]` corresponding to segment configuration `[g, f, e, d, c, b, a]`:

| BCD Input (`[3:0]`) | Displayed Character | Segment Bus (`seg[6:0]`) |
| :---: | :---: | :---: |
| `4'b0000` | **0** | `7'b1111110` |
| `4'b0001` | **1** | `7'b0110000` |
| `4'b0010` | **2** | `7'b1101101` |
| `4'b0011` | **3** | `7'b1111001` |
| `4'b0100` | **4** | `7'b0110011` |
| `4'b0101` | **5** | `7'b1011011` |
| `4'b0110` | **6** | `7'b1011111` |
| `4'b0111` | **7** | `7'b1110000` |
| `4'b1000` | **8** | `7'b1111111` |
| `4'b1001` | **9** | `7'b1111011` |
| `Default` | Blank / Error | `7'b0000000` |

---

## 4. Hardware Pinout & Interface Mapping

| Signal | Direction | Width | Electrical / Physical Function |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1 | Master Synchronous Clock (e.g., 50 MHz FPGA Oscillator) |
| `rst` | Input | 1 | Master Asynchronous Hardware Reset (Active-Low) |
| `f_sens` | Input | 1 | Front Optical Sensor (Falling-Edge Active Departure) |
| `b_sens` | Input | 1 | Back Optical Sensor (Falling-Edge Active Arrival) |
| `T[1:0]` | Input | 2 | Parallel Active Service Desks / Tellers ($0 \le T \le 3$) |
| `seg_p_count[6:0]` | Output | 7 | 7-Segment Display Bus — Current Occupancy |
| `seg_wtime_u[6:0]` | Output | 7 | 7-Segment Display Bus — Waiting Time Units Digit |
| `seg_wtime_t[6:0]` | Output | 7 | 7-Segment Display Bus — Waiting Time Tens Digit |
| `empty_flag` | Output | 1 | Status Flag Indicator — High when queue is empty ($N=0$) |
| `full_flag` | Output | 1 | Status Flag Indicator — High when queue is saturated ($N=7$) |
| `empty_alarm` | Output | 1 | Safety Strobe — Asserted on illegal departure request |
| `full_alarm` | Output | 1 | Safety Strobe — Asserted on illegal arrival request |

---

## 5. Verification Plan & Testbench Suite

The verification environment (`ITI_BQS_TB.v`) validates the DUT across all nominal, edge, and illegal corner cases.

```
       RESET             UNDERFLOW TEST         QUEUE INFLOW (0 -> 7)        OVERFLOW TEST       TELLER RECONFIGURATION     QUEUE DRAINING (7 -> 0)
+-----------------+  +--------------------+  +-------------------------+  +------------------+  +------------------------+  +-------------------------+
| Assert rst = 0  |->| Pulse f_sens while |->| Apply 7 pulses to b_sens|->| Pulse b_sens at  |->| Dynamically alter      |->| Apply 7 pulses to f_sens|
| Verify all = 0  |  | queue is 0. Check  |  | Verify counter reaches  |  | queue = 7. Check |  | T (1 -> 3 -> 2).       |  | Verify counter drains   |
| Deassert rst    |  | empty_alarm strobe |  | 7 and full_flag asserts |  | full_alarm strobe|  | Check BCD ROM updates  |  | to 0 and empty_flag set |
+-----------------+  +--------------------+  +-------------------------+  +------------------+  +------------------------+  +-------------------------+
```

---

## 6. Execution Guide (ModelSim / QuestaSim)

Run the automated compilation and simulation script in the ModelSim terminal:

```tcl
# 1. Set terminal working directory
cd RTL

# 2. Re-create work library
if [file exists work] { vdel -all -lib work }
vlib work
vmap work work

# 3. Compile all design units and testbench
vlog 7SEG_DEC.v EDGE_DETECTOR.v Wait_ROM.v UP_DOWN_CTR.v controller_FSM.v ITI_BQS.v ../Testbench/ITI_BQS_TB.v

# 4. Initialize simulation environment
vsim -voptargs=+acc work.ITI_BQS_tb

# 5. Add monitored waveforms
delete wave *
add wave /ITI_BQS_tb/clk
add wave /ITI_BQS_tb/rst
add wave /ITI_BQS_tb/b_sens
add wave /ITI_BQS_tb/f_sens
add wave /ITI_BQS_tb/T
add wave /ITI_BQS_tb/dut/pcount
add wave /ITI_BQS_tb/dut/control/state
add wave /ITI_BQS_tb/dut/wtime
add wave /ITI_BQS_tb/empty_alarm
add wave /ITI_BQS_tb/full_alarm
add wave /ITI_BQS_tb/empty_flag
add wave /ITI_BQS_tb/full_flag

# 6. Execute complete verification
run -all
```

---

## 7. Directory Structure

```text
02-ITI-QBS/
├── Docs/
│   └── ROM_DATA.txt         # Precomputed BCD wait-time lookup memory file
├── RTL/
│   ├── 7SEG_DEC.v           # Pure combinational 7-segment decoder
│   ├── controller_FSM.v     # State controller and boundary supervisor
│   ├── EDGE_DETECTOR.v      # Single-cycle pulse conditioning circuit
│   ├── ITI_BQS.v            # Structural top-level interconnection module
│   ├── UP_DOWN_CTR.v        # Synchronous 3-bit binary up/down counter
│   └── Wait_ROM.v           # Asynchronous BCD wait-time lookup ROM
├── Testbench/
│   └── ITI_BQS_TB.v         # Multi-scenario verification testbench
└── README.md                # System documentation
```