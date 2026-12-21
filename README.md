# BBM 
BBM or Bobo Machine (“Bobo” is a Spanish term used to refer to someone who is not particularly smart)
is a very simple Stack Machine made in Elixir lang.

This project is just for fun, I don't have much more to say about that.

## TODO
- [x] Assembler fully support comment (;)
- [x] Compiling in debug mode respect line numbers on assembler code 
- [x] Add compile time constants
- [x] mm2s/s2mm analogs but taking count from stack or register
- [ ] Operand accept compile time math equation as 1 + 5 or @N + 5 (add operand parser)
- [x] Bitwise operators
- [x] Add stack size and StackOverflow exception
- [x] Add to Device init handler
- [x] output/input to/from connectors from/to memory
- [x] Some instructions accepts literal string that are converted to ascii byte list 
      in compile time
- [x] Add #<constant> to get length in compile time
- [ ] Add bitwise shl shr


Got it — real opcodes from the source. Here's the README with the opcode summary corrected and a couple of other things I noticed in the source (new circuits `:pointer_reg` and `:reg_reg` for `mp2rx`/`rx2mp`, the actual numbers for memory ops which are in the 170s not 70s, and the `rx2r*` range up to 98 plus `rx2mp` at 99 and `mp2rx` at 100).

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
  r3: <integer>,
  r4: <integer>,
  r5: <integer>,
  r6: <integer>,
  r7: <integer>,
  stack_limit: <integer>,
  connectors: <map_of_connectors>
}
```

The machine has an abstraction layer to access stack and memory. It enforces a maximum stack size (`stack_limit`); exceeding it raises `RuntimeError.StackOverflow`.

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
- **`:mem_out`** — read `n` memory cells from `mp` and send them to the connector at the given port. (Bulk memory → device.)
- **`:in_mem`** — read `n` values from the connector at the given port and write them to memory starting at `mp`. (Bulk device → memory.)
- **`:pointer_reg`** — copy the pointer `mp` into a register. (Used by `mp2rx`.)

### Connectors and devices

A **connector** exposes a port number to the program. Each connector has:

- `port` — a non-negative integer identifying the port
- `direction` — `:in`, `:out`, or `:in_out`
- `device` — a `Device` struct (or `nil`)

A **device** has:

- `type` — `:in`, `:out`, or `:in_out` (must match the connector's direction)
- `name` — free-form string, for identification
- `init_handler` — function called on boot
- `action_handler` — function called on every input/output operation

Devices are swappable: the same connector can be given a mock device (for tests), a file device, a stdout device, etc. This is what makes I/O testable without touching real stdin/stdout.

## Boboassembler instructions

### Notes

Every instruction is a keyword alone or a keyword with a single argument. The following sigils are used:

- `:` — a label (`:name`); refers to a specific address within the program
- `@` — a compile-time constant (`@name value`); may hold an integer or a string literal. Strings support escape sequences (`\n`, `\t`, `\\`, `\"`).
- `#` — the length of a string constant (`#NAME`)

The eight registers are `r0` … `r7`. `mp` is the memory pointer; `ip` is the instruction pointer.

### Mnemonic conventions

Instructions follow two naming patterns:

- **`X2Y`** — move/copy a value from source `X` to destination `Y`. `r` in an operand means "the register selected by the operand". Fixed names: `s` (stack), `mp` (memory pointer), `mm` (memory), `rx` (register selected by operand), `out`/`in` (connector I/O).
- **`wrt`** — write a literal value. **`inc`/`dec`** — increment/decrement. **`p` / `pp` prefix** — take an extra value (count, or port then count) from the stack instead of from an operand.

### Stack, registers, and pointer

| Mnemonic | Opcode | Meaning |
|---|---|---|
| `rx2s r` | 30 | Push register `r` onto the top of the stack |
| `mp2s` | 31 | Push the value of `mp` onto the stack |
| `s2rx r` | 40 | Pop the top of the stack into register `r` |
| `s2mp` | 41 | Pop the top of the stack into `mp` |
| `mp2rx r` | 100 | Copy `mp` into register `r` |
| `rx2mp r` | 99 | Copy register `r` into `mp` |
| `wrtmp n` | 74 | Store literal `n` in `mp` |
| `wrtr0 n` … `wrtr7 n` | 66–73 | Store literal `n` in register `r0` … `r7` |
| `rx2r0 r` … `rx2r7 r` | 91–98 | Copy register `r` into register `r0` … `r7` |

### Memory access

| Mnemonic | Opcode | Meaning |
|---|---|---|
| `mm2s [n]` | 170 | Push `n` memory cells starting at `mp` onto the stack. `mem[mp]` ends up at the bottom, `mem[mp+n-1]` on top. `mp` unchanged. Default `n = 1`. |
| `s2mm [n]` | 171 | Pop `n` values from the stack and write them to memory starting at `mp`. Top-of-stack goes to `mem[mp+n-1]`, bottom of the popped block to `mem[mp]`. `mp` unchanged. Default `n = 1`. |
| `pmm2s` | 172 | Like `mm2s`, but the count is popped from the stack first. |
| `ps2mm` | 173 | Like `s2mm`, but the count is popped from the stack first. |
| `mm2rx r` | 111 | Copy the memory cell at `mp` into register `r` |
| `rx2mm r` | 110 | Write register `r` to the memory cell at `mp` |

`mm2s` and `s2mm` are inverse operations: `s2mm n` followed by `mm2s n` (with the same `mp`) restores the stack, and `mm2s n` followed by `s2mm n` restores memory.

### Connector I/O

All four instructions read `n` memory cells starting at `mp` (for `out`) or write `n` values to memory starting at `mp` (for `in`). `mp` is unchanged.

| Mnemonic | Opcode | Meaning |
|---|---|---|
| `pmm2out port` | 80 | Pop amount `n` from the stack; send `n` cells from `mem[mp]` to connector `port` (literal port) |
| `pin2mm port` | 82 | Pop amount `n` from the stack; read `n` values from connector `port` into `mem[mp]` (literal port) |
| `ppmm2out` | 81 | Pop port from stack, then amount `n`; send `n` cells from `mem[mp]` to that connector |
| `ppin2mm` | 83 | Pop port from stack, then amount `n`; read `n` values from that connector into `mem[mp]` |

For the `pp` forms, **port is popped first, then amount**.

### Stack and arithmetic

| Mnemonic | Opcode | Meaning |
|---|---|---|
| `push n` | 1 | Push literal `n` onto the stack |
| `dup off` | 2 | Read the value at `off` positions from the top of the stack and push a copy |
| `add` | 10 | Pop 2 values, push their sum |
| `sub` | 11 | Pop 2 values, push their difference (`a - b`, where `b` is on top) |
| `mul` | 12 | Pop 2 values, push their product |
| `div` | 13 | Pop 2 values, push their quotient (`a / b`) |
| `rem` | 14 | Pop 2 values, push the remainder of `a / b` |

### Bitwise operations

| Mnemonic | Opcode | Meaning |
|---|---|---|
| `and` | 15 | Pop 2 values, push their bitwise AND |
| `or` | 16 | Pop 2 values, push their bitwise OR |
| `xor` | 17 | Pop 2 values, push their bitwise XOR |
| `not` | 18 | Pop 1 value, push its bitwise complement (two's-complement: `not 0 = -1`) |

(`shl`/`shr` are in the TODO list.)

### Register and pointer arithmetic

| Mnemonic | Opcode | Meaning |
|---|---|---|
| `incr0 [n]` … `incr7 [n]` | 50–57 | Increment register `r0` … `r7` by `n` (default 1) |
| `decr0 [n]` … `decr7 [n]` | 58–65 | Decrement register `r0` … `r7` by `n` (default 1) |
| `incmp [n]` | 75 | Increment `mp` by `n` (default 1) |
| `decmp [n]` | 76 | Decrement `mp` by `n` (default 1) |

### Control flow

| Mnemonic | Opcode | Meaning |
|---|---|---|
| `nop` | 0 | Do nothing |
| `jump off` | 150 | Move `ip` to the current position + `off`. `off` may be a label `:name`. |
| `jseq off` | 151 | Pop 2 values; jump if they are equal |
| `jsne off` | 152 | Pop 2 values; jump if they are not equal |
| `jsgt off` | 153 | Pop 2 values; jump if the deeper value is greater than the top value |
| `jsge off` | 154 | Pop 2 values; jump if the deeper value is greater or equal than the top value |
| `jslt off` | 155 | Pop 2 values; jump if the deeper value is lesser than the top value |
| `jsle off` | 156 | Pop 2 values; jump if the deeper value is lesser or equal than the top value |
| `jsez off` | 157 | Pop 1 value; jump if it is equal to zero |
| `jsnz off` | 158 | Pop 1 value; jump if it is not equal to zero |
| `skeq n` | 201 | Pop 1 value; skip the next instruction if it is equal to `n` |
| `skne n` | 202 | Pop 1 value; skip the next instruction if it is not equal to `n` |
| `skgt n` | 203 | Pop 1 value; skip the next instruction if it is greater than `n` |
| `skge n` | 204 | Pop 1 value; skip the next instruction if it is greater or equal than `n` |
| `sklt n` | 205 | Pop 1 value; skip the next instruction if it is lesser than `n` |
| `skle n` | 206 | Pop 1 value; skip the next instruction if it is lesser or equal than `n` |

### Opcode summary

| Opcode | Mnemonic | Opcode | Mnemonic |
|---|---|---|---|
| 0 | `nop` | 66–73 | `wrtr0`–`wrtr7` |
| 1 | `push` | 74 | `wrtmp` |
| 2 | `dup` | 75 | `incmp` |
| 10 | `add` | 76 | `decmp` |
| 11 | `sub` | 80 | `pmm2out` |
| 12 | `mul` | 81 | `ppmm2out` |
| 13 | `div` | 82 | `pin2mm` |
| 14 | `rem` | 83 | `ppin2mm` |
| 15 | `and` | 91–98 | `rx2r0`–`rx2r7` |
| 16 | `or` | 99 | `rx2mp` |
| 17 | `xor` | 100 | `mp2rx` |
| 18 | `not` | 110 | `rx2mm` |
| 30 | `rx2s` | 111 | `mm2rx` |
| 31 | `mp2s` | 150 | `jump` |
| 40 | `s2rx` | 151–156 | `jseq`–`jsle` |
| 41 | `s2mp` | 157 | `jsez` |
| 50–57 | `incr0`–`incr7` | 158 | `jsnz` |
| 58–65 | `decr0`–`decr7` | 170 | `mm2s` |
|  |  | 171 | `s2mm` |
|  |  | 172 | `pmm2s` |
|  |  | 173 | `ps2mm` |
|  |  | 201–206 | `skeq`–`skle` |

