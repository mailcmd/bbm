# BBM 
BBM or Bobo Machine (“Bobo” is a Spanish term used to refer to someone who is not particularly smart)
is a very simple Stack Machine made in Elixir lang.

This project is just for fun, I don't have much more to say about that.

## TODO
- [x] Assembler fully support comment (; and #)
- [x] Compiling in debug mode respect line numbers on assembler code 
- [x] Add compile time constants
- [x] mmts/stmm analogs but taking count from stack or register
- [ ] Operand accept compile time math equation as 1 + 5 or @N + 5
- [x] Add mpts (mp to stack)?

## BBM internals

Some Elixir structs are used by the VM.

### The machine

```elixir
%Machine{
  program: <seq_of_instructions>,
  stack: <erlang_list>,
  memory: <erlang_array>,
  ip: <integer>,
  mp: <integer>,
  r0: <integer>,
  r1: <integer>,
  r2: <integer>,
  r3: <integer>
}
```

The machine has an abstraction layer to access stack and memory.

### Instructions

```elixir
%Instruction{
  opcode: <integer>,
  operand: <integer_and_some_exceptions>
}
```

A program is a sequence of these structures.

### Instruction definition

```elixir
%InstructionDef{
  keyword: <string>,
  opcode: <integer>,
  circuit: <atom>,
  count: <integer>,
  register: <atom>,
  operation: <fun_ref>
}
```

A set of these structures defines the instruction set.

### Circuits

Each instruction read from a program during execution is sent to a circuit. These are the circuits currently defined in the machine:

- **`:jump`** — do not touch the stack, just move `ip`. Operand: offset.
- **`:push`** — add operand to stack and move to `ip + 1`.
- **`:pop_push`** — pop `count` elements from the stack, apply `operation`, push the result back, move to `ip + 1`. Apply: `operation(poped_value_1, poped_value_2, ..., poped_value_N)`.
- **`:pop_jump`** — pop `count` elements from the stack, apply `operation` to alter `ip`. Apply: `operation(ip, [poped_value_1, poped_value_2, ..., poped_value_N], operand)`.
- **`:read_push`** — read `count` values from the stack without popping, apply `operation` to these values, push the result. Apply: `operation([poped_value_1, poped_value_2, ..., poped_value_N], count)`.
- **`:reg_push`** — read the value stored in register `r` (given by `operand`), apply `operation`, push the result to the top of the stack. Apply: `operation(reg_value)`.
- **`:pop_reg`** — pop `count` elements from the stack, apply `operation`, store the result in register `r`. Apply: `operation([poped_value_1, poped_value_2, ..., poped_value_N])`.
- **`:reg`** — apply `operation` to `register_value` and `operand`, store the result in the register. Apply: `operation(register_value, operand)`.
- **`:reg_reg`** — apply `operation` to `register_value` and store the result in register `operand`. Apply: `operation(r1_value)`.
- **`:mem_push`** — read `operand` memory elements from the address pointed to by `mp`, apply `operation`, push the result to the top of the stack. Apply: `operation(mem_value)`.
- **`:pop_mem`** — pop `operand` elements from the stack, apply `operation`, store the result in the memory address pointed to by `mp`. Apply: `operation([poped_value_1, poped_value_2, ..., poped_value_N])`.
- **`:reg_mem`** — apply `operation` to register `r` (given by `operand`) and store the result in the memory address pointed to by `mp`. Apply: `operation(reg_value)`.
- **`:mem_reg`** — read the memory element at the address pointed to by `mp`, apply `operation`, store the result in register `r` (given by `operand`). Apply: `operation(mem_value)`.

## Boboassembler instructions

### Notes

Every instruction is a keyword alone or a keyword with a single argument. Keywords starting with `:` are labels; they have no direct bytecode translation and instead refer to a specific address within the program. Instructions starting with `@` are compile-time constants and are expanded during compilation.

The four registers are `r0`, `r1`, `r2`, `r3`. `mp` is the memory pointer; `ip` is the instruction pointer.

### Mnemonic conventions

Instructions follow two naming patterns:

- **`X2Y`** — move/copy a value from source `X` to destination `Y`. `r` in an operand means "the register selected by the operand". Fixed names: `s` (stack), `mp` (memory pointer), `mm` (memory), `rx` (register selected by operand).
- **`wrt`** — write a literal value. **`inc`/`dec`** — increment/decrement.

### Stack, registers, and pointer

| Mnemonic | Meaning |
|---|---|
| `rx2s r` | Push register `r` onto the top of the stack |
| `s2rx r` | Pop the top of the stack into register `r` |
| `s2mp` | Pop the top of the stack into `mp` |
| `mp2s` | Push the value of `mp` onto the stack |
| `rx2mp r` | Copy register `r` into `mp` |
| `wrtmp n` | Store literal `n` in `mp` |
| `wrtr0 n` … `wrtr3 n` | Store literal `n` in register `r0` … `r3` |
| `rx2r0 r` … `rx2r3 r` | Copy register `r` into register `r0` … `r3` |

### Memory access

| Mnemonic | Meaning |
|---|---|
| `mm2s [n]` | Push `n` memory cells starting at `mp` onto the stack. `mem[mp]` ends up at the bottom, `mem[mp+n-1]` on top. `mp` unchanged. Default `n = 1`. |
| `s2mm [n]` | Pop `n` values from the stack and write them to memory starting at `mp`. Top-of-stack goes to `mem[mp+n-1]`, bottom of the popped block to `mem[mp]`. `mp` unchanged. Default `n = 1`. |
| `pmm2s` | Like `mm2s`, but the count is popped from the stack first. |
| `ps2mm` | Like `s2mm`, but the count is popped from the stack first. |
| `mm2rx r` | Copy the memory cell at `mp` into register `r` |
| `rx2mm r` | Write register `r` to the memory cell at `mp` |

`mm2s` and `s2mm` are inverse operations: `s2mm n` followed by `mm2s n` (with the same `mp`) restores the stack, and `mm2s n` followed by `s2mm n` restores memory.

### Stack and arithmetic

| Mnemonic | Meaning |
|---|---|
| `push n` | Push literal `n` onto the stack |
| `dup off` | Read the value at `off` positions from the top of the stack and push a copy |
| `add` | Pop 2 values, push their sum |
| `sub` | Pop 2 values, push their difference (`a - b`, where `b` is on top) |
| `mul` | Pop 2 values, push their product |
| `div` | Pop 2 values, push their quotient (`a / b`) |
| `rem` | Pop 2 values, push the remainder of `a / b` |

### Register and pointer arithmetic

| Mnemonic | Meaning |
|---|---|
| `incr0 [n]` … `incr3 [n]` | Increment register `r0` … `r3` by `n` (default 1) |
| `decr0 [n]` … `decr3 [n]` | Decrement register `r0` … `r3` by `n` (default 1) |
| `incmp [n]` | Increment `mp` by `n` (default 1) |
| `decmp [n]` | Decrement `mp` by `n` (default 1) |

### Control flow

| Mnemonic | Meaning |
|---|---|
| `nop` | Do nothing |
| `jump off` | Move `ip` to the current position + `off`. `off` may be a label `:name`. |
| `jseq off` | Pop 2 values; jump if they are equal |
| `jsne off` | Pop 2 values; jump if they are not equal |
| `jsgt off` | Pop 2 values; jump if the first is greater than the second |
| `jsge off` | Pop 2 values; jump if the first is greater or equal than the second |
| `jslt off` | Pop 2 values; jump if the first is lesser than the second |
| `jsle off` | Pop 2 values; jump if the first is lesser or equal than the second |
| `jsez off` | Pop 1 value; jump if it is equal to zero |
| `jsnz off` | Pop 1 value; jump if it is not equal to zero |
| `skeq n` | Pop 1 value; skip the next instruction if it is equal to `n` |
| `skne n` | Pop 1 value; skip the next instruction if it is not equal to `n` |
| `skgt n` | Pop 1 value; skip the next instruction if it is greater than `n` |
| `skge n` | Pop 1 value; skip the next instruction if it is greater or equal than `n` |
| `sklt n` | Pop 1 value; skip the next instruction if it is lesser than `n` |
| `skle n` | Pop 1 value; skip the next instruction if it is lesser or equal than `n` |

### Opcode summary

| Opcode | Mnemonic | Opcode | Mnemonic |
|---|---|---|---|
| 0 | `nop` | 58–61 | `wrtr0`–`wrtr3` |
| 1 | `push` | 62 | `wrtmp` |
| 2 | `dup` | 63 | `incmp` |
| 10 | `add` | 64 | `decmp` |
| 11 | `sub` | 70 | `mm2s` |
| 12 | `mul` | 71 | `s2mm` |
| 13 | `div` | 72 | `pmm2s` |
| 14 | `rem` | 73 | `ps2mm` |
| 30 | `rx2s` | 90 | `rx2mp` |
| 31 | `mp2s` | 91–94 | `rx2r0`–`rx2r3` |
| 40 | `s2rx` | 95 | `rx2mm` |
| 41 | `s2mp` | 96 | `mm2rx` |
| 50–53 | `incr0`–`incr3` | 100 | `jump` |
| 54–57 | `decr0`–`decr3` | 101–108 | `jseq`–`jsnz` |
|  |  | 201–206 | `skeq`–`skle` |
