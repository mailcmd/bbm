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
        operation: &BBM.Lib.reverse_pipe/1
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
      # Bitwise
      %InstDef{
        keyword: "and",
        opcode: 15,
        circuit: :pop_push,
        count: 2,
        operation: &Bitwise.band/2
      },
      %InstDef{
        keyword: "or",
        opcode: 16,
        circuit: :pop_push,
        count: 2,
        operation: &Bitwise.bor/2
      },
      %InstDef{
        keyword: "xor",
        opcode: 17,
        circuit: :pop_push,
        count: 2,
        operation: &Bitwise.bxor/2
      },
      %InstDef{
        keyword: "not",
        opcode: 18,
        circuit: :pop_push,
        count: 1,
        operation: &Bitwise.bnot/1
      },
      %InstDef{
        keyword: "shl",
        opcode: 19,
        circuit: :pop_push,
        count: 2,
        operation: &Bitwise.<<</2
      },
      %InstDef{
        keyword: "shr",
        opcode: 20,
        circuit: :pop_push,
        count: 2,
        operation: &Bitwise.>>>/2
      },
      
      # Moving register --> stack
      %InstDef{
        keyword: "rx2s",
        opcode: 30,
        circuit: :reg_push,
        operation: &BBM.Lib.mvfr/1
      },
      %InstDef{
        keyword: "mp2s",
        opcode: 31,
        circuit: :reg_push,
        register: :mp,
        operation: &BBM.Lib.mvfr/1
      },

      # Moving stack --> register
      %InstDef{
        keyword: "s2rx",
        opcode: 40,
        circuit: :pop_reg,
        count: 1,
        operation: &BBM.Lib.mvtr/1
      },
      %InstDef{
        keyword: "s2mp",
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
        keyword: "incr4",
        opcode: 54,
        circuit: :reg,
        register: :r4,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "incr5",
        opcode: 55,
        circuit: :reg,
        register: :r5,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "incr6",
        opcode: 56,
        circuit: :reg,
        register: :r6,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "incr7",
        opcode: 57,
        circuit: :reg,
        register: :r7,
        operation: &BBM.Lib.incr/2
      },

      %InstDef{
        keyword: "decr0",
        opcode: 58,
        circuit: :reg,
        register: :r0,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "decr1",
        opcode: 59,
        circuit: :reg,
        register: :r1,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "decr2",
        opcode: 60,
        circuit: :reg,
        register: :r2,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "decr3",
        opcode: 61,
        circuit: :reg,
        register: :r3,
        operation: &BBM.Lib.decr/2
      },

      %InstDef{
        keyword: "decr4",
        opcode: 62,
        circuit: :reg,
        register: :r4,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "decr5",
        opcode: 63,
        circuit: :reg,
        register: :r5,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "decr6",
        opcode: 64,
        circuit: :reg,
        register: :r6,
        operation: &BBM.Lib.decr/2
      },
      %InstDef{
        keyword: "decr7",
        opcode: 65,
        circuit: :reg,
        register: :r7,
        operation: &BBM.Lib.decr/2
      },
      
      
      
      %InstDef{
        keyword: "wrtr0",
        opcode: 66,
        circuit: :reg,
        register: :r0,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "wrtr1",
        opcode: 67,
        circuit: :reg,
        register: :r1,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "wrtr2",
        opcode: 68,
        circuit: :reg,
        register: :r2,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "wrtr3",
        opcode: 69,
        circuit: :reg,
        register: :r3,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "wrtr4",
        opcode: 70,
        circuit: :reg,
        register: :r4,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "wrtr5",
        opcode: 71,
        circuit: :reg,
        register: :r5,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "wrtr6",
        opcode: 72,
        circuit: :reg,
        register: :r6,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "wrtr7",
        opcode: 73,
        circuit: :reg,
        register: :r7,
        operation: &BBM.Lib.strr/2
      },
      
      # memory pointer actions
      %InstDef{
        keyword: "wrtmp",
        opcode: 74,
        circuit: :reg,
        register: :mp,
        operation: &BBM.Lib.strr/2
      },
      %InstDef{
        keyword: "incmp",
        opcode: 75,
        circuit: :reg,
        register: :mp,
        operation: &BBM.Lib.incr/2
      },
      %InstDef{
        keyword: "decmp",
        opcode: 76,
        circuit: :reg,
        register: :mp,
        operation: &BBM.Lib.decr/2
      },
      
      # memory to stack
      %InstDef{
        keyword: "mm2s",
        opcode: 170,
        circuit: :mem_push,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "pmm2s",
        opcode: 172,
        circuit: :mem_push,
        count: 1,
        operation: &BBM.Lib.pipe/1
      },
      # stack to memory
      %InstDef{
        keyword: "s2mm",
        opcode: 171,
        circuit: :pop_mem,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "ps2mm",
        opcode: 173,
        circuit: :pop_mem,
        count: 1,
        operation: &BBM.Lib.pipe/1
      },
      
      # memory to output
      %InstDef{
        keyword: "pmm2out",
        opcode: 80,
        circuit: :mem_out,
        count: 1,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "ppmm2out",
        opcode: 81,
        circuit: :mem_out,
        count: 2,
        operation: &BBM.Lib.pipe/1
      },
      
      # input to memory
      %InstDef{
        keyword: "pin2mm",
        opcode: 82,
        circuit: :in_mem,
        count: 1,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "ppin2mm",
        opcode: 83,
        circuit: :in_mem,
        count: 2,
        operation: &BBM.Lib.pipe/1
      },

      # register to register 
      %InstDef{
        keyword: "rx2r0",
        opcode: 91,
        circuit: :reg_reg,
        register: :r0,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rx2r1",
        opcode: 92,
        circuit: :reg_reg,
        register: :r1,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rx2r2",
        opcode: 93,
        circuit: :reg_reg,
        register: :r2,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rx2r3",
        opcode: 94,
        circuit: :reg_reg,
        register: :r3,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rx2r4",
        opcode: 95,
        circuit: :reg_reg,
        register: :r4,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rx2r5",
        opcode: 96,
        circuit: :reg_reg,
        register: :r5,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rx2r6",
        opcode: 97,
        circuit: :reg_reg,
        register: :r6,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rx2r7",
        opcode: 98,
        circuit: :reg_reg,
        register: :r7,
        operation: &BBM.Lib.pipe/1
      },
      %InstDef{
        keyword: "rx2mp",
        opcode: 99,
        circuit: :reg_reg,
        register: :mp,
        operation: &BBM.Lib.pipe/1
      },
      # pointer to reg
      %InstDef{
        keyword: "mp2rx",
        opcode: 100,
        circuit: :pointer_reg,
        register: :mp,
        operation: &BBM.Lib.pipe/1
      },
      
      #register to memory
      %InstDef{
        keyword: "rx2mm",
        opcode: 110,
        circuit: :reg_mem,
        operation: &BBM.Lib.pipe/1
      },
      
      #memory to register
      %InstDef{
        keyword: "mm2rx",
        opcode: 111,
        circuit: :mem_reg,
        operation: &BBM.Lib.pipe/1
      },

      # jump an offest
      %InstDef{
        keyword: "call",
        opcode: 148,
        circuit: :jump,
        count: -1,
        operation: &BBM.Lib.jmp/2
      },
      %InstDef{
        keyword: "ret",
        opcode: 149,
        circuit: :jump,
        count: 1,
        operation: &BBM.Lib.jmpabs/2
      },
      
      %InstDef{
        keyword: "jump",
        opcode: 150,
        circuit: :jump,
        count: 0,
        operation: &BBM.Lib.jmp/2
      },
      
      # jumps stack vs stack
      %InstDef{
        keyword: "jseq",
        opcode: 151,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jeq/3
      },
      %InstDef{
        keyword: "jsne",
        opcode: 152,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jne/3
      },
      %InstDef{
        keyword: "jsgt",
        opcode: 153,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jgt/3
      },
      %InstDef{
        keyword: "jsge",
        opcode: 154,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jge/3
      },
      %InstDef{
        keyword: "jslt",
        opcode: 155,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jlt/3
      },
      %InstDef{
        keyword: "jsle",
        opcode: 156,
        circuit: :pop_jump,
        count: 2,
        operation: &BBM.Lib.jle/3
      },
      
      # jumps stack vs zero
      %InstDef{
        keyword: "jsez",
        opcode: 157,
        circuit: :pop_jump,
        count: 1,
        operation: &BBM.Lib.jez/3
      },
      %InstDef{
        keyword: "jsnz",
        opcode: 158,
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
