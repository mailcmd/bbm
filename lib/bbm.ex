defmodule BBM do
  alias BBM.Machine
  alias BBM.Instruction, as: Inst

  @insts_by_opcode BBM.InstructionsSet.get()
    |> Enum.map(fn %{opcode: opcode} = inst -> {opcode, inst} end)
    |> Enum.into(%{})

  @insts_by_keyword BBM.InstructionsSet.get()
    |> Enum.map(fn %{keyword: keyword} = inst -> {keyword, inst} end)
    |> Enum.into(%{})
  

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
        ["@" <> kw, val] -> store("@" <> kw, String.to_integer(val))
        _ -> :ok
      end
    end)
    
    instructions
    |> Enum.map(fn {inst, idx} ->
      {
        case inst |> String.trim() |> String.split(~r/[\t ]+/) do
          [":" <> _] ->
            %Inst{opcode: @insts_by_keyword["nop"].opcode}
          ["@" <> _, _] ->
            %Inst{opcode: @insts_by_keyword["nop"].opcode}
          [""]->
            %Inst{opcode: @insts_by_keyword["nop"].opcode}
          [kw] ->
            if @insts_by_keyword[kw] == nil do
              raise Machine.CompileError.UnknownInstruction,
                    message: "Unknown instruction in:\n\t#{kw}",
                    line: debug && (idx + 1) || nil
            else
              %Inst{opcode: @insts_by_keyword[kw].opcode}
            end
          [kw, op] ->
            cond do
              @insts_by_keyword[kw] == nil ->
                raise Machine.CompileError.UnknownInstruction,
                      message: "Unknown instruction in:\n\t#{kw} #{op}",
                      line: debug && (idx + 1) || nil
                    
              is_string_integer(op) ->
                %Inst{opcode: @insts_by_keyword[kw].opcode, operand: String.to_integer(op)}
                
              match?(":"<>_, op) and is_integer(recover(op)) ->
                %Inst{opcode: @insts_by_keyword[kw].opcode, operand: recover(op) - idx}
                
              match?("@"<>_, op) and recover(op) ->
                %Inst{opcode: @insts_by_keyword[kw].opcode, operand: recover(op)}
                
              true ->
                raise Machine.CompileError.InvalidOperand,
                      message: "Invalid operand in:\n\t#{kw} #{op}",
                      line: debug && (idx + 1) || nil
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
        raise Machine.CompileError.OpenFileFail,
              message: "Could not open the file '#{filepath}' (#{:file.format_error(reason)})"
    end
  end
  
  ################################################################################################
  ## Run program
  ################################################################################################
  def run(program_machine, opts \\ [])
  def run(program, opts) when not is_struct(program, Machine) do
    %Machine{program: program}
    |> Machine.mem_init()
    |> run(opts)
  end
  def run(%{ip: ip, program: insts} = machine, opts)
      when is_map_key(insts, ip) do
      
    %{^ip => %{opcode: bt, operand: op}} = insts
    inst = @insts_by_opcode[bt]
    
    opts[:debug] == true && bt != 0 &&
      IO.puts("#{inst.keyword} #{op}")
      
    machine = send_to_circuit(@insts_by_opcode[bt], op, machine)
    
    opts[:debug] == true && bt != 0 &&
      IO.puts("  STACK: #{inspect Enum.reverse(machine.stack), charlists: :as_lists}" <>
              "- REGS [#{machine.r0} #{machine.r1} #{machine.r2} #{machine.r3} | mp: #{machine.mp}]"
      )
    
    run(machine, opts)
  end
  def run(machine, _) do
    IO.puts("-- END OF RUN --")
    machine
  end
  
  ################################################################################################
  ## Run instruct
  ################################################################################################
  def send_to_circuit(%{circuit: :jump} = inst, op, %{stack: stack, ip: ip} = machine) do
    %{operation: fun} = inst
    %{machine | ip: apply(fun, [ip, op]), stack: stack}
  end
    
  def send_to_circuit(%{circuit: :push}, op, %{stack: stack, ip: ip} = machine) do
    %{machine | ip: ip + 1, stack: [op | stack]}
  end

  def send_to_circuit(%{circuit: :pop_push} = inst, _op, %{stack: stack, ip: ip} = machine) do
    %{operation: fun, count: pop_c} = inst
    {poped, stack} = pop(stack, pop_c)
    %{machine | ip: ip + 1, stack: push(stack, apply(fun, poped))}
  end
    
  def send_to_circuit(%{circuit: :pop_jump} = inst, op, %{stack: stack, ip: ip} = machine) do
    %{operation: fun, count: pop_c} = inst
    {poped, stack} = pop(stack, pop_c)
    %{machine | ip: apply(fun, [ip, poped, op]), stack: stack}
  end
    
  def send_to_circuit(%{circuit: :read_push} = inst, op, %{stack: stack, ip: ip} = machine) do
    %{operation: fun, count: pop_c} = inst
    {poped, stack} = pop(stack, (op || 0) + 1)
    stack = (Enum.reverse(poped) ++ stack)
    %{machine | ip: ip + 1, stack: push(stack, apply(fun, [poped, pop_c]))}
  end

  def send_to_circuit(%{circuit: :reg_push} = inst, op, %{stack: stack, ip: ip} = machine) do
    %{operation: fun, register: reg} = inst
    reg = op && String.to_atom("r#{op}") || reg
    %{machine | ip: ip + 1, stack: push(stack, apply(fun, [Map.get(machine, reg)]))}
  end

  def send_to_circuit(%{circuit: :pop_reg} = inst, op, %{stack: stack, ip: ip} = machine) do
    %{operation: fun, count: pop_c, register: reg} = inst
    {poped, stack} = pop(stack, pop_c)
    reg = op && String.to_atom("r#{op}") || reg
    machine
    |> Map.put(:ip, ip + 1)
    |> Map.put(:stack, stack)
    |> Map.put(reg, apply(fun, [poped]))
  end

  def send_to_circuit(%{circuit: :reg} = inst, op, %{ip: ip} = machine) do
    %{operation: fun, register: reg} = inst
    machine
    |> Map.put(:ip, ip + 1)
    |> Map.put(reg, apply(fun, [Map.get(machine, reg), op]))
  end

  def send_to_circuit(%{circuit: :reg_reg} = inst, op, %{ip: ip} = machine) do
    %{operation: fun, register: r_to} = inst
    r_from = String.to_atom("r#{op}")
    machine
    |> Map.put(:ip, ip + 1)
    |> Map.put(r_to, apply(fun, [Map.get(machine, r_from)]))
  end

  def send_to_circuit(%{circuit: :reg_mem} = inst, op, %{ip: ip, mp: mp} = machine) do
    %{operation: fun} = inst
    r_from = String.to_atom("r#{op}")
    machine
    |> Map.put(:ip, ip + 1)
    |> Machine.mem_set(mp, apply(fun, [Map.get(machine, r_from)]))
  end

  def send_to_circuit(%{circuit: :mem_reg} = inst, op, %{ip: ip, mp: mp} = machine) do
    %{operation: fun} = inst
    r_to = String.to_atom("r#{op}")
    machine
    |> Map.put(:ip, ip + 1)
    |> Map.put(r_to, apply(fun, [Machine.mem_get(machine, mp, 1)]))
  end

  def send_to_circuit(%{circuit: :mem_push} = inst, op, %{stack: stack, ip: ip, mp: mp} = machine) do
    %{operation: fun} = inst
    mem = Machine.mem_get(machine, mp, (op || 1))
    %{machine | ip: ip + 1, stack: push(stack, apply(fun, [mem]))}
  end

  def send_to_circuit(%{circuit: :pop_mem} = inst, op, %{stack: stack, ip: ip, mp: mp} = machine) do
    %{operation: fun} = inst
    {poped, stack} = pop(stack, (op || 1))
    machine
    |> Map.put(:ip, ip + 1)
    |> Map.put(:stack, stack)
    |> Machine.mem_set(mp, apply(fun, [Enum.reverse(poped)]))
  end
  

  ################################################################################################
  ## Privates
  ################################################################################################
  defp pop(stack, count, acc \\ [])
  defp pop(stack, 0, acc), do: {acc, stack}
  defp pop([a | stack], count, acc) do
    pop(stack, count - 1, [a | acc])
  end
  defp pop([], _count, _) do
    raise Machine.RuntimeError.StackUnderflow,
          message: "There is not enough data in the stack to perform this operation"
  end
  
  defp push(stack, values) do
    List.flatten([values] ++ stack)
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
