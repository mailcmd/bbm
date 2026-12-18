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

Exists some elixir structs that are useful to the VM: 

### Machine it self
```elixir
%Machine{
    program: <seq_of_instructions>,
    stack: <erlan_list>,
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
A program is composed of a sequence of these structures.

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
A set of this structure define the instruction set. 

### Circuits

Each instruction that is read from a program during running, is sent to a circuit. 
These are the circuits defined until now inside the machine:

- **:jump**
> Do not touch the stack, just move ip `operand` offset

- **:push**
> Add operand to stack and move to ip+1
 
- **:pop_push**
> Pop from stack count elements, apply operation and add result to stack; 
> the move to ip+1
> APPLY: `operation(poped_value_1, poped_value_2, ..., poped_value_N)`
  
- **:pop_jump**
> Pop from stack count elements, apply operation to alter ip
> APPLY: `operation(ip, [poped_value_1, poped_value_2, ..., poped_value_N], operand)`
  
- **:read_push**
> Read without pop `operand` values of the stack, apply operation to this values and the
> count value, and the add the result to the stack
> APPLY: `operation([poped_value_1, poped_value_2, ..., poped_value_N], count)`

- **:reg_push**
> Read the value stored in register  r`operand` or `register`, apply operation, and push 
> the result at the top of the stack
> APPLY: `operation(reg_value)`

- **:pop_reg**
> Pop from stack <count> elements, apply operation and store result in register
> APPLY: `operation([poped_value_1, poped_value_2, ..., poped_value_N])`

- **:reg**
> Apply operation to `register_value` and store result in `register`
> APPLY: `operation(register_value, operand)`

- **:reg_reg**
> Apply operation to `register` value and store result in register `operand`
> APPLY: `operation(r1_value)`

- **:mem_push**
> Read `operand` memory element from address pointed by `machine.mp`, apply operantion and push 
> at the top of the stack.
> APPLY: `operation(mem_value)`
  
- **:pop_mem**
> Pop from stack `operand` elements, apply operation and store result in memory address pointed
> by `machine.mp`.
> APPLY: `operation([poped_value_1, poped_value_2, ..., poped_value_N])`
  
- **:reg_mem**
> Apply operation to register r`operand` value and store result in memory address pointed
> by `machine.mp`.
> APPLY: `operation(reg_value)`

- **:mem_reg**
> Read memory element from address pointed by `machine.mp`, apply operantion and store 
> the result in register r`operand`.
> APPLY: `operation(mem_value)`

## Boboassembler Instructions

### Notes about Instructions
Every instruction is a keyword alone or a keyword and only one argument. Keywords starting with ":"
are labels, so they has not a direct bytecode traduction but rather refers to a specific address 
within the program. Instructions starting with "@" are considered compile time constants and expanded 
during compiling.

### List of Boboassembler instructions

#### Sorted by keyword
**add** (opcode: 10, circuit: :pop_push)
> Pop 2 values from the top of the stack and add them; then push the result to the top of the stack.

**decmp** (opcode: 64, circuit: :reg)
> Decrement in `operand` count the memory pointer (if no operand decrement 1).

**decr0, decr1, decr2, decr3** (opcode: 54, 55, 56, 57, circuit: :reg)
> Decrement in `operand` count the corresponding register (if no operand decrement 1).

**div** (opcode: 13, circuit: :pop_push)
> Pop 2 values from the top of the stack and divide them; then push the result to the top of the
> stack.

**dup** (opcode: 2, circuit: :read_push)
> Read the value in the possition `offset` of the stack (starting from the top) and push to the top
> of the stack.

**incmp** (opcode: 63, circuit: :reg)
> Increment in `operand` count the memory pointer (if no operand increment 1).

**incr0, incr1, incr2, incr3** (opcode: 50, 51, 52, 53, circuit: :reg)
> Increment in `operand` count the corresponding register (if no operand increment 1).

**jseq** (opcode: 101, circuit: :pop_jump)
> Pop 2 values from the top of the stack, compare if they are equals, and if it is true move the IP 
> to `current position` + `offset`.

**jsez** (opcode: 107, circuit: :pop_jump)
> Pop 1 values from the top of the stack, compare if it is equal to zero, and if it is true move the IP 
> to `current position` + `offset`.

**jsge** (opcode: 104, circuit: :pop_jump)
> Pop 2 values from the top of the stack, compare if the first is greater or equal than the second, 
> and if it is true move the IP to `current position` + `offset`.

**jsgt** (opcode: 103, circuit: :pop_jump)
> Pop 2 values from the top of the stack, compare if the first is greater than the second, 
> and if it is true move the IP to `current position` + `offset`.

**jsle** (opcode: 106, circuit: :pop_jump)
> Pop 2 values from the top of the stack, compare if the first is lesser or equal than the second, 
> and if it is true move the IP to `current position` + `offset`.

**jslt** (opcode: 105, circuit: :pop_jump)
> Pop 2 values from the top of the stack, compare if the first is lesser than the second, 
> and if it is true move the IP to `current position` + `offset`.

**jsne** (opcode: 102, circuit: :pop_jump)
> Pop 2 values from the top of the stack, compare if they are not equals, and if it is true move the IP 
> to `current position` + `offset`.

**jsnz** (opcode: 108, circuit: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is not equal to zero, and if it is true move the IP 
> to `current position` + `offset`.

**jump** (opcode: 100, circuit: :jump)
> Move the IP to the `current position` + `offset`. 
> Instead of an integer value, `offset` can be a label with the form :<lable>. 

**mm2rx** (opcode: 96, circuit: :mem_reg)
> Copy the value in memory pointed by memory pointer to the register r<operand>.

**mm2s** (opcode: 70, circuit: :mem_push)
> Push to the top of the stack the value in memory pointed by memory pointer. If no `operand` is 
> passed, push only 1 value, if `operand` is passed, push `operand` values from the memory pointer.
> As result mem[mp] is at the bottom of the stack and mem[mp+`operand`-1] is on top.
> This instruction does not change memory pointer value. 

**mul** (opcode: 12, circuit: :pop_push)
> Pop 2 values from the top of the stack and multiply them; then push the result to the top of the
> stack.

**mp2s** (opcode: 31, circuit: :reg_push)
> Push memory pointer value to the top of the stack.

**nop** (opcode: 0, circuit: :jump)
> No operation: just do nothing and move the IP to the next instruction.

**pmm2s** (opcode: 72, circuit: :mem_push)
> Same as `mmts` but getting previously the count of element to transfer from the stack instead
> of `oeprand`. 

**ps2mm** (opcode: 73, circuit: :pop_mem)
> Same as `stmm` but getting previously the count of element to transfer from the stack instead
> of `oeprand`. 

**push** (opcode: 1, circuit: :push)
> Push `value` to the stack.

**rem** (opcode: 14, circuit: :pop_push)
> Pop 2 values from the top of the stack and calculate the remain of dividing them; then push the 
> result to the top of the stack.

**rx2mm** (opcode: 95, circuit: :reg_mem)
> Write the value of register r<operand> to the memory address pointed by memory pointer.

**rx2mp** (opcode: 90, circuit: :reg_reg)
> Copy the value of register r<operand> to the memory pointer.

**rx2r0** (opcode: 91, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r0.

**rx2r1** (opcode: 92, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r1.

**rx2r2** (opcode: 93, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r2.

**rx2r3** (opcode: 94, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r3.

**rx2s** (opcode: 30, circuit: :reg_push)
> Push the value of register r`operand` to the top of the stack.

**skeq** (opcode: 201, circuit: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is equal to `value`, and if it is true
> skip the next instruction and follow with the next below.

**skge** (opcode: 204, circuit: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is greater or equal than `value`, if it is true 
> skip the next instruction and follow with the next below.

**skgt** (opcode: 203, circuit: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is greater than `value`, if it is true 
> skip the next instruction and follow with the next below.

**skle** (opcode: 206, circuit: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is lesser or equal than `value`, if it is true 
> skip the next instruction and follow with the next below.

**sklt** (opcode: 205, circuit: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is lesser than `value`, if it is true 
> skip the next instruction and follow with the next below.

**skne** (opcode: 202, circuit: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is not equal to `value`, and if it is true 
> skip the next instruction and follow with the next below.

**s2mm** (opcode: 71, circuit: :pop_mem)
> Pop from the in order top to bottom the stack, and write the values in memory address pointed by
> memory pointer. If no `operand` pop and write only 1 element. If `operand` is passed, write in 
> memory so that the top-of-stack value goes to `mem[mp+operand-1]` and the bottom-of-popped-block 
> goes to `mem[mp]`. 
> This instruction does not change memory pointer value. 

**s2mp** (opcode: 41, circuit: :pop_reg)
> Move from stack to the memory pointer.

**wrtmp** (opcode: 62, circuit: :reg)
> Store literal `operand` in the memory pointer.

**s2rx** (opcode: 40, circuit: :pop_reg)
> Move from stack to the register r`operand`.

**wrtr0, wrtr1, wrtr2, wrtr3** (opcode: 58, 59, 60, 61, circuit: :reg)
> Store literal `operand` in the corresponding register.

**sub** (opcode: 11, circuit: :pop_push)
> Pop 2 values from the top of the stack and subtract them; then push the result to the top of the
> stack.


# BBM

BBM or Bobo Machine ("Bobo" is a Spanish term used to refer to someone who is not particularly smart) is a very simple stack machine made in Elixir.

This project is just for fun. I don't have much more to say about that.

## TODO

- Assembler fully supports comments (`;` and `#`)
- Compiling in debug mode respects line numbers in assembler code
- Add compile-time constants (partially done: `@name value`)
- `mm2s`/`s2mm` analogs taking the count from a register
- Operands accept compile-time math expressions such as `1 + 5` or `@N + 5`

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
