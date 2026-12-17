defmodule BBM.Instruction do
  defstruct [
    :opcode,
    operand: nil,
  ]
end

defmodule BBM.InstructionDef do
  @moduledoc """
  circuits
   - :jump
      Do not touch the stack, just move ip <operand> offset
      
   - :push
      Add operand to stack and move to ip+1
     
   - :pop_push
      Pop from stack count elements, apply operation and add result to stack; 
      the move to ip+1
      APPLY: operation(poped_value_1, poped_value_2, ..., poped_value_N)
      
   - :pop_jump
      Pop from stack count elements, apply operation to alter ip
      APPLY: operation(ip, [poped_value_1, poped_value_2, ..., poped_value_N], operand)
      
   - :read_push
      Read without pop <operand> values of the stack, apply operation to this values and the
      count value, and the add the result to the stack
      APPLY: operation([poped_value_1, poped_value_2, ..., poped_value_N], count)
   
   - :reg_push
      Read the value stored in register  r<operand> or <register>, apply operation, and push 
      the result at the top of the stack
      APPLY: operation(reg_value)

   - :pop_reg
      Pop from stack <count> elements, apply operation and store result in register
      APPLY: operation([poped_value_1, poped_value_2, ..., poped_value_N])

   - :reg
      Apply operation to <register_value> and store result in <register>
      APPLY: operation(register_value, operand)

   - :reg_reg
      Apply operation to <register> value and store result in register <operand>
      APPLY: operation(r1_value)

   - :mem_push
      Read <operand> memory element from address pointed by machine.mp, apply operantion and push 
      at the top of the stack.
      APPLY: operation(mem_value)
      
   - :pop_mem
      Pop from stack <operand> elements, apply operation and store result in memory address pointed
      by machine.mp.
      APPLY: operation([poped_value_1, poped_value_2, ..., poped_value_N])
      
   - :reg_mem 
      Apply operation to register r<operand> value and store result in memory address pointed
      by machine.mp.
      APPLY: operation(reg_value)
   
   - :mem_reg 
      Read memory element from address pointed by machine.mp, apply operantion and store 
      the result in register r<operand>.
      APPLY: operation(mem_value)

  """
  defstruct [
    :keyword,
    :opcode,
    circuit: nil,
    count: 0,
    register: nil,
    operation: nil
  ]
  
end

defmodule BBM.InstructionsSet do
  alias BBM.InstructionDef, as: InstDef
  
  def get do
    [
      %InstDef{
        keyword: "nop",
        opcode: 0,
        circuit: :jump,
        count: 0,
        operation: &BBM.Lib.nxt/2
      },
      
      # Stack
      %InstDef{
        keyword: "push",
        opcode: 1,
        circuit: :push,
        count: 0,
        operation: nil
      },
      %InstDef{
        keyword: "dup",
        opcode: 2,
        circuit: :read_push,
        count: 1,
        operation: &BBM.Lib.dup/2
      },
      
      # Maths
      %InstDef{
        keyword: "add",
        opcode: 10,
        circuit: :pop_push,
        count: 2,
        operation: &Kernel.+/2
      },
      %InstDef{
        keyword: "sub",
        opcode: 11,
        circuit: :pop_push,
        count: 2,
        operation: &Kernel.-/2
      },
      %InstDef{
        keyword: "mul",
        opcode: 12,
        circuit: :pop_push,
        count: 2,
        operation: &Kernel.*/2
      },
      %InstDef{
        keyword: "div",
        opcode: 13,
        circuit: :pop_push,
        count: 2,
        operation: &Kernel.div/2
      },
      %InstDef{
        keyword: "rem",
        opcode: 14,
        circuit: :pop_push,
        count: 2,
        operation: &Kernel.rem/2
      },
      
      # Moving register --> stack
      %InstDef{
        keyword: "mvfr",
        opcode: 30,
        circuit: :reg_push,
        operation: &BBM.Lib.mvfr/1
      },

      # Moving stack --> register
      %InstDef{
        keyword: "mvtr",
        opcode: 40,
        circuit: :pop_reg,
        count: 1,
        operation: &BBM.Lib.mvtr/1
      },

      # modificate registers
      %InstDef{
        keyword: "inc0",
        opcode: 50,
        circuit: :reg,
        register: :r0,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "inc1",
        opcode: 51,
        circuit: :reg,
        register: :r1,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "inc2",
        opcode: 52,
        circuit: :reg,
        register: :r2,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "inc3",
        opcode: 53,
        circuit: :reg,
        register: :r3,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "dec0",
        opcode: 54,
        circuit: :reg,
        register: :r0,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "dec1",
        opcode: 55,
        circuit: :reg,
        register: :r1,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "dec2",
        opcode: 56,
        circuit: :reg,
        register: :r2,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "dec3",
        opcode: 57,
        circuit: :reg,
        register: :r3,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "str0",
        opcode: 58,
        circuit: :reg,
        register: :r0,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "str1",
        opcode: 59,
        circuit: :reg,
        register: :r1,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "str2",
        opcode: 60,
        circuit: :reg,
        register: :r2,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "str3",
        opcode: 61,
        circuit: :reg,
        register: :r3,
        operation: &BBM.Lib.strr/2
      },
      
      # memory pointer actions
      %InstDef{
        keyword: "strmp",
        opcode: 62,
        circuit: :reg,
        register: :mp,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "incmp",
        opcode: 63,
        circuit: :reg,
        register: :mp,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "decmp",
        opcode: 63,
        circuit: :reg,
        register: :mp,
        operation: &BBM.Lib.decr/2
      },
      
      # memory to stack
      %InstDef{
        keyword: "mmts",
        opcode: 70,
        circuit: :mem_push,
        operation: &BBM.Lib.pipe/1
      },
      # stack to memory
      %InstDef{
        keyword: "stmm",
        opcode: 71,
        circuit: :pop_mem,
        operation: &BBM.Lib.pipe/1
      },

      # copy register to register 
      %InstDef{
        keyword: "rxtmp",
        opcode: 90,
        circuit: :reg_reg,
        register: :mp,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rxtr0",
        opcode: 91,
        circuit: :reg_reg,
        register: :r0,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rxtr1",
        opcode: 92,
        circuit: :reg_reg,
        register: :r1,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rxtr2",
        opcode: 93,
        circuit: :reg_reg,
        register: :r2,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rxtr3",
        opcode: 94,
        circuit: :reg_reg,
        register: :r3,
        operation: &BBM.Lib.pipe/1
      },
      
      #register to memory
      %InstDef{
        keyword: "rxtmm",
        opcode: 95,
        circuit: :reg_mem,
        operation: &BBM.Lib.pipe/1
      },
      
      #register to memory
      %InstDef{
        keyword: "mmtrx",
        opcode: 96,
        circuit: :mem_reg,
        operation: &BBM.Lib.pipe/1
      },

      # jump an offest
      %InstDef{
        keyword: "jump",
        opcode: 100,
        circuit: :jump,
        count: 0,
        operation: &BBM.Lib.jmp/2
      },
      
      # jumps stack vs stack
      %InstDef{
        keyword: "jseq",
        opcode: 101,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jeq/3
      },
      %InstDef{
        keyword: "jsne",
        opcode: 102,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jne/3
      },
      %InstDef{
        keyword: "jsgt",
        opcode: 103,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jgt/3
      },
      %InstDef{
        keyword: "jsge",
        opcode: 104,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jge/3
      },
      %InstDef{
        keyword: "jslt",
        opcode: 105,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jlt/3
      },
      %InstDef{
        keyword: "jsle",
        opcode: 106,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jle/3
      },
      
      # jumps stack vs zero
      %InstDef{
        keyword: "jsez",
        opcode: 107,
        circuit: :pop_jump,
        count: 1,
        operation: &BBM.Lib.jez/3
      },
      %InstDef{
        keyword: "jsnz",
        opcode: 108,
        circuit: :pop_jump,
        count: 1,
        operation: &BBM.Lib.jnz/3
      },
      
      # skip stack vs value
      %InstDef{
        keyword: "skeq",
        opcode: 201,
        circuit: :pop_jump,
        count: 1,
        operation: &BBM.Lib.skeq/3
      },
      %InstDef{
        keyword: "skne",
        opcode: 202,
        circuit: :pop_jump,
        count: 1,
        operation: &BBM.Lib.skne/3
      },
      %InstDef{
        keyword: "skgt",
        opcode: 203,
        circuit: :pop_jump,
        count: 1,
        operation: &BBM.Lib.skgt/3
      },
      %InstDef{
        keyword: "skge",
        opcode: 204,
        circuit: :pop_jump,
        count: 1,
        operation: &BBM.Lib.skge/3
        
      },
      %InstDef{
        keyword: "sklt",
        opcode: 205,
        circuit: :pop_jump,
        count: 1,
        operation: &BBM.Lib.sklt/3
      },
      %InstDef{
        keyword: "skle",
        opcode: 206,
        circuit: :pop_jump,
        count: 1,
        operation: &BBM.Lib.skle/3
      },
      
    ]
  end
end
