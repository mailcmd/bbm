defmodule SM do

  alias SM.Structs.InstDef
  alias SM.Structs.Program
  alias SM.Structs.Inst

  @inst_by_bytecode %{
    0 => %InstDef{
      keyword: "nop",
      bytecode: 0,
      type: :jump,
      operation: &InstDef.nxt/2
    },
    1 => %InstDef{
      keyword: "push",
      bytecode: 1,
      type: :push
    },
    2 => %InstDef{
      keyword: "add",
      bytecode: 2,
      pop_count: 2,
      type: :pop_push,
      operation: &Kernel.+/2
    },
    3 => %InstDef{
      keyword: "sub",
      bytecode: 3,
      pop_count: 2,
      type: :pop_push,
      operation: &Kernel.-/2
    },
    4 => %InstDef{
      keyword: "jmp",
      bytecode: 4,
      type: :jump,
      operation: &InstDef.jmp/2
    },
    5 => %InstDef{
      keyword: "jeq",
      bytecode: 5,
      pop_count: 2,
      type: :pop_jump,
      operation: &InstDef.jeq/3
    },
    6 => %InstDef{
      keyword: "jne",
      bytecode: 6,
      pop_count: 2,
      type: :pop_jump,
      operation: &InstDef.jne/3
    },
    7 => %InstDef{
      keyword: "jez",
      bytecode: 7,
      pop_count: 1,
      type: :pop_jump,
      operation: &InstDef.jez/3
    },
    8 => %InstDef{
      keyword: "jnz",
      bytecode: 7,
      pop_count: 1,
      type: :pop_jump,
      operation: &InstDef.jnz/3
    },
    9 => %InstDef{
      keyword: "dup",
      bytecode: 9,
      pop_count: 1,
      type: :read_push,
      operation: &InstDef.dup/2
    }
  }
  
  @inst_by_keyword Enum.map(@inst_by_bytecode, fn {_, %{keyword: kw} = inst} -> 
    {kw, inst}
  end)
  |> Enum.into(%{})
  
  ################################################################################################
  # Run program
  def compile(source_code) do
    %Program{
      instructs: source_code
        |> String.trim()
        |> String.split("\n")
        |> Enum.filter(fn s -> s != "" end)
        |> Enum.map(fn inst -> 
          case inst |> String.trim() |> String.split(" ") do
            [kw, op] -> 
              %Inst{bytecode: @inst_by_keyword[kw].bytecode, operand: String.to_integer(op)}
            [kw] -> 
              %Inst{bytecode: @inst_by_keyword[kw].bytecode}
          end
        end)
        |> Enum.with_index()
        |> Enum.map(fn {inst, idx} -> {idx, inst} end) 
        |> Enum.into(%{}),
      ip: 0
    }
  end
  


  ################################################################################################
  # Run program
  def run(program, stack \\ [])
  def run(%Program{ip: ip, instructs: insts} = program, stack)  when is_map_key(insts, ip) do
    %{^ip => %{bytecode: bt, operand: op}} = insts
    inst = @inst_by_bytecode[bt]
    IO.puts "#{inst.keyword} #{op}"
    {ip, stack} = run_instruc(@inst_by_bytecode[bt], op, stack, ip)
    IO.puts "  STACK: #{inspect Enum.reverse(stack), charlists: :as_lists}"
    Process.sleep(1000)
    run(%{program | ip: ip}, stack)
  end
  def run(_program, stack), do: Enum.reverse(stack)
  
  ################################################################################################
  # Run instruct
  def run_instruc(%{type: :jump} = inst, op, stack, ip) do 
    %{operation: fun} = inst
    {apply(fun, [ip, op]), stack}
  end
    
  def run_instruc(%{type: :push}, op, stack, ip) do 
    {ip + 1, [op | stack]}
  end

  def run_instruc(%{type: :pop_push} = inst, _op, stack, ip) do 
    %{operation: fun, pop_count: pop_c} = inst
    {poped, stack} = pop(stack, pop_c)
    {ip + 1, List.flatten([apply(fun, poped) | stack])}
  end
    
  def run_instruc(%{type: :pop_jump} = inst, op, stack, ip) do 
    %{operation: fun, pop_count: pop_c} = inst
    {poped, stack} = pop(stack, pop_c)
    {apply(fun, [ip, poped, op]), stack}
  end
    
  def run_instruc(%{type: :read_push} = inst, op, stack, ip) do 
    %{operation: fun, pop_count: pop_c} = inst
    {poped, stack} = pop(stack, op + 1) 
    stack = (Enum.reverse(poped) ++ stack)
    {ip + 1, List.flatten([apply(fun, [poped, pop_c]) | stack])}
  end
  ################################################################################################
  ## Privates
  ################################################################################################
  
  defp pop(stack, count, acc \\ [])
  defp pop(stack, 0, acc), do: {acc, stack}
  defp pop([a | stack], count, acc) do
    pop(stack, count - 1, [a | acc]) 
  end
  
end
