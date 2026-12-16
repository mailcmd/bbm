defmodule SM do
  alias SM.Structs.Machine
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

  defmodule RuntimeError.StackUnderflow do
    defexception [:message]
  end
  defmodule CompileError.InvalidOperand do
    defexception [:message]
  end
  defmodule CompileError.UnknownInstruction do
    defexception [:message, :line]
    @impl true
    def message(exc) do
      "#{exc.message} " <> (exc.line && "<- line #{exc.line}")
    end
  end
  defmodule CompileError.OpenFileFail do
    defexception [:message]
  end

  ################################################################################################
  ## Public Utils
  ################################################################################################
  

  ################################################################################################
  ## Compile
  ################################################################################################
  def compile(source_code, opts \\ []) do
    debug = opts[:debug] == true
    erase_all()

    instructions = source_code
      |> String.split("\n")
      |> Enum.map(&String.trim/1)
      |> Enum.map(fn
        "#" <> _ -> ""
        ";" <> _ -> ""
        inst -> inst
      end)
      |> Enum.filter(fn s -> debug or s != "" end)
      |> Enum.with_index()
    
    Enum.each(instructions, fn {inst, idx} ->
      case inst |> String.trim() |> String.split(" ") do
        [":" <> kw] -> store(":" <> kw, idx)
        _ -> :ok
      end
    end)
    
    instructions
    |> Enum.map(fn {inst, idx} ->
      {
        case inst |> String.trim() |> String.split(~r/[\t ]+/) do
          [":" <> _] ->
            %Inst{bytecode: @insts_by_keyword["nop"].bytecode}
          [""]->
            %Inst{bytecode: @insts_by_keyword["nop"].bytecode}
          [kw] ->
            if @insts_by_keyword[kw] == nil do
              raise CompileError.UnknownInstruction,
                    message: "Unknown instruction in:\n\t#{kw}",
                    line: debug && (idx + 1) || nil
            else
              %Inst{bytecode: @insts_by_keyword[kw].bytecode}
            end
          [kw, op] ->
            cond do
              @insts_by_keyword[kw] == nil ->
                raise CompileError.UnknownInstruction,
                      message: "Unknown instruction in:\n\t#{kw} #{op}",
                      line: debug && (idx + 1) || nil
                    
              is_string_integer(op) ->
                %Inst{bytecode: @insts_by_keyword[kw].bytecode, operand: String.to_integer(op)}
                
              is_integer(recover(op)) ->
                %Inst{bytecode: @insts_by_keyword[kw].bytecode, operand: recover(op) - idx}
                
              true ->
                raise CompileError.InvalidOperand,
                      message: "Invalid operand in:\n\tline #{idx+1} -> #{kw} #{op}"
            end
        end,
        idx
      }
    end)
    |> Enum.map(fn {inst, idx} -> {idx, inst} end)
    |> Enum.into(%{})
  end
  
  def compile_file(filepath, opts \\ []) do
    case File.read(filepath) do
      {:ok, content} ->
        compile(content, opts)
      {:error, reason} ->
        raise CompileError.OpenFileFail,
              message: "Could not open the file '#{filepath}' (#{:file.format_error(reason)})"
    end
  end
  
  ################################################################################################
  ## Run program
  ################################################################################################
  def run(program_machine, opts \\ [])
  def run(program, opts) when not is_struct(program, Machine) do
    run(%Machine{program: program}, opts)
  end
  def run(%{ip: ip, program: insts} = machine, opts)
      when is_map_key(insts, ip) do
      
    %{^ip => %{bytecode: bt, operand: op}} = insts
    inst = @insts_by_bytecode[bt]
    
    opts[:debug] == true &&
      IO.puts("#{inst.keyword} #{op}")
      
    machine = run_instruc(@insts_by_bytecode[bt], op, machine)
    
    opts[:debug] == true &&
      IO.puts("  STACK: #{inspect Enum.reverse(machine.main_stack), charlists: :as_lists}" <>
              "- REGS [#{machine.ra} #{machine.rb} #{machine.rc} #{machine.rd}]"
      )
    
    run(machine, opts)
  end
  def run(machine, _), do: machine
  
  ################################################################################################
  ## Run instruct
  ################################################################################################
  def run_instruc(%{type: :jump} = inst, op, %{main_stack: stack, ip: ip} = machine) do
    %{operation: fun} = inst
    %{machine | ip: apply(fun, [ip, op]), main_stack: stack}
  end
    
  def run_instruc(%{type: :push}, op, %{main_stack: stack, ip: ip} = machine) do
    %{machine | ip: ip + 1, main_stack: [op | stack]}
  end

  def run_instruc(%{type: :pop_push} = inst, _op, %{main_stack: stack, ip: ip} = machine) do
    %{operation: fun, pop_count: pop_c} = inst
    {poped, stack} = pop(stack, pop_c)
    %{machine | ip: ip + 1, main_stack: List.flatten([apply(fun, poped) | stack])}
  end
    
  def run_instruc(%{type: :pop_jump} = inst, op, %{main_stack: stack, ip: ip} = machine) do
    %{operation: fun, pop_count: pop_c} = inst
    {poped, stack} = pop(stack, pop_c)
    %{machine | ip: apply(fun, [ip, poped, op]), main_stack: stack}
  end
    
  def run_instruc(%{type: :read_push} = inst, op, %{main_stack: stack, ip: ip} = machine) do
    %{operation: fun, pop_count: pop_c} = inst
    {poped, stack} = pop(stack, (op || 0) + 1)
    stack = (Enum.reverse(poped) ++ stack)
    %{machine | ip: ip + 1, main_stack: List.flatten([apply(fun, [poped, pop_c]) | stack])}
  end

  def run_instruc(%{type: :reg_push} = inst, op, %{main_stack: stack, ip: ip} = machine) do
    %{operation: fun, register: reg} = inst
    %{machine | ip: ip + 1, main_stack: List.flatten([apply(fun, [Map.get(machine, reg), op]) | stack])}
  end

  def run_instruc(%{type: :pop_reg} = inst, op, %{main_stack: stack, ip: ip} = machine) do
    %{operation: fun, pop_count: pop_c, register: reg} = inst
    {poped, stack} = pop(stack, pop_c)
    machine
    |> Map.put(:ip, ip + 1)
    |> Map.put(:main_stack, stack)
    |> Map.put(reg, apply(fun, [machine, poped, reg, op]))
  end

  def run_instruc(%{type: :reg} = inst, op, %{ip: ip} = machine) do
    %{operation: fun, register: reg} = inst
    machine
    |> Map.put(:ip, ip + 1)
    |> Map.put(reg, apply(fun, [reg, machine, op]))
  end

  # def run_instruc(%{type: :read_jump} = inst, op, %{main_stack: stack, ip: ip} = machine) do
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
    raise RuntimeError.StackUnderflow,
          message: "There is not enough data in the stack to perform this operation"
  end
  
  defp is_string_integer(str) when is_binary(str) do
    case Integer.parse(str) do
      {_, ""} -> true
      _ -> false
    end
  end
  defp is_string_integer(_), do: false
  
  defp store(key, value) do
    :persistent_term.put({__MODULE__, key}, value)
    :ok
  end
  defp recover(key) do
    :persistent_term.get({__MODULE__, key}, nil)
  end
  # defp erase(key) do
  #   :persistent_term.erase({__MODULE__, key})
  # end
  defp erase_all() do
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
