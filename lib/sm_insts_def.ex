defmodule SM.InstructionsDefinition do
  alias SM.Structs.InstDef
  
  def get do
    [
      %InstDef{
        keyword: "nop",
        bytecode: 0,
        type: :jump,
        pop_count: 0,
        operation: &InstDef.nxt/2
      },
      
      # Stack
      %InstDef{
        keyword: "push",
        bytecode: 1,
        type: :push,
        pop_count: 0,
        operation: nil
      },
      %InstDef{
        keyword: "dup",
        bytecode: 2,
        type: :read_push,
        pop_count: 1,
        operation: &InstDef.dup/2
      },
      
      # Maths
      %InstDef{
        keyword: "add",
        bytecode: 10,
        type: :pop_push,
        pop_count: 2,
        operation: &Kernel.+/2
      },
      %InstDef{
        keyword: "sub",
        bytecode: 11,
        type: :pop_push,
        pop_count: 2,
        operation: &Kernel.-/2
      },
      %InstDef{
        keyword: "mul",
        bytecode: 12,
        type: :pop_push,
        pop_count: 2,
        operation: &Kernel.*/2
      },
      %InstDef{
        keyword: "div",
        bytecode: 13,
        type: :pop_push,
        pop_count: 2,
        operation: &Kernel.div/2
      },
      %InstDef{
        keyword: "rem",
        bytecode: 14,
        type: :pop_push,
        pop_count: 2,
        operation: &Kernel.rem/2
      },
      
      # Moving register --> stack
      %InstDef{
        keyword: "mvfa",
        bytecode: 30,
        type: :reg_push,
        register: :ra,
        operation: &InstDef.mvfr/2
      },
      %InstDef{
        keyword: "mvfb",
        bytecode: 31,
        type: :reg_push,
        register: :rb,
        operation: &InstDef.mvfr/2
      },
      %InstDef{
        keyword: "mvfc",
        bytecode: 32,
        type: :reg_push,
        register: :rc,
        operation: &InstDef.mvfr/2
      },
      %InstDef{
        keyword: "mvfd",
        bytecode: 33,
        type: :reg_push,
        register: :rd,
        operation: &InstDef.mvfr/2
      },

      # Moving stack --> register
      %InstDef{
        keyword: "mvta",
        bytecode: 40,
        type: :pop_reg,
        pop_count: 1,
        register: :ra,
        operation: &InstDef.mvtr/4
      },
      %InstDef{
        keyword: "mvtb",
        bytecode: 41,
        type: :pop_reg,
        pop_count: 1,
        register: :rb,
        operation: &InstDef.mvtr/4
      },
      %InstDef{
        keyword: "mvtc",
        bytecode: 42,
        type: :pop_reg,
        pop_count: 1,
        register: :rc,
        operation: &InstDef.mvtr/4
      },
      %InstDef{
        keyword: "mvtd",
        bytecode: 43,
        type: :pop_reg,
        pop_count: 1,
        register: :rd,
        operation: &InstDef.mvtr/4
      },
      
      # modificate registers
      %InstDef{
        keyword: "inca",
        bytecode: 50,
        type: :reg,
        register: :ra,
        operation: &InstDef.incr/3
      },
      %InstDef{
        keyword: "incb",
        bytecode: 51,
        type: :reg,
        register: :rb,
        operation: &InstDef.incr/3
      },
      %InstDef{
        keyword: "incc",
        bytecode: 52,
        type: :reg,
        register: :rc,
        operation: &InstDef.incr/3
      },
      %InstDef{
        keyword: "incd",
        bytecode: 53,
        type: :reg,
        register: :rd,
        operation: &InstDef.incr/3
      },
      %InstDef{
        keyword: "deca",
        bytecode: 54,
        type: :reg,
        register: :ra,
        operation: &InstDef.decr/3
      },
      %InstDef{
        keyword: "decb",
        bytecode: 55,
        type: :reg,
        register: :rb,
        operation: &InstDef.decr/3
      },
      %InstDef{
        keyword: "decc",
        bytecode: 56,
        type: :reg,
        register: :rc,
        operation: &InstDef.decr/3
      },
      %InstDef{
        keyword: "decd",
        bytecode: 57,
        type: :reg,
        register: :rd,
        operation: &InstDef.decr/3
      },
      %InstDef{
        keyword: "stra",
        bytecode: 58,
        type: :reg,
        register: :ra,
        operation: &InstDef.strr/3
      },
      %InstDef{
        keyword: "strb",
        bytecode: 59,
        type: :reg,
        register: :rb,
        operation: &InstDef.strr/3
      },
      %InstDef{
        keyword: "strc",
        bytecode: 60,
        type: :reg,
        register: :rc,
        operation: &InstDef.strr/3
      },
      %InstDef{
        keyword: "strd",
        bytecode: 61,
        type: :reg,
        register: :rd,
        operation: &InstDef.strr/3
      },
      

      # jump an offest
      %InstDef{
        keyword: "jump",
        bytecode: 100,
        type: :jump,
        pop_count: 0,
        operation: &InstDef.jmp/2
      },
      
      # jumps stack vs stack
      %InstDef{
        keyword: "jseq",
        bytecode: 101,
        type: :pop_jump,
        pop_count: 2,
        operation: &InstDef.jeq/3
      },
      %InstDef{
        keyword: "jsne",
        bytecode: 102,
        type: :pop_jump,
        pop_count: 2,
        operation: &InstDef.jne/3
      },
      %InstDef{
        keyword: "jsgt",
        bytecode: 103,
        type: :pop_jump,
        pop_count: 2,
        operation: &InstDef.jgt/3
      },
      %InstDef{
        keyword: "jsge",
        bytecode: 104,
        type: :pop_jump,
        pop_count: 2,
        operation: &InstDef.jge/3
      },
      %InstDef{
        keyword: "jslt",
        bytecode: 105,
        type: :pop_jump,
        pop_count: 2,
        operation: &InstDef.jlt/3
      },
      %InstDef{
        keyword: "jsle",
        bytecode: 106,
        type: :pop_jump,
        pop_count: 2,
        operation: &InstDef.jle/3
      },
      
      # jumps stack vs zero
      %InstDef{
        keyword: "jsez",
        bytecode: 107,
        type: :pop_jump,
        pop_count: 1,
        operation: &InstDef.jez/3
      },
      %InstDef{
        keyword: "jsnz",
        bytecode: 108,
        type: :pop_jump,
        pop_count: 1,
        operation: &InstDef.jnz/3
      },
      
      # skip stack vs value
      %InstDef{
        keyword: "skeq",
        bytecode: 201,
        type: :pop_jump,
        pop_count: 1,
        operation: &InstDef.skeq/3
      },
      %InstDef{
        keyword: "skne",
        bytecode: 202,
        type: :pop_jump,
        pop_count: 1,
        operation: &InstDef.skne/3
      },
      %InstDef{
        keyword: "skgt",
        bytecode: 203,
        type: :pop_jump,
        pop_count: 1,
        operation: &InstDef.skgt/3
      },
      %InstDef{
        keyword: "skge",
        bytecode: 204,
        type: :pop_jump,
        pop_count: 1,
        operation: &InstDef.skge/3
      },
      %InstDef{
        keyword: "sklt",
        bytecode: 205,
        type: :pop_jump,
        pop_count: 1,
        operation: &InstDef.sklt/3
      },
      %InstDef{
        keyword: "skle",
        bytecode: 206,
        type: :pop_jump,
        pop_count: 1,
        operation: &InstDef.skle/3
      },
      
    ]
  end
end
