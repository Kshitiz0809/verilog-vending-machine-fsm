# Week 3 — Vending Machine Controller

A finite state machine that collects coins and dispenses an item once the
total reaches the item price, returning change if overpaid.

## Files
- `vending_machine.v` — the FSM module
- `vending_machine_tb.v` — self-checking testbench

## How it works
- Coin inputs `nickel_in` (5c), `dime_in` (10c), `quarter_in` (25c) are
  one-cycle pulses (insert one coin per cycle).
- The state register holds the amount collected so far, in cents — this
  makes the state diagram easy to draw: `S0 -> S5 -> S10 -> ... -> S25 -> (dispense) -> S0`.
- `PRICE` (default 30 cents) is a module parameter — change it to model a
  different item price.
- When the running total reaches or exceeds `PRICE`:
  - `dispense` pulses high for one clock cycle
  - `change_cents` reports any overpayment
  - the state returns to `S0` (idle)

## Interface

| Signal         | Dir | Description                        |
|----------------|-----|--------------------------------------|
| `clk`          | in  | Clock                                |
| `rst_n`        | in  | Active-low synchronous reset         |
| `nickel_in`    | in  | 5-cent coin pulse                    |
| `dime_in`      | in  | 10-cent coin pulse                   |
| `quarter_in`   | in  | 25-cent coin pulse                   |
| `dispense`     | out | High for 1 cycle when item releases  |
| `change_cents` | out | Change owed, valid alongside `dispense` |

## Simulate (Icarus Verilog)

```bash
iverilog -o sim.out vending_machine.v vending_machine_tb.v
vvp sim.out
```

Open `vending_machine_tb.vcd` in GTKWave to inspect waveforms.

## Ideas to extend
- Add a `cancel` input that refunds the running total as change.
- Support multiple item slots/prices selected by an input.
- Draw the state transition diagram before/after coding to compare.
