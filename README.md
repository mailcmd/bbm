# BBM 
BBM or Bobo Machine (“Bobo” is a Spanish term used to refer to someone who is not particularly smart)
is a very simple Stack Machine made in Elixir lang.

This project is just for fun, I don't have much more to say about that.

## TODO
- [ ] Assembler fully support comment
- [x] Compiling in debug mode respect line numbers on assembler code 
- [ ] Add compile time constants

## Boboassembler Instructions

### Notes about Instructions
Every instruction is a keyword alone or a keyword and only one argument. Keywords starting with ":"
are labels, so they has not a direct bytecode traduction but rather refers to a specific address 
within the program.

There are many circuits to sent instructions to:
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


### List of Boboassembler instructions
**nop** (opcode: 0, circuit: :jump)
> No operation: just do nothing and move the IP to the next instruction.

**push** (opcode: 1, circuit: :push)
> Push `value` to the stack.

**dup** (opcode: 2, circuit: :read_push)
> Read the value in the possition `offset` of the stack (starting from the top) and push to the top
> of the stack.

**add** (opcode: 10, circuit: :pop_push)
> Pop 2 values from the top of the stack and add them; then push the result to the top of the stack.

**sub** (opcode: 11, circuit: :pop_push)
> Pop 2 values from the top of the stack and subtract them; then push the result to the top of the
> stack.

**mul** (opcode: 12, circuit: :pop_push)
> Pop 2 values from the top of the stack and multiply them; then push the result to the top of the
> stack.

**div** (opcode: 13, circuit: :pop_push)
> Pop 2 values from the top of the stack and divide them; then push the result to the top of the
> stack.

**rem** (opcode: 14, circuit: :pop_push)
> Pop 2 values from the top of the stack and calculate the remain of dividing them; then push the 
> result to the top of the stack.

**mvfr** (opcode: 30, circuit: :reg_push)
> Move from the register r`operand` to the top of the stack.

**mvtr** (opcode: 40, circuit: :pop_reg)
> Move from stack to the register r`operand`.

**incr0, incr1, incr2, incr3** (opcode: 50, 51, 52, 53, circuit: :reg)
> Increment in `operand` count the corresponding register (if no operand increment 1).

**decr0, decr1, decr2, decr3** (opcode: 54, 55, 56, 57, circuit: :reg)
> Decrement in `operand` count the corresponding register (if no operand decrement 1).

**strr0, strr1, strr2, strr3** (opcode: 58, 59, 60, 61, circuit: :reg)
> Store literal `operand` in the corresponding register.

**strmp** (opcode: 62, circuit: :reg)
> Store literal `operand` in the memory pointer.

**incmp** (opcode: 63, circuit: :reg)
> Increment in `operand` count the memory pointer (if no operand increment 1).

**decmp** (opcode: 63, circuit: :reg)
> Decrement in `operand` count the memory pointer (if no operand decrement 1).

**mmts** (opcode: 70, circuit: :mem_push)
> Push to the top of the stack the value in memory pointed by memory pointer. If no `operand` is 
> passed, push only 1 value, if `operand` is passed, push `operand` values from the memory pointer.
```
MEMORY:
 MEMVAL_0, MEMVAL_1, ..., MEMVAL_N 
 |         |              |
 MP        MP+1           MP+N
 
STACK: 
 bottom-> [MEMVAL_0, MEMVAL_1,..., MEMVAL_N] <-top
```
> The philosofy is last read, last pushed. This instruction does not change memory pointer value. 

**stmm** (opcode: 71, circuit: :pop_mem)
> Pop from the in order top to bottom the stack, and write the values in memory address pointed by
> memory pointer. If no `operand` pop and write only 1 element. If `operand` is passed, write in 
> memory with the phylosofy first poped, first wrote. 
```
STACK: 
 bottom-> [VAL_0, VAL_1,..., VAL_N] <-top

MEMORY:
 VAL_N, ..., VAL_1, VAL_0 
 |           |      |
 MP         MP+N-1  MP+N
```

**rxtmp** (opcode: 90, circuit: :reg_reg)
  > 
**rxtr0** (opcode: 91, circuit: :reg_reg)
  > 
**rxtr1** (opcode: 92, circuit: :reg_reg)
  > 
**rxtr2** (opcode: 93, circuit: :reg_reg)
  > 
**rxtr3** (opcode: 94, circuit: :reg_reg)
  > 
**rxtmm** (opcode: 95, circuit: :reg_mem)
  > 
**mmtrx** (opcode: 96, circuit: :mem_reg)
  > 
**jump** (opcode: 100, circuit: :jump)
  > 
**jseq** (opcode: 101, circuit: :pop_jump)
  >
**jsne** (opcode: 102, circuit: :pop_jump)
  >
**jsgt** (opcode: 103, circuit: :pop_jump)
  >
**jsge** (opcode: 104, circuit: :pop_jump)
  >
**jslt** (opcode: 105, circuit: :pop_jump)
  >
**jsle** (opcode: 106, circuit: :pop_jump)
  >
**jsez** (opcode: 107, circuit: :pop_jump)
  > 
**jsnz** (opcode: 108, circuit: :pop_jump)
  > 
**skeq** (opcode: 201, circuit: :pop_jump)
  > 
**skne** (opcode: 202, circuit: :pop_jump)
  > 
**skgt** (opcode: 203, circuit: :pop_jump)
  > 
**skge** (opcode: 204, circuit: :pop_jump)
  > 
**sklt** (opcode: 205, circuit: :pop_jump)
  > 
**skle** (opcode: 206, circuit: :pop_jump)
  > 
























**nop** (type: :jump)
> No operation: just do nothing and move the IP to the next instruction.

**push `value`** (type: :push)
> Push `value` to the stack.

**dup `offset`** (type: :read_push)
> Read the value in the possition `offset` of the stack (starting from the top) and push to the top
> of the stack.

**add** (type: :pop_push)
> Pop 2 values from the top of the stack and add them; then push the result to the top of the stack.

**sub** (type: :pop_push)
> Pop 2 values from the top of the stack and subtract them; then push the result to the top of the
> stack.

**mul** (type: :pop_push)
> Pop 2 values from the top of the stack and multiply them; then push the result to the top of the
> stack.

> Pop 2 values from the top of the stack and divide them; then push the result to the top of the
> stack.

**rem** (type: :pop_push)
> Pop 2 values from the top of the stack and calculate the remain of dividing them; then push the 
> result to the top of the stack.

**jump `offset`** (type: :jump)
> Move the IP to the `current position` + `offset`. 
> Instead of an integer value `offset` can be a label with the form :<lable>. 

**jsez `offset`** (type: :pop_jump)
> Pop 1 values from the top of the stack, compare if it is equal to zero, and if it is true move the IP 
> to `current position` + `offset`.

**jsnz `offset`** (type: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is not equal to zero, and if it is true move the IP 
> to `current position` + `offset`.

**jseq `offset`** (type: :pop_jump)
> Pop 2 values from the top of the stack, compare if they are equals, and if it is true move the IP 
> to `current position` + `offset`.

**jsne `offset`** (type: :pop_jump)
> Pop 2 values from the top of the stack, compare if they are not equals, and if it is true move the IP 
> to `current position` + `offset`.

**jsgt `offset`** (type: :pop_jump)
> Pop 2 values from the top of the stack, compare if the first is greater than the second, 
> and if it is true move the IP to `current position` + `offset`.

**jsge `offset`** (type: :pop_jump)
> Pop 2 values from the top of the stack, compare if the first is greater or equal than the second, 
> and if it is true move the IP to `current position` + `offset`.

**jslt `offset`** (type: :pop_jump)
> Pop 2 values from the top of the stack, compare if the first is lesser than the second, 
> and if it is true move the IP to `current position` + `offset`.

**jsle `offset`** (type: :pop_jump)
> Pop 2 values from the top of the stack, compare ifthe first is lesser or equal than the second, 
> and if it is true move the IP to `current position` + `offset`.

**skeq `value`** (type: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is equal to `value`, and if it is true
> skip the next instruction and follow with the next below.

**skne `value`** (type: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is not equal to `value`, and if it is true 
> skip the next instruction and follow with the next below.

**skgt `value`** (type: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is greater than `value`, if it is true 
> skip the next instruction and follow with the next below.

**skge `value`** (type: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is greater or equal than `value`, if it is true 
> skip the next instruction and follow with the next below.

**sklt `value`** (type: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is lesser than `value`, if it is true 
> skip the next instruction and follow with the next below.

**skle `value`** (type: :pop_jump)
> Pop 1 value from the top of the stack, compare if it is lesser or equal than `value`, if it is true 
> skip the next instruction and follow with the next below.

**mvta** / **mvtb** / **mvtc** / **mvtd** (move to register `x`)
> Move from stack to the corresponding register.

**mvfa** / **mvfb** / **mvfc** / **mvfd** (move from register `x`)
> Move from the corresponding register to the top of the stack.

**inca** / **incb** / **incc** / **incd**
> Increment in `operand` count the corresponding register (if no operand increment 1).

**deca** / **decb** / **decc** / **decd**
> Decrement in `operand` count the corresponding register (if no operand decrement 1).

**stra** / **strb** / **strc** / **strd**
> Store `operand` in the corresponding register.


