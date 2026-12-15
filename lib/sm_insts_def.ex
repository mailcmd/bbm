defmodule SM.InstructionsDefinition do
  def get do
    [
      %SM.Structs.InstDef{
        keyword: "nop",
        bytecode: 0,
        type: :jump,
        pop_count: 0,
        operation: &SM.Structs.InstDef.nxt/2
      },
      
      # Stack
      %SM.Structs.InstDef{
        keyword: "push",
        bytecode: 1,
        type: :push,
        pop_count: 0,
        operation: nil
      },
      %SM.Structs.InstDef{
        keyword: "dup",
        bytecode: 2,
        type: :read_push,
        pop_count: 1,
        operation: &SM.Structs.InstDef.dup/2
      },
      
      # Maths
      %SM.Structs.InstDef{
        keyword: "add",
        bytecode: 10,
        type: :pop_push,
        pop_count: 2,
        operation: &Kernel.+/2
      },
      %SM.Structs.InstDef{
        keyword: "sub",
        bytecode: 11,
        type: :pop_push,
        pop_count: 2,
        operation: &Kernel.-/2
      },
      %SM.Structs.InstDef{
        keyword: "mul",
        bytecode: 12,
        type: :pop_push,
        pop_count: 2,
        operation: &Kernel.*/2
      },
      %SM.Structs.InstDef{
        keyword: "div",
        bytecode: 13,
        type: :pop_push,
        pop_count: 2,
        operation: &Kernel.div/2
      },
      %SM.Structs.InstDef{
        keyword: "rem",
        bytecode: 14,
        type: :pop_push,
        pop_count: 2,
        operation: &Kernel.rem/2
      },
      
      # jump an offest 
      %SM.Structs.InstDef{
        keyword: "jump",
        bytecode: 100,
        type: :jump,
        pop_count: 0,
        operation: &SM.Structs.InstDef.jmp/2
      },
      
      # jumps stack vs stack
      %SM.Structs.InstDef{
        keyword: "jseq",
        bytecode: 101,
        type: :pop_jump,
        pop_count: 2,
        operation: &SM.Structs.InstDef.jeq/3
      },
      %SM.Structs.InstDef{
        keyword: "jsne",
        bytecode: 102,
        type: :pop_jump,
        pop_count: 2,
        operation: &SM.Structs.InstDef.jne/3
      },
      %SM.Structs.InstDef{
        keyword: "jsgt",
        bytecode: 103,
        type: :pop_jump,
        pop_count: 2,
        operation: &SM.Structs.InstDef.jgt/3
      },
      %SM.Structs.InstDef{
        keyword: "jsge",
        bytecode: 104,
        type: :pop_jump,
        pop_count: 2,
        operation: &SM.Structs.InstDef.jge/3
      },
      %SM.Structs.InstDef{
        keyword: "jslt",
        bytecode: 105,
        type: :pop_jump,
        pop_count: 2,
        operation: &SM.Structs.InstDef.jlt/3
      },
      %SM.Structs.InstDef{
        keyword: "jsle",
        bytecode: 106,
        type: :pop_jump,
        pop_count: 2,
        operation: &SM.Structs.InstDef.jle/3
      },
      
      # jumps stack vs zero
      %SM.Structs.InstDef{
        keyword: "jsez",
        bytecode: 107,
        type: :pop_jump,
        pop_count: 1,
        operation: &SM.Structs.InstDef.jez/3
      },
      %SM.Structs.InstDef{
        keyword: "jsnz",
        bytecode: 108,
        type: :pop_jump,
        pop_count: 1,
        operation: &SM.Structs.InstDef.jnz/3
      },
      
      # skip stack vs value
      %SM.Structs.InstDef{
        keyword: "skeq",
        bytecode: 201,
        type: :pop_jump,
        pop_count: 1,
        operation: &SM.Structs.InstDef.skeq/3
      },
      %SM.Structs.InstDef{
        keyword: "skne",
        bytecode: 202,
        type: :pop_jump,
        pop_count: 1,
        operation: &SM.Structs.InstDef.skne/3
      },
      %SM.Structs.InstDef{
        keyword: "skgt",
        bytecode: 203,
        type: :pop_jump,
        pop_count: 1,
        operation: &SM.Structs.InstDef.skgt/3
      },
      %SM.Structs.InstDef{
        keyword: "skge",
        bytecode: 204,
        type: :pop_jump,
        pop_count: 1,
        operation: &SM.Structs.InstDef.skge/3
      },
      %SM.Structs.InstDef{
        keyword: "sklt",
        bytecode: 205,
        type: :pop_jump,
        pop_count: 1,
        operation: &SM.Structs.InstDef.sklt/3
      },
      %SM.Structs.InstDef{
        keyword: "skle",
        bytecode: 206,
        type: :pop_jump,
        pop_count: 1,
        operation: &SM.Structs.InstDef.skle/3
      },
      
    ]    
  end
end
