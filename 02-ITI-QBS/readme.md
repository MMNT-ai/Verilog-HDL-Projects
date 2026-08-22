# Bank Queue Management System (ITI-QBS)

A fully verified, synthesizable RTL digital system designed in **Verilog HDL (IEEE 1364-2001)** for intelligent bank branch queue control, occupancy tracking, dynamic waiting-time computation, boundary safety enforcement, and visual reporting across distributed 7-segment displays.

---

## 1. System Specifications & Principles of Operation

The queue controller monitors customer occupancy within a bounded linear buffer of capacity 0 to 7 persons, serviced by 0 to 3 active tellers.

### Waiting Time Formulation & Memory Mapping
Waiting time in minutes is determined as a function of active queue count (`p_count`) and active service tellers (`T`):
* `T`: Active tellers (0 to 3)
* `p_count`: People currently waiting in queue (0 to 7)

To eliminate on-chip divider/multiplier hardware latency and logic slice overhead, the system implements an asynchronous Look-Up Table (LUT) ROM of dimensions `32 x 8 bits` loaded via `$readmemb("../Docs/ROM_DATA.txt", arom)`.
* **Addressing Vector (5-bit):** `Addr[4:0] = {T[1:0], p_count[2:0]}`
* **Data Output Format (8-bit Packed BCD):** `Data[7:0] = {wtime_tens[3:0], wtime_units[3:0]}`

---

## 2. Hierarchical Architecture

The design follows a modular hierarchy isolating input conditioning, sequential control, arithmetic tracking, and display decoding:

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
|    UP_DOWN_CTR.v (Instance: counter)|                         |                                       |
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
Eliminates asynchronous sensor duration anomalies and generates clean single-cycle pulses.
* **Storage Element**: Single-bit D-Flip-Flop (`DFF`) clocked on `posedge clk` with asynchronous active-low reset (`negedge rst`).
* **Logic Expression**: `out = ~in & q`
* **Behavior**: Asserts a single-cycle high pulse upon detecting a falling edge transition (`1 -> 0`) when an optical beam is broken.

### 3.2 System Supervisory FSM (`controller_FSM.v`)
A Mealy-Moore controller ensuring zero-latency boundary clamping.

#### State Definitions:
* **`EMPTY` (`2'b00`)**: Counter equals 0. Downward decrements are blocked; illegal leave events trip alarms.
* **`COUNT` (`2'b01`)**: Queue occupancy is between 1 and 6. Normal bidirectional counting enabled.
* **`FULL` (`2'b10`)**: Counter equals 7. Upward increments are blocked; illegal entry events trip alarms.

#### State Transition & Output Matrix:

| Current State | Condition Vector (`enter`, `leave`, `p_count`) | Next State | `en` | `up_down` | Description |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **EMPTY** | `enter && !leave` | **COUNT** | 1 | 1 | First customer enqueued (0 -> 1) |
| **EMPTY** | `!enter \|\| leave` | **EMPTY** | 0 | 0 | Idle / Stalling / Blocked departure |
| **COUNT** | `(enter && !leave) && (p_count == 3'd6)` | **FULL** | 1 | 1 | Saturation transition (6 -> 7) |
| **COUNT** | `(enter && !leave) && (p_count != 3'd6)` | **COUNT** | 1 | 1 | Queue occupancy increment |
| **COUNT** | `(!enter && leave) && (p_count == 3'd1)` | **EMPTY** | 1 | 0 | Depletion transition (1 -> 0) |
| **COUNT** | `(!enter && leave) && (p_count != 3'd1)` | **COUNT** | 1 | 0 | Queue occupancy decrement |
| **COUNT** | `enter == leave` | **COUNT** | 0 | 0 | Idle / Simultaneous input suppression |
| **FULL** | `leave && !enter` | **COUNT** | 1 | 0 | Recovery transition (7 -> 6) |
| **FULL** | `!leave \|\| enter` | **FULL** | 0 | 0 | Saturated / Blocked arrival |

#### Safety & Fault Flags:
* `empty_flag = ~(p_count[0] | p_count[1] | p_count[2])` (NOR gate)
* `full_flag  = (p_count[0] & p_count[1] & p_count[2])` (AND gate)
* `empty_alarm = empty_flag & leave` (Illegal departure attempt)
* `full_alarm  = full_flag & enter` (Illegal entry attempt)

### 3.3 Synchronous Up/Down Counter (`UP_DOWN_CTR.v`)
* Parameterized register width (`w = 3`).
* Increments when `en = 1` and `up_down = 1`.
* Decrements when `en = 1` and `up_down = 0`.
* Holds value when `en = 0`.

### 3.4 7-Segment Active-High Display Decoder (`seg7_decoder.v`)
Maps 4-bit binary/BCD values (0 to 9) to active-high 7-segment lines `seg[6:0]` corresponding to `[g, f, e, d, c, b, a]`:

| BCD Input (`[3:0]`) | Displayed Digit | Segment Bus (`seg[6:0]`) |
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
| `default` | Blank | `7'b0000000` |

---

## 4. Hardware Interface & Port Mapping

| Signal | Direction | Width | Type | Description |
| :--- | :---: | :---: | :---: | :--- |
| `clk` | Input | 1 | `wire` | Master system clock |
| `rst` | Input | 1 | `wire` | Master asynchronous active-low reset |
| `f_sens` | Input | 1 | `wire` | Front optical sensor (Customer departure) |
| `b_sens` | Input | 1 | `wire` | Back optical sensor (Customer arrival) |
| `T` | Input | 2 | `wire` | Active teller count (0 to 3) |
| `seg_p_count` | Output | 7 | `wire` | 7-Segment output: Current queue occupancy |
| `seg_wtime_u` | Output | 7 | `wire` | 7-Segment output: Waiting time units digit |
| `seg_wtime_t` | Output | 7 | `wire` | 7-Segment output: Waiting time tens digit |
| `empty_flag` | Output | 1 | `wire` | Status flag: Asserted when queue is empty (N = 0) |
| `full_flag` | Output | 1 | `wire` | Status flag: Asserted when queue is full (N = 7) |
| `empty_alarm` | Output | 1 | `wire` | Alarm strobe: Asserted on illegal departure |
| `full_alarm` | Output | 1 | `wire` | Alarm strobe: Asserted on illegal entry |

---

## 5. Verification Plan & Test Scenarios

The testbench (`ITI_BQS_TB.v`) covers the complete functional lifecycle:
1. **Asynchronous Reset Verification**: Confirms queue count and displays initialize to 0.
2. **Underflow Protection**: Verifies `empty_alarm` strobe when departure occurs on an empty queue.
3. **Queue Inflow**: Enqueues 7 customers sequentially to reach maximum capacity.
4. **Overflow Protection**: Verifies `full_alarm` and `full_flag` assertion when arrival occurs on a full queue.
5. **Dynamic Teller Reallocation**: Tests real-time waiting time updates across varying active tellers (`T = 1, 2, 3`).
6. **Queue Draining**: Dequeues all customers until queue returns to empty.

---

## 6. Simulation Guide (ModelSim / QuestaSim)

Execute the following commands in the ModelSim transcript console:

```tcl
# 1. Set directory to RTL
cd RTL

# 2. Initialize work library
if [file exists work] { vdel -all -lib work }
vlib work
vmap work work

# 3. Compile all RTL and Testbench files
vlog *.v ../Testbench/*.v

# 4. Launch simulation
vsim -voptargs=+acc work.ITI_BQS_tb

# 5. Add primary wave signals
delete wave *
add wave /ITI_BQS_tb/clk
add wave /ITI_BQS_tb/rst
add wave /ITI_BQS_tb/b_sens
add wave /ITI_BQS_tb/f_sens
add wave /ITI_BQS_tb/T
add wave /ITI_BQS_tb/dut/pcount
add wave /ITI_BQS_tb/dut/control/state
add wave /ITI_BQS_tb/dut/wtime
add wave /ITI
