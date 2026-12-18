defmodule BBM.Instruction do
  defstruct [
    :opcode,
    operand: nil,
  ]
end

defmodule BBM.InstructionDef do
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
        keyword: "mvfrx",
        opcode: 30,
        circuit: :reg_push,
        operation: &BBM.Lib.mvfr/1
      },
      %InstDef{
        keyword: "mvfmp",
        opcode: 31,
        circuit: :reg_push,
        register: :mp,
        operation: &BBM.Lib.mvfr/1
      },

      # Moving stack --> register
      %InstDef{
        keyword: "mvtrx",
        opcode: 40,
        circuit: :pop_reg,
        count: 1,
        operation: &BBM.Lib.mvtr/1
      },
      %InstDef{
        keyword: "mvtmp",
        opcode: 41,
        circuit: :pop_reg,
        register: :mp,
        count: 1,
        operation: &BBM.Lib.mvtr/1
      },

      # modificate registers
      %InstDef{
        keyword: "incr0",
        opcode: 50,
        circuit: :reg,
        register: :r0,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "incr1",
        opcode: 51,
        circuit: :reg,
        register: :r1,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "incr2",
        opcode: 52,
        circuit: :reg,
        register: :r2,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "incr3",
        opcode: 53,
        circuit: :reg,
        register: :r3,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "decr0",
        opcode: 54,
        circuit: :reg,
        register: :r0,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "decr1",
        opcode: 55,
        circuit: :reg,
        register: :r1,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "decr2",
        opcode: 56,
        circuit: :reg,
        register: :r2,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "decr3",
        opcode: 57,
        circuit: :reg,
        register: :r3,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "strr0",
        opcode: 58,
        circuit: :reg,
        register: :r0,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "strr1",
        opcode: 59,
        circuit: :reg,
        register: :r1,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "strr2",
        opcode: 60,
        circuit: :reg,
        register: :r2,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "strr3",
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
        opcode: 64,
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
      # memory to stack 
      %InstDef{
        keyword: "pmmts",
        opcode: 72,
        circuit: :mem_push,
        count: 1,
        operation: &BBM.Lib.pipe/1
      },
      # stack to memory
      %InstDef{
        keyword: "pstmm",
        opcode: 73,
        circuit: :pop_mem,
        count: 1,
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
