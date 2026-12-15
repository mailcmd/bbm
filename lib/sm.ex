defmodule SM do
  alias SM.Structs.Program
  alias SM.Structs.Inst

  @insts_by_bytecode SM.InstructionsDefinition.get()
    |> Enum.map(fn %{bytecode: bytecode} = inst -> {bytecode, inst} end)
    |> Enum.into(%{})

  @insts_by_keyword SM.InstructionsDefinition.get()
    |> Enum.map(fn %{keyword: keyword} = inst -> {keyword, inst} end)
    |> Enum.into(%{})
  
  ################################################################################################
  ## Exceptions
  ################################################################################################

  defmodule StackUnderflow do
    defexception [:message]
  end
  defmodule InvalidOperand do
    defexception [:message]
  end
  defmodule UnknownInstruction do
    defexception [:message]
  end


  ################################################################################################
  ## Public Utils
  ################################################################################################
  

  ################################################################################################
  ## Compile
  ################################################################################################
  def compile(source_code) do
    erase_all()
    
    instructions = source_code
      |> String.trim()
      |> String.split("\n")
      |> Enum.filter(fn s -> s != "" end)
      |> Enum.with_index()
    
    Enum.each(instructions, fn {inst, idx} ->
      case inst |> String.trim() |> String.split(" ") do
        [":" <> kw] -> store(":" <> kw, idx)
        _ -> :ok
      end
    end)
    
    %Program{
      instructions: instructions
        |> Enum.map(fn {inst, idx} ->
          {
            case inst |> String.trim() |> String.split(~r/[\t ]+/) do
              [":" <> _] ->
                %Inst{bytecode: @insts_by_keyword["nop"].bytecode}
              [kw] ->
                %Inst{bytecode: @insts_by_keyword[kw].bytecode}
              [kw, op] ->
                cond do
                  @insts_by_keyword[kw] == nil -> 
                    raise UnknownInstruction, 
                          message: "Unknown instruction in:\n\tline #{idx+1} -> #{kw} #{op}"
                  is_string_integer(op) ->
                    %Inst{bytecode: @insts_by_keyword[kw].bytecode, operand: String.to_integer(op)}
                  is_integer(recover(op)) -> 
                    %Inst{bytecode: @insts_by_keyword[kw].bytecode, operand: recover(op) - idx}
                  true -> 
                    raise InvalidOperand, 
                          message: "Invalid operand in:\n\tline #{idx+1} -> #{kw} #{op}"
                end
            end,
            idx
          }
        end)
        |> Enum.map(fn {inst, idx} -> {idx, inst} end)
        |> Enum.into(%{}),
      ip: 0
    }
  end
  
  ################################################################################################
  ## Run program
  ################################################################################################
  def run(program, stack \\ [], opts \\ [])
  def run(%Program{ip: ip, instructions: insts} = program, stack, opts)  when is_map_key(insts, ip) do
    %{^ip => %{bytecode: bt, operand: op}} = insts
    inst = @insts_by_bytecode[bt]
    opts[:debug] == true && 
      IO.puts("#{inst.keyword} #{op}")
    {ip, stack} = run_instruc(@insts_by_bytecode[bt], op, stack, ip)
    opts[:debug] == true && 
      IO.puts("  STACK: #{inspect Enum.reverse(stack), charlists: :as_lists}")
    run(%{program | ip: ip}, stack, opts)
  end
  def run(_, stack, _), do: Enum.reverse(stack)
  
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

  # def run_instruc(%{type: :read_jump} = inst, op, stack, ip) do
  #   %{operation: fun, pop_count: pop_c} = inst
  #   {poped, stack} = pop(stack, op + 1)
  #   stack = (Enum.reverse(poped) ++ stack)
  #   {apply(fun, [ip, poped, op]), stack}
  # end

  ################################################################################################
  ## Privates
  ################################################################################################
  defp pop(stack, count, acc \\ [])
  defp pop(stack, 0, acc), do: {acc, stack}
  defp pop([a | stack], count, acc) do
    pop(stack, count - 1, [a | acc])
  end
  defp pop([], _count, _) do
    raise StackUnderflow, message: "You can not pop data from a empty stack"
  end
  
  def is_string_integer(str) when is_binary(str) do
    case Integer.parse(str) do
      {_, ""} -> true
      _ -> false
    end
  end
  def is_string_integer(_), do: false
  
  def store(key, value) do
    :persistent_term.put({__MODULE__, key}, value)
    :ok
  end
  def recover(key) do
    :persistent_term.get({__MODULE__, key}, nil)
  end
  def erase(key) do
    :persistent_term.erase({__MODULE__, key})
  end
  def erase_all() do
    :persistent_term.get()
    |> Enum.filter(fn
      {{__MODULE__, _}, _} -> true
      _ -> false
    end)
    |> Enum.each(fn {key, _} ->
      :persistent_term.erase({__MODULE__, key})
    end)
  end
  
end
