defmodule BBM.Instruction do
  defstruct [
    :opcode,
    operand: nil,
  ]
end

defmodule BBM.InstructionDef do
  @moduledoc """
  Types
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
      Read the value stored in register <reg> and push at the top of the stack
      APPLY: operation(reg_value, operand)

   - :pop_reg
      Pop from stack <count> elements, apply operation and store result in register
      APPLY: operation(machine, [poped_value_1, poped_value_2, ..., poped_value_N], reg, operand)

   - :reg
      Apply operation and store result in register
      APPLY: operation(machine, reg, operand)

   - :mem_push
      Read <operand> memory element from address pointed by machine.mp, apply operantion and push 
      at the top of the stack.
      APPLY: operation(mem_value)
      
   - :pop_mem
      Pop from stack <operand> elements, apply operation and store result in memory address pointed
      by machine.mp.
      APPLY: operation([poped_value_1, poped_value_2, ..., poped_value_N])
      

   - :read_jump
      Not implemented yet
  
  """
  defstruct [
    :keyword,
    :opcode,
    type: nil,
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
        type: :jump,
        count: 0,
        operation: &BBM.Lib.nxt/2
      },
      
      # Stack
      %InstDef{
        keyword: "push",
        opcode: 1,
        type: :push,
        count: 0,
        operation: nil
      },
      %InstDef{
        keyword: "dup",
        opcode: 2,
        type: :read_push,
        count: 1,
        operation: &BBM.Lib.dup/2
      },
      
      # Maths
      %InstDef{
        keyword: "add",
        opcode: 10,
        type: :pop_push,
        count: 2,
        operation: &Kernel.+/2
      },
      %InstDef{
        keyword: "sub",
        opcode: 11,
        type: :pop_push,
        count: 2,
        operation: &Kernel.-/2
      },
      %InstDef{
        keyword: "mul",
        opcode: 12,
        type: :pop_push,
        count: 2,
        operation: &Kernel.*/2
      },
      %InstDef{
        keyword: "div",
        opcode: 13,
        type: :pop_push,
        count: 2,
        operation: &Kernel.div/2
      },
      %InstDef{
        keyword: "rem",
        opcode: 14,
        type: :pop_push,
        count: 2,
        operation: &Kernel.rem/2
      },
      
      # Moving register --> stack
      %InstDef{
        keyword: "mvfa",
        opcode: 30,
        type: :reg_push,
        register: :ra,
        operation: &BBM.Lib.mvfr/2
      },
      %InstDef{
        keyword: "mvfb",
        opcode: 31,
        type: :reg_push,
        register: :rb,
        operation: &BBM.Lib.mvfr/2
      },
      %InstDef{
        keyword: "mvfc",
        opcode: 32,
        type: :reg_push,
        register: :rc,
        operation: &BBM.Lib.mvfr/2
      },
      %InstDef{
        keyword: "mvfd",
        opcode: 33,
        type: :reg_push,
        register: :rd,
        operation: &BBM.Lib.mvfr/2
      },

      # Moving stack --> register
      %InstDef{
        keyword: "mvta",
        opcode: 40,
        type: :pop_reg,
        count: 1,
        register: :ra,
        operation: &BBM.Lib.mvtr/4
      },
      %InstDef{
        keyword: "mvtb",
        opcode: 41,
        type: :pop_reg,
        count: 1,
        register: :rb,
        operation: &BBM.Lib.mvtr/4
      },
      %InstDef{
        keyword: "mvtc",
        opcode: 42,
        type: :pop_reg,
        count: 1,
        register: :rc,
        operation: &BBM.Lib.mvtr/4
      },
      %InstDef{
        keyword: "mvtd",
        opcode: 43,
        type: :pop_reg,
        count: 1,
        register: :rd,
        operation: &BBM.Lib.mvtr/4
      },
      
      # modificate registers
      %InstDef{
        keyword: "inca",
        opcode: 50,
        type: :reg,
        register: :ra,
        operation: &BBM.Lib.incr/3
      },
      %InstDef{
        keyword: "incb",
        opcode: 51,
        type: :reg,
        register: :rb,
        operation: &BBM.Lib.incr/3
      },
      %InstDef{
        keyword: "incc",
        opcode: 52,
        type: :reg,
        register: :rc,
        operation: &BBM.Lib.incr/3
      },
      %InstDef{
        keyword: "incd",
        opcode: 53,
        type: :reg,
        register: :rd,
        operation: &BBM.Lib.incr/3
      },
      %InstDef{
        keyword: "deca",
        opcode: 54,
        type: :reg,
        register: :ra,
        operation: &BBM.Lib.decr/3
      },
      %InstDef{
        keyword: "decb",
        opcode: 55,
        type: :reg,
        register: :rb,
        operation: &BBM.Lib.decr/3
      },
      %InstDef{
        keyword: "decc",
        opcode: 56,
        type: :reg,
        register: :rc,
        operation: &BBM.Lib.decr/3
      },
      %InstDef{
        keyword: "decd",
        opcode: 57,
        type: :reg,
        register: :rd,
        operation: &BBM.Lib.decr/3
      },
      %InstDef{
        keyword: "stra",
        opcode: 58,
        type: :reg,
        register: :ra,
        operation: &BBM.Lib.strr/3
      },
      %InstDef{
        keyword: "strb",
        opcode: 59,
        type: :reg,
        register: :rb,
        operation: &BBM.Lib.strr/3
      },
      %InstDef{
        keyword: "strc",
        opcode: 60,
        type: :reg,
        register: :rc,
        operation: &BBM.Lib.strr/3
      },
      %InstDef{
        keyword: "strd",
        opcode: 61,
        type: :reg,
        register: :rd,
        operation: &BBM.Lib.strr/3
      },
      
      # memory actions
      %InstDef{
        keyword: "setmp",
        opcode: 62,
        type: :reg,
        register: :mp,
        operation: &BBM.Lib.strr/3
      },
      %InstDef{
        keyword: "incmp",
        opcode: 63,
        type: :reg,
        register: :mp,
        operation: &BBM.Lib.incr/3
      },
      %InstDef{
        keyword: "decmp",
        opcode: 63,
        type: :reg,
        register: :mp,
        operation: &BBM.Lib.decr/3
      },
      # bulk memory to stack
      %InstDef{
        keyword: "mmts",
        opcode: 70,
        type: :mem_push,
        operation: &BBM.Lib.pipe/1
      },
      # bulk stack to memory
      %InstDef{
        keyword: "stmm",
        opcode: 71,
        type: :pop_mem,
        operation: &BBM.Lib.pipe/1
      },


      # jump an offest
      %InstDef{
        keyword: "jump",
        opcode: 100,
        type: :jump,
        count: 0,
        operation: &BBM.Lib.jmp/2
      },
      
      # jumps stack vs stack
      %InstDef{
        keyword: "jseq",
        opcode: 101,
        type: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jeq/3
      },
      %InstDef{
        keyword: "jsne",
        opcode: 102,
        type: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jne/3
      },
      %InstDef{
        keyword: "jsgt",
        opcode: 103,
        type: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jgt/3
      },
      %InstDef{
        keyword: "jsge",
        opcode: 104,
        type: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jge/3
      },
      %InstDef{
        keyword: "jslt",
        opcode: 105,
        type: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jlt/3
      },
      %InstDef{
        keyword: "jsle",
        opcode: 106,
        type: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jle/3
      },
      
      # jumps stack vs zero
      %InstDef{
        keyword: "jsez",
        opcode: 107,
        type: :pop_jump,
        count: 1,
        operation: &BBM.Lib.jez/3
      },
      %InstDef{
        keyword: "jsnz",
        opcode: 108,
        type: :pop_jump,
        count: 1,
        operation: &BBM.Lib.jnz/3
      },
      
      # skip stack vs value
      %InstDef{
        keyword: "skeq",
        opcode: 201,
        type: :pop_jump,
        count: 1,
        operation: &BBM.Lib.skeq/3
      },
      %InstDef{
        keyword: "skne",
        opcode: 202,
        type: :pop_jump,
        count: 1,
        operation: &BBM.Lib.skne/3
      },
      %InstDef{
        keyword: "skgt",
        opcode: 203,
        type: :pop_jump,
        count: 1,
        operation: &BBM.Lib.skgt/3
      },
      %InstDef{
        keyword: "skge",
        opcode: 204,
        type: :pop_jump,
        count: 1,
        operation: &BBM.Lib.skge/3
        
      },
      %InstDef{
        keyword: "sklt",
        opcode: 205,
        type: :pop_jump,
        count: 1,
        operation: &BBM.Lib.sklt/3
      },
      %InstDef{
        keyword: "skle",
        opcode: 206,
        type: :pop_jump,
        count: 1,
        operation: &BBM.Lib.skle/3
      },
      
    ]
  end
end
