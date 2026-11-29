# Interview Round — SystemVerilog Packet Generator

> **Interviewer:** "You're joining a verification team. Before we hand you the real testbench, build a small packet generator. Use only classes, constructors, enums, dynamic arrays and constrained randomization. No inheritance, no queues, no tasks, no UVM. Keep it clean, because I will ask you about every line afterwards."

**Time:** 45–60 minutes
**Deliverable:** one file, `09_packet_generator.sv`, that compiles and runs with `xrun 09_packet_generator.sv`.
**Allowed:** only the concepts used in Labs 01–08.

---

## Part A — Warm-up (2 minutes)

1. Write a class `raw_frame` with **no constructor**. It has:
   - `addr`: 4-bit
   - `data`: 8-bit
   - `print()`: displays both values
2. In the testbench, create **two** `raw_frame` objects, give them the **same** `addr` and `data`, and print both.
3. In a comment, answer: *"Looking only at the log, can you tell which object printed which line? Why or why not?"*

---

## Part B — The main problem

### B1. Types
Create two enums with `typedef`:

| Type name | Values |
|-----------|--------|
| `size_mode_t` | `ANY, TINY, SMALL, LARGE, JUMBO` |
| `fmt_t` | `HEX, DEC, BIN` |

### B2. Class `packet`: properties

| Property | Type | Random? | Access |
|----------|------|---------|--------|
| `name` | `string` | no | **must not be writable from outside the class** |
| `mode` | `size_mode_t` | yes | public |
| `addr` | 4-bit | yes | public |
| `length` | 4-bit | yes | public |
| `payload` | dynamic array of bytes | yes (size **and** contents) | **hidden** |
| `pad` | dynamic array of bytes | **no** | public |

### B3. Constructor
- It takes `name` as an argument, with a **default value of `"pkt"`**.
- Store the argument in the hidden property. The argument and the property **must both be called `name`**.

### B4. Rules: every one of these must hold on **every** `randomize()` call
| # | Rule |
|---|------|
| R1 | `length` is never 0. |
| R2 | The number of `payload` elements always equals `length`. |
| R3 | `addr` is never `0` or `15` (reserved addresses). |
| R4 | `addr` values **1–7 together** come up about **75%** of the time, and **8–14 together** about **25%**. Choose the `dist` operator carefully. |
| R5 | `mode` is weighted: `ANY`=1, `TINY`=2, `SMALL`=3, `LARGE`=3, `JUMBO`=1 (each value gets its own weight). |
| R6 | The length depends on the mode: `ANY` gives 1–15, `TINY` gives exactly 1, `SMALL` gives 2–5, `LARGE` gives 6–14, and `JUMBO` gives exactly 15. |

### B5. After randomization
- `pad` is **not** random. After every **successful** randomization, size `pad` to `15 - length` and fill each byte with a random value from **1 to 255** (never 0).
- This must happen automatically. The testbench must **not** call any extra function to build `pad`.

### B6. `print()`
- `print()` takes one argument of type `fmt_t` with a **default of `HEX`**.
- It prints:
  - the name in `[ ]`
  - `mode`
  - `addr` and `length` in the chosen format (`HEX` / `DEC` / `BIN`)
  - every payload byte with its index
  - the size of `pad`

### B7. Testbench: run every scenario below in order

| Step | What to do | What must happen |
|------|-----------|------------------|
| T1 | Declare an **array of 4 `packet` handles**. In one loop, create each object with the name `"pk[0]"` … `"pk[3]"` (build the string, don't hard-code it), randomize it, and print it. | 4 distinct names. Every rule from R1–R6 holds. |
| T2 | Create packet `p`. Randomize it with an **in-line** constraint that forces `mode == TINY`. Print it in `DEC`. | `length` = 1, 1 payload byte, `pad` size = 14 |
| T3 | Randomize the same `p` again, forcing `mode == JUMBO`. Print it in `BIN`. | `length` = 15 (`1111`), 15 payload bytes, **`pad` size = 0**, and the pad loop prints nothing. |
| T4 | Randomize `p` with an in-line `mode == TINY; length == 9;`. | The call **fails**. Detect the failure with the **return value** and print `"T4: expected failure"`. Then print `p`. |
| T5 | Randomize `p` with an in-line `addr == 0;`. | The call **fails** (it conflicts with R3). Detect it and print `"T5: expected failure"`. |
| T6 | Randomize `p` with an in-line `mode == SMALL; length == 3;`. | Succeeds: `length` = 3, `pad` size = 12 |
| T7 | Create packet `d` **without passing a name**. Randomize it and print it with **no argument** to `print()`. | The name printed is `[pkt]` and the format is `HEX`. |
| T8 | In a comment, show the line that would try to set `p`'s `name` from the testbench, and say what happens. Leave it commented out. | A comment, not code |

### B8. Edge cases your code must handle
- [ ] `length` can never be 0, even with no in-line constraint (T1, T7).
- [ ] `pad` can be **empty** (size 0) when the mode is `JUMBO`. The code must not break.
- [ ] Failed randomization (T4, T5) is detected using the **return value of `randomize()`**, not guessed from the printed values.
- [ ] After a failed call (T4), look at what `p` prints. Note in a comment **which values `p` holds and why**.
- [ ] The same handle `p` is randomized several times. Each successful call must **resize** `pad` correctly (14 → 0 → 12).
- [ ] `payload` is hidden, yet it still gets randomized and printed.
- [ ] Every `randomize()` call either has its return value checked or deliberately discarded. The log shows **no `*W,FUNTSK` warnings**.
- [ ] No `pad` byte is ever 0.

### B9. Short written answers (as comments at the end of your file)
1. In R4, which `dist` operator did you use and why? What would the other operator have produced with the same numbers?
2. In R5, what is the probability of each mode?
3. For T2, can the solver satisfy R6 and the in-line constraint at the same time? What about T4? Explain the difference.
4. Why must `pad` be built after randomization, and not in the constructor?
5. `payload` and `pad` are both dynamic arrays. Why does `payload` need no `new[]` while `pad` does?

---

## Scoring (how the interviewer grades)

| Area | Points |
|------|--------|
| Compiles and runs with no errors and no `FUNTSK` warnings | 10 |
| Correct access control (`local`) and correct use of `this` | 10 |
| Constructor with a default argument, array of handles, names built with `$sformatf` | 10 |
| Constraints R1–R6 correct, with the right `dist` operators | 25 |
| `pad` built automatically, handles size 0, no zero bytes | 15 |
| T4 and T5 failures detected through the return value | 15 |
| `print()` with an enum default argument and `case` | 5 |
| Written answers B9 | 10 |
| **Total** | **100** |

---

## When you're done
Save the file as `09_packet_generator.sv` in this folder and tell me **"done"**. I will:
1. Run it and check every T-step and edge case.
2. Review your code line by line.
3. Start the **follow-up round**: questions on your own code, then deeper questions on each concept.
