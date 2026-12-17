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
- **:jump**<br>
  `Do not touch the stack, just move ip <operand> offset`  

- **:push**<br>
  `Add operand to stack and move to ip+1`
 
- **:pop_push**<br>
  ```Pop from stack count elements, apply operation and add result to stack; 
  the move to ip+1
  APPLY: operation(poped_value_1, poped_value_2, ..., poped_value_N)```
  
- **:pop_jump**<br>
  `Pop from stack count elements, apply operation to alter ip
  APPLY: operation(ip, [poped_value_1, poped_value_2, ..., poped_value_N], operand)
  
- **:read_push**<br>
  `Read without pop <operand> values of the stack, apply operation to this values and the
  count value, and the add the result to the stack
  APPLY: operation([poped_value_1, poped_value_2, ..., poped_value_N], count)

- **:reg_push**<br>
  `Read the value stored in register  r<operand> or <register>, apply operation, and push 
  the result at the top of the stack
  APPLY: operation(reg_value)

- **:pop_reg**<br>
  `Pop from stack <count> elements, apply operation and store result in register
  APPLY: operation([poped_value_1, poped_value_2, ..., poped_value_N])

- **:reg**<br>
  `Apply operation to <register_value> and store result in <register>
  APPLY: operation(register_value, operand)

- **:reg_reg**<br>
  `Apply operation to <register> value and store result in register <operand>
  APPLY: operation(r1_value)

- **:mem_push**<br>
  `Read <operand> memory element from address pointed by machine.mp, apply operantion and push 
  at the top of the stack.
  APPLY: operation(mem_value)
  
- **:pop_mem**<br>
  `Pop from stack <operand> elements, apply operation and store result in memory address pointed
  by machine.mp.
  APPLY: operation([poped_value_1, poped_value_2, ..., poped_value_N])
  
- **:reg_mem **<br>
  `Apply operation to register r<operand> value and store result in memory address pointed
  by machine.mp.
  APPLY: operation(reg_value)

- **:mem_reg **<br>
  `Read memory element from address pointed by machine.mp, apply operantion and store 
  the result in register r<operand>.
  APPLY: operation(mem_value)


 - *:jump*
    > Do not touch the stack, just move IP to a specific position.
    
 - *:push*
    > Add operand to stack and move to IP + 1.
   
 - *:pop_push*
    > Pop from stack `pop_count` elements, apply `operation`, and add result to stack; then move to 
    > IP + 1. 
    > CALL: operation(poped_value_1, poped_value_2, ..., poped_value_N)
    
 - *:pop_jump*
    > Pop from stack `pop_count` elements and apply `operation` to alter IP.
    > CALL: operation(ip, [poped_value_1, poped_value_2, ..., poped_value_N], operand)
    
 - *:read_push*
    > Read (but not pop) `operand` values from the stack, apply `operation` to this values and the
    > `pop_count` value, and then add the result to the stack.
    > CALL: operation([poped_value_1, poped_value_2, ..., poped_value_N], pop_count)
 
 - *:read_jump*
    > Not implemented yet

 - *:reg_push*
    > Read the value stored in register `register` and push at the top of the stack
    > APPLY: operation(reg_value, operand)

 - *:pop_reg*
    > Pop from stack `pop_count` elements, apply operation and store result in register
    > APPLY: operation(machine, [poped_value_1, poped_value_2, ..., poped_value_N], reg, operand)

 - *:reg*
    > Apply operation using a register and operand, then store result in a register
    > APPLY: operation(machine, reg, operand)


### List of Boboassembler instructions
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

**div** (type: :pop_push)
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


