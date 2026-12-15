# 🚦 Traffic-Light Controller with Programmable Mod-N Counter

A synchronous, two-way intersection **Traffic-Light Controller** designed in synthesizable Verilog HDL. This project pairs a **6-state Moore Finite State Machine (FSM)** with a parameterized **Mod-N Counter** to enforce exact Green, Yellow, and All-Red safety buffer durations.

---

## 📐 System Architecture
* **Programmable Mod-N Counter (`mod_n_counter.v`):** Counts clock cycles from `0` to `N-1` based on the active traffic phase and outputs a single-cycle `timer_done` pulse upon rollover.
* **Moore FSM Controller (`traffic_light_controller.v`):** Transitions between traffic states strictly on `timer_done` and drives glitch-free `{Red, Yellow, Green}` outputs for both Main Street and Side Street.
* **Fail-Safe Reset:** Asserting active-low `rst_n` immediately forces the intersection into an **All-Red** state (`S2_ALL_RED_1`) to prevent conflicting green signals.

---

## 📊 State Transition & Timing Table
Assuming a `1 Hz` system tick clock:

| State Name | Encoding | Main Light (`R Y G`) | Side Light (`R Y G`) | Modulus ($N$) | Duration | Next State |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`S0_MAIN_GREEN`** | `3'b000` | `001` (Green) | `100` (Red) | `10` | 10s | `S1_MAIN_YELLOW` |
| **`S1_MAIN_YELLOW`** | `3'b001` | `010` (Yellow) | `100` (Red) | `3` | 3s | `S2_ALL_RED_1` |
