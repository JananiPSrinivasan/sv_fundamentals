# SystemVerilog OOP & Randomization — Beginner Notes (Labs 01–08)

These eight labs build a **data frame** (packet) step by step, starting from a plain class and ending with a fully constrained random frame. That is the basis of every SystemVerilog/UVM testbench.

| Lab | File | New concept |
|-----|------|-------------|
| 01 | `01_instance_name_diff.sv` | class, object, handle, `new`, `this`, `local`, arrays of objects |
| 02 | `02_print_policy.sv` | `typedef enum`, default arguments, `case` |
| 03 | `03_variable_data_length.sv` | dynamic arrays, `new[n]`, `$urandom_range` |
| 04 | `04_randomized_frame_length.sv` | `rand`, `randomize()`, `post_randomize()` |
| 05 | `05_InLine_constraints.sv` | in-line constraints: `randomize() with {...}` |
| 06 | `06_class_constraints.sv` | `constraint` blocks, `.size()` constraints |
| 07 | `07_dist_inside.sv` | `inside` and `dist` (weighted random) |
| 08 | `08_conditional_constraints.sv` | implication `->`, random enum "modes" |

**How to run any lab (Cadence Xcelium):**
```bash
xrun 01_instance_name_diff.sv            # compile + elaborate + simulate
xrun -svseed random 04_randomized_frame_length.sv   # new random values each run
```
> If `xrun` says `*E,NOEXE: xmlib2cdb could not be found`, add `$XCELIUM_HOME/tools.lnx86/bin` to your `PATH`.

---

## Part 1 — Glossary (every keyword and symbol used in the code)

### Structure
| Word | Meaning |
|------|---------|
| `module … endmodule` | A hardware/testbench block. Here `tb` is the **testbench top**. A module that nothing else instantiates becomes a *top-level* module and is simulated automatically, so in Lab 01 `tb`, `tb1` and `tb2` all run. |
| `class … endclass` | A user-defined **type** that bundles data (*properties*) and code (*methods*). It is a blueprint: no memory exists until you call `new`. |
| `initial begin … end` | A procedural block that runs **once** at simulation time 0. The testbench steps go here. |
| `begin … end` | Groups several statements into one (like `{ }` in C). |
| `function … endfunction` | A method that runs in zero simulation time and can return a value. |
| `void` | The function returns nothing (`function void print();`). |
| `input` | The argument direction: the value goes *into* the function. It is the default direction. |
| `typedef` | Gives a new name to a type (`typedef enum {...} pp_t;`). |
| `enum` | A list of named constants. `{HEX, BIN, DEC}` means HEX=0, BIN=1, DEC=2. |
| `//` | A single-line comment. |
| `;` | Ends a statement. |

### Data types and literals
| Word | Meaning |
|------|---------|
| `bit` | A 2-state type (only 0/1, no X/Z), default value 0. |
| `bit [3:0]` | A 4-bit **packed vector**, MSB=3 and LSB=0. Range 0–15. |
| `bit [7:0]` | An 8-bit vector (1 byte). Range 0–255. |
| `string` | A text variable of variable length. |
| `int` | A 32-bit signed 2-state integer. Used for the `ok` return flags. |
| `8'd2` | A sized literal: **8** bits, **d**ecimal, value **2**. (`'h` = hex, `'b` = binary.) |
| `nfarr[0:3]` | A **fixed-size unpacked array** of 4 elements (here, 4 handles). |
| `payload[]` | A **dynamic array**: its size is chosen at run time with `new[n]`. |

### OOP terms
| Word | Meaning |
|------|---------|
| **property** | A variable declared inside a class (`data`, `addr`, `name`). |
| **method** | A function or task declared inside a class (`print`, `new`). |
| **handle** | A variable of class type (`namedframe nf1;`). It *points to* an object and is `null` until `new` is called. |
| **object / instance** | The actual memory created by `new`. |
| `new(...)` | The **constructor**. It allocates the object and runs `function new`. If the class has no `new`, SV supplies an empty **implicit constructor**. |
| `new[n]` | The **dynamic-array allocator**: it creates `n` elements. |
| `new h` | A **shallow copy**: a new object with the same property values as `h` (mentioned in Lab 03's comments). |
| `this` | A reference to *the current object*. `this.name = name;` sets the property `name` from the argument `name`. |
| `local` | Access control: the member is visible **only inside the class**. `nf1.name = ...` from outside is a compile error. |
| `.` (dot) | The member access operator: `handle.property` or `handle.method()`. |

### Loops, control and system tasks
| Word | Meaning |
|------|---------|
| `foreach (arr[i])` | Loops over every index of an array. `i` is declared automatically. |
| `case (x) … endcase` | A multi-way branch on the value of `x`. |
| `if / else` | A conditional branch. |
| `$display(fmt, args)` | Prints a line to the log. |
| `$sformatf(fmt, args)` | Like `$display`, but **returns a string** instead of printing it. |
| `$error(msg)` | Prints an error-severity message. |
| `$urandom` | A random 32-bit unsigned number. Assigning it to 8 bits keeps the low 8 bits. |
| `$urandom_range(min,max)` | A random number in `[min:max]`, both ends included. |
| `%h %b %d %s` | Format codes: hex, binary, decimal, string. |
| `%0d` | Decimal **without padding** (`%d` pads to the width of the type). `%0D` is the same thing. |
| `\t` | A tab character. |

### Randomization
| Word | Meaning |
|------|---------|
| `rand` | Marks a property as random. `randomize()` gives it a new value each call. |
| `randomize()` | A built-in method of every class. It solves all the constraints and assigns the `rand` properties. It returns **1 on success, 0 on failure**. |
| `pre_randomize()` | An optional hook that SV calls automatically **before** solving. It is empty by default. |
| `post_randomize()` | An optional hook that SV calls automatically **after** a successful solve. |
| `with { … }` | An **in-line constraint**, added only for that one `randomize()` call. |
| `constraint name { … }` | A **class constraint**, applied on *every* `randomize()` call. |
| `.size()` | The number of elements in a dynamic array. You can constrain it. |
| `inside {…}` | Set membership: `length inside {1,2,[8:12]}`. Values are picked uniformly from the set. |
| `[a:b]` | A range of values inside `{}`, both ends included. |
| `dist {…}` | Weighted random distribution. |
| `:=` | In `dist`: **each value** in the range gets this weight. |
| `:/` | In `dist`: the weight is **divided across** the range. |
| `->` | Implication: `A -> B` means "if A is true, then B must hold". |
| `==`, `>`, `!` | Equal, greater than, logical NOT. Inside a constraint these are *rules*, not checks. |
| `void'(...)` | Casts away a return value deliberately. It removes the `*W,FUNTSK` warning when you call `randomize()` without using its result. |
| **SVSEED** | The random seed. The same seed gives the same "random" results. Change it with `-svseed`. |

---

## Part 2 — The core concept: class, handle, object

```systemverilog
class namedframe;                 // 1. Blueprint (type)
    local string    name;         //    property: hidden (local)
          bit [3:0] data;         //    property: public
          bit [7:0] addr;         //    property: public

    function new(string name);    // 2. Constructor: runs on `new`
        this.name = name;         //    this.name = property, name = argument
    endfunction

    function void print();        // 3. Method: can read every member, even local ones
        $display("[%s] data:%h addr:%h", name, data, addr);
    endfunction
endclass

module tb;
    namedframe nf1;               // 4. Handle only: nf1 == null, no memory yet
    initial begin
        nf1 = new("nf1");         // 5. Object created; nf1 now points to it
        nf1.data = 10;            // 6. Access a public property with the dot
        nf1.print();              // 7. Call a method with the dot
        // nf1.name = "x";        //    ERROR: name is local
    end
endmodule
```

**Remember:**
1. **Declare a handle**, then **construct** with `new`, then **access** with `.`
2. If you use a handle before `new`, you get a *null object access* error at run time.
3. `local` members are accessed **through methods** (`print`, `new`), never directly.
4. Each `new` creates a **separate** object, and each object has its own copy of every property.
5. Assigning one handle to another (`h2 = h1;`) copies the *pointer*, not the object. Both then point to the same object.

**Life cycle of randomization:**
```
obj.randomize()  →  pre_randomize()  →  solver applies all constraints  →  post_randomize()  →  returns 1
                                          (class constraints + with{})          (only on success)
                                                                          ↘ on failure: returns 0, values unchanged
```

---

## Part 3 — Lab-by-lab explanation

### Lab 01 — `01_instance_name_diff.sv`: unnamed vs named objects
**Goal:** see why giving each object a name helps when debugging.

- `unnamedframe` has no `new`, so SV uses the **implicit constructor**: `new()`.
- `namedframe` has an **explicit constructor** `new(string name)` that stores a name in a `local` property.
- `tb`: two unnamed frames. The printout cannot tell you which object printed which line.
- `tb1`: named frames. Every line is tagged `[nf1]` or `[nf2]`.
- `tb2`: an **array of handles** `namedframe nfarr[0:3]`. `foreach` creates one object per slot, and `$sformatf` builds a unique name for each.

```
data:8   address:00        ← tb   (which object? unknown)
data:8   address:01
[nf1]    data:a address:02  ← tb1  (named)
[nf2]    data:a address:02
[nfarr[0]] data:0 address:00 ← tb2 (data/addr never set → default 0)
...
```
**Notes:**
- `uf1.data = 8;` is printed in hex as `8`, and `nf1.data = 10;` is printed as `a`.
- A handle name can be declared only once in a scope. To point an existing handle at a new object, assign it without the type: `nf1 = new("nf1a");`. The old object is freed automatically.

### Lab 02 — `02_print_policy.sv`: enum + default argument
**Goal:** a single `print()` that can show values in HEX, BIN or DEC.

- `typedef enum {HEX, BIN, DEC} pp_t;` creates a readable type for the print format.
- `function void print(input pp_t pp = HEX);` gives the argument a **default value**, so `print()` means `print(HEX)`.
- `case (pp)` picks the matching `$display` format.

```
frame1.print();     → addr: 1,    data: a      (HEX, the default)
frame1.print(DEC);  → addr:  1,   data: 10     (%d pads to the width)
frame1.print(BIN);  → addr: 0001, data: 1010
```

### Lab 03 — `03_variable_data_length.sv`: dynamic array payload
**Goal:** a frame whose payload size is chosen at run time.

- `bit [7:0] payload [];` is a dynamic array of bytes. **No memory is allocated yet.**
- The constructor takes `length` and runs `payload = new[length];`, which creates that many bytes.
- `foreach` fills each byte with `$urandom_range(1,255)`. The value 0 is excluded on purpose.
- `length` is `bit [3:0]`, so the maximum is 15 bytes. Here the **user** chooses the length (4 and 15). Nothing is randomized by the solver yet.

```
[vdl]:  length:4        → payload[0..3]
[vdl1]: length:f        → payload[0..14]  (f = 15 in hex)
```

### Lab 04 — `04_randomized_frame_length.sv`: `rand` + `post_randomize`
**Goal:** let the simulator choose the length, then build a payload of that size.

- `rand local bit [3:0] length;` lets `randomize()` choose 0–15.
- The payload is **not** `rand`, so it is built by hand in `data_rand()`.
- **Why `post_randomize()`?** The payload size depends on `length`, and `length` only exists *after* randomization. SV calls `post_randomize()` automatically right after a successful solve, so that is where `data_rand()` goes.
- `ok = rf.randomize();` stores the success flag, and the `if` checks all three.

```
[rF]:  length=0     ← empty payload! (problem fixed in Lab 05)
[rF1]: length=1
[rF2]: length=2
Success!!
```
**Hooks:** `pre_randomize()` is an empty hook that runs *before* the solver, for your own setup code. The solver picks the random values. `post_randomize()` runs only when the solve succeeds.

### Lab 05 — `05_InLine_constraints.sv`: in-line constraints
**Goal:** stop `length = 0`.

- `inc.randomize() with { length > 9; };` gives a length of 10–15 for **this call only**.
- `inc1.randomize() with { length > 0; };` gives a length of 1–15.
- The structure is the same as Lab 04: `post_randomize()` calls `populate_payload()`.
- `payload[i] = $urandom;` keeps the low 8 bits of a 32-bit random number.

```
[inc]: length=10  (>9 ✓)
[inc]: length=8   (>0 ✓)
```
**Drawback:** every caller must remember to add the `with{}`. Lab 06 moves the rule into the class.

**Good practice:** `randomize()` returns 1 on success and 0 on failure. Check it: `if (!inc.randomize() with {...}) $error("fail");`. To discard it on purpose, write `void'(inc.randomize() with {...});`.

### Lab 06 — `06_class_constraints.sv`: constraint blocks
**Goal:** put the rules **inside the class**, so they always apply.

```systemverilog
rand local bit [7:0] payload[];   // the array itself is rand: size AND elements
rand       bit [3:0] length;

constraint min_length   { length > 0; }
constraint frame_length { payload.size() == length; }
```
- Both constraints are solved **together** on every `cc.randomize()`.
- Because `payload` is `rand` and its size is constrained, the solver creates the array and randomizes each element itself. **No `post_randomize()` and no `new[]` are needed.**
- In-line `with{}` constraints are now optional extras on top of the class rules.

```
[cc]: length=3 → payload[0..2]
```

### Lab 07 — `07_dist_inside.sv`: `inside` and `dist`
**Goal:** control *which* lengths are allowed and *how often* each appears.

**`inside`** (commented-out alternatives in the code):
```systemverilog
length inside {1,2,3,[8:12]};   // only these values, each equally likely
!(length inside {0,4});         // anything except 0 and 4
```

**`dist`** (the active code):
```systemverilog
length dist { [1:3] := 1,  [8:12] :/ 2,  [13:15] := 2 };
```
| Range | Operator | Weight per value | Total weight | Probability |
|-------|----------|------------------|--------------|-------------|
| 1–3   | `:= 1`   | 1 each           | 3            | 3/11 ≈ 27% |
| 8–12  | `:/ 2`   | 2 ÷ 5 = 0.4 each | 2            | 2/11 ≈ 18% |
| 13–15 | `:= 2`   | 2 each           | 6            | 6/11 ≈ 55% |
| 0, 4–7 | not listed | —            | 0            | never chosen |

- `:=` gives **each value** the weight. `:/` **shares** the weight across the range.
- Values that `dist` does not list are never picked.
- `inside` gives a *uniform* choice (every value equally likely). `dist` gives a *weighted* choice.
- The class has no `new`, so `cid = new();` uses the implicit constructor.

### Lab 08 — `08_conditional_constraints.sv`: implication `->` with modes
**Goal:** choose a length *category* (mode), and let the length follow from it.

```systemverilog
typedef enum {ANY, MIN, SML, MED, LRG, MAX} length_mode_t;
rand length_mode_t mode;          // the mode is random too

constraint length_mode {
    mode == ANY -> length inside {[1:15]};
    mode == MIN -> length == 1;
    mode == SML -> length inside {[2:5]};
    mode == MED -> length inside {[6:11]};
    mode == LRG -> length inside {[12:14]};
    mode == MAX -> length == 15;
}
```
- `A -> B` means "if mode is A, then length must satisfy B".
- `mf.randomize();` lets the solver choose **both** `mode` and `length` together.
- `mf1.randomize() with { mode == SML; };` forces the mode, so `length` is 2–5. The output gave `length:4`.
- `frame_length` keeps `payload.size() == length`, as in Lab 06.
- **Tip:** the solver picks uniformly among *all legal (mode, length) pairs*. `ANY` has 15 pairs and `MIN` has only 1, so `ANY` comes up far more often. To make every mode equally likely, add `constraint order { solve mode before length; }`.

---

## Part 4 — Cheat sheet

```systemverilog
// ---------- CLASS ----------
class my_c;
    local string name;               // private
    rand  bit [3:0] len;             // random
    rand  bit [7:0] data[];          // random dynamic array

    constraint c_len  { len > 0; }                 // always applied
    constraint c_size { data.size() == len; }
    constraint c_dist { len dist {[1:3]:=1, [4:15]:/1}; }

    function new(string name); this.name = name; endfunction
    function void post_randomize(); /* runs after solve */ endfunction
    function void print(); $display("[%s] len=%0d", name, len); endfunction
endclass

// ---------- TESTBENCH ----------
module tb;
    my_c h;                                   // handle (null)
    initial begin
        h = new("h");                         // object
        if (!h.randomize())                   $error("rand failed");
        if (!h.randomize() with {len == 5;})  $error("rand failed"); // in-line
        h.print();
    end
endmodule
```

| I want to… | Use |
|------------|-----|
| Create an object | `h = new(args);` |
| Hide a member | `local` |
| Use the member, not the argument | `this.x = x;` |
| Choose an array size at run time | `arr = new[n];` |
| Randomize a property | `rand` + `h.randomize()` |
| Do work after randomization | `function void post_randomize();` |
| Add a rule once | `h.randomize() with { … };` |
| Add a rule always | `constraint c { … }` |
| Restrict to a set | `x inside {1, [5:9]}` |
| Weight the values | `x dist { a := w, [b:c] :/ w }` |
| Apply a rule conditionally | `cond -> rule;` |
| Get different random values each run | `xrun -svseed random file.sv` |
