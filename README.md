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

**decmp** (opcode: 63, circuit: :reg)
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

**mmtrx** (opcode: 96, circuit: :mem_reg)
> Copy the value in memory pointed by memory pointer to the register r<operand>.

**mmts** (opcode: 70, circuit: :mem_push)
> Push to the top of the stack the value in memory pointed by memory pointer. If no `operand` is 
> passed, push only 1 value, if `operand` is passed, push `operand` values from the memory pointer.
> As result mem[mp] is at the bottom of the stack and mem[mp+`operand`-1] is on top.
> This instruction does not change memory pointer value. 

**mul** (opcode: 12, circuit: :pop_push)
> Pop 2 values from the top of the stack and multiply them; then push the result to the top of the
> stack.

**mpts** (opcode: 31, circuit: :reg_push)
> Push memory pointer value to the top of the stack.

**nop** (opcode: 0, circuit: :jump)
> No operation: just do nothing and move the IP to the next instruction.

**pmmts** (opcode: 72, circuit: :mem_push)
> Same as `mmts` but getting previously the count of element to transfer from the stack instead
> of `oeprand`. 

**pstmm** (opcode: 73, circuit: :pop_mem)
> Same as `stmm` but getting previously the count of element to transfer from the stack instead
> of `oeprand`. 

**push** (opcode: 1, circuit: :push)
> Push `value` to the stack.

**rem** (opcode: 14, circuit: :pop_push)
> Pop 2 values from the top of the stack and calculate the remain of dividing them; then push the 
> result to the top of the stack.

**rxtmm** (opcode: 95, circuit: :reg_mem)
> Write the value of register r<operand> to the memory address pointed by memory pointer.

**rxtmp** (opcode: 90, circuit: :reg_reg)
> Copy the value of register r<operand> to the memory pointer.

**rxtr0** (opcode: 91, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r0.

**rxtr1** (opcode: 92, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r1.

**rxtr2** (opcode: 93, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r2.

**rxtr3** (opcode: 94, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r3.

**rxts** (opcode: 30, circuit: :reg_push)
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

**stmm** (opcode: 71, circuit: :pop_mem)
> Pop from the in order top to bottom the stack, and write the values in memory address pointed by
> memory pointer. If no `operand` pop and write only 1 element. If `operand` is passed, write in 
> memory so that the top-of-stack value goes to `mem[mp+operand-1]` and the bottom-of-popped-block 
> goes to `mem[mp]`. 
> This instruction does not change memory pointer value. 

**stmp** (opcode: 41, circuit: :pop_reg)
> Move from stack to the memory pointer.

**strmp** (opcode: 62, circuit: :reg)
> Store literal `operand` in the memory pointer.

**strx** (opcode: 40, circuit: :pop_reg)
> Move from stack to the register r`operand`.

**wrtr0, wrtr1, wrtr2, wrtr3** (opcode: 58, 59, 60, 61, circuit: :reg)
> Store literal `operand` in the corresponding register.

**sub** (opcode: 11, circuit: :pop_push)
> Pop 2 values from the top of the stack and subtract them; then push the result to the top of the
> stack.


#### Sorted by circuit

##### Circuit :jump
**jump** (opcode: 100, circuit: :jump)
> Move the IP to the `current position` + `offset`. 
> Instead of an integer value, `offset` can be a label with the form :<lable>. 

**nop** (opcode: 0, circuit: :jump)
> No operation: just do nothing and move the IP to the next instruction.

##### Circuit :mem_push
**mmts** (opcode: 70, circuit: :mem_push)
> Push to the top of the stack the value in memory pointed by memory pointer. If no `operand` is 
> passed, push only 1 value, if `operand` is passed, push `operand` values from the memory pointer.
> As result mem[mp] is at the bottom of the stack and mem[mp+`operand`-1] is on top.
> This instruction does not change memory pointer value. 

**pmmts** (opcode: 72, circuit: :mem_push)
> Same as `mmts` but getting previously the count of element to transfer from the stack instead
> of `oeprand`. 

##### Circuit :mem_reg
**mmtrx** (opcode: 96, circuit: :mem_reg)
> Copy the value in memory pointed by memory pointer to the register r<operand>.

##### Circuit :pop_jump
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

##### Circuit :pop_mem
**pstmm** (opcode: 73, circuit: :pop_mem)
> Same as `stmm` but getting previously the count of element to transfer from the stack instead
> of `oeprand`. 

**stmm** (opcode: 71, circuit: :pop_mem)
> Pop from the in Sorted top to bottom the stack, and write the values in memory address pointed by
> memory pointer. If no `operand` pop and write only 1 element. If `operand` is passed, write in 
> memory so that the top-of-stack value goes to `mem[mp+operand-1]` and the bottom-of-popped-block 
> goes to `mem[mp]`. 
> This instruction does not change memory pointer value. 

##### Circuit :pop_push
**add** (opcode: 10, circuit: :pop_push)
> Pop 2 values from the top of the stack and add them; then push the result to the top of the stack.

**div** (opcode: 13, circuit: :pop_push)
> Pop 2 values from the top of the stack and divide them; then push the result to the top of the
> stack.

**mul** (opcode: 12, circuit: :pop_push)
> Pop 2 values from the top of the stack and multiply them; then push the result to the top of the
> stack.

**rem** (opcode: 14, circuit: :pop_push)
> Pop 2 values from the top of the stack and calculate the remain of dividing them; then push the 
> result to the top of the stack.

**sub** (opcode: 11, circuit: :pop_push)
> Pop 2 values from the top of the stack and subtract them; then push the result to the top of the
> stack.

##### Circuit :pop_reg
**mvtrx** (opcode: 40, circuit: :pop_reg)
> Move from stack to the register r`operand`.

**mvtrx** (opcode: 41, circuit: :pop_reg)
> Move from stack to the memory pointer.

##### Circuit :push
**push** (opcode: 1, circuit: :push)
> Push `value` to the stack.

##### Circuit :read_push
**dup** (opcode: 2, circuit: :read_push)
> Read the value in the possition `offset` of the stack (starting from the top) and push to the top
> of the stack.

##### Circuit :reg
**decmp** (opcode: 63, circuit: :reg)
> Decrement in `operand` count the memory pointer (if no operand decrement 1).

**decr0, decr1, decr2, decr3** (opcode: 54, 55, 56, 57, circuit: :reg)
> Decrement in `operand` count the corresponding register (if no operand decrement 1).

**incmp** (opcode: 63, circuit: :reg)
> Increment in `operand` count the memory pointer (if no operand increment 1).

**incr0, incr1, incr2, incr3** (opcode: 50, 51, 52, 53, circuit: :reg)
> Increment in `operand` count the corresponding register (if no operand increment 1).

**strmp** (opcode: 62, circuit: :reg)
> Store literal `operand` in the memory pointer.

**strr0, strr1, strr2, strr3** (opcode: 58, 59, 60, 61, circuit: :reg)
> Store literal `operand` in the corresponding register.

##### Circuit :reg_mem
**rxtmm** (opcode: 95, circuit: :reg_mem)
> Write the value of register r<operand> to the memory address pointed by memory pointer.

##### Circuit :reg_push
**mpts** (opcode: 31, circuit: :reg_push)
> Move memory pointer value to the top of the stack.

**rxts** (opcode: 30, circuit: :reg_push)
> Move from the register r`operand` to the top of the stack.

##### Circuit :reg_reg
**rxtmp** (opcode: 90, circuit: :reg_reg)
> Copy the value of register r<operand> to the memory pointer.

**rxtr0** (opcode: 91, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r0.

**rxtr1** (opcode: 92, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r1.

**rxtr2** (opcode: 93, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r2.

**rxtr3** (opcode: 94, circuit: :reg_reg)
> Copy the value of register r<operand> to the register r3.





**add** (opcode: 10, circuit: :pop_push)
**decmp** (opcode: 63, circuit: :reg)
**decr0, decr1, decr2, decr3** (opcode: 54, 55, 56, 57, circuit: :reg)
**div** (opcode: 13, circuit: :pop_push)
**dup** (opcode: 2, circuit: :read_push)
**incmp** (opcode: 63, circuit: :reg)
**incr0, incr1, incr2, incr3** (opcode: 50, 51, 52, 53, circuit: :reg)
**jseq** (opcode: 101, circuit: :pop_jump)
**jsez** (opcode: 107, circuit: :pop_jump)
**jsge** (opcode: 104, circuit: :pop_jump)
**jsgt** (opcode: 103, circuit: :pop_jump)
**jsle** (opcode: 106, circuit: :pop_jump)
**jslt** (opcode: 105, circuit: :pop_jump)
**jsne** (opcode: 102, circuit: :pop_jump)
**jsnz** (opcode: 108, circuit: :pop_jump)
**jump** (opcode: 100, circuit: :jump)
**mm2rx** (opcode: 96, circuit: :mem_reg)
**mm2s** (opcode: 70, circuit: :mem_push)
**mul** (opcode: 12, circuit: :pop_push)
**mp2s** (opcode: 31, circuit: :reg_push)
**nop** (opcode: 0, circuit: :jump)
**pmm2s** (opcode: 72, circuit: :mem_push)
**ps2mm** (opcode: 73, circuit: :pop_mem)
**push** (opcode: 1, circuit: :push)
**rem** (opcode: 14, circuit: :pop_push)
**rx2mm** (opcode: 95, circuit: :reg_mem)
**rx2mp** (opcode: 90, circuit: :reg_reg)
**rx2r0** (opcode: 91, circuit: :reg_reg)
**rx2r1** (opcode: 92, circuit: :reg_reg)
**rx2r2** (opcode: 93, circuit: :reg_reg)
**rx2r3** (opcode: 94, circuit: :reg_reg)
**rx2s** (opcode: 30, circuit: :reg_push)
**skeq** (opcode: 201, circuit: :pop_jump)
**skge** (opcode: 204, circuit: :pop_jump)
**skgt** (opcode: 203, circuit: :pop_jump)
**skle** (opcode: 206, circuit: :pop_jump)
**sklt** (opcode: 205, circuit: :pop_jump)
**skne** (opcode: 202, circuit: :pop_jump)
**s2mm** (opcode: 71, circuit: :pop_mem)
**s2mp** (opcode: 41, circuit: :pop_reg)
**wrtmp** (opcode: 62, circuit: :reg)
**s2rx** (opcode: 40, circuit: :pop_reg)
**wrtr0, wrtr1, wrtr2, wrtr3** (opcode: 58, 59, 60, 61, circuit: :reg)
**sub** (opcode: 11, circuit: :pop_push)