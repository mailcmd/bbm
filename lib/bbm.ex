defmodule BBM.Macros do
  defmacro defcircuit(circuit_name, do: block) do
    quote do 
      def send_to_circuit(%{circuit: unquote(circuit_name)} = var!(instruction), var!(operand), var!(machine)) do
        _ = var!(instruction)
        _ = var!(operand)
        unquote(block)
      end
    end
  end
end

defmodule BBM do
  import BBM.Macros
  alias BBM.Machine
  alias BBM.Instruction, as: Inst

  @instruction_set BBM.InstructionsSet.get()
  @opcodes Enum.map(@instruction_set, fn i -> i.opcode end)  
  
  if @opcodes != Enum.uniq(@opcodes) do
    raise "INSTRUCION SET FAIL, EXISTS REPEATED OPCODES!!!!"
  end

  @insts_by_opcode @instruction_set
    |> Enum.map(fn %{opcode: opcode} = inst -> {opcode, inst} end)
    |> Enum.into(%{})

  @insts_by_keyword @instruction_set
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
        ";" <> _ -> ""
        inst -> String.replace(inst, ~r/(.+?);[^"]*/, "\\1")  #"
      end)
      |> Enum.filter(fn s -> debug or s != "" end)
      |> Enum.with_index()
    
    Enum.each(instructions, fn {inst, idx} ->
      [h | t] = inst |> String.trim() |> String.split(~r/[\t ]+/) 
      case [h, Enum.join(t, " ")] do
        [":" <> kw, ""] -> store(":" <> kw, idx)
        ["@" <> kw, <<?">> <> val] -> store("@" <> kw, literal_string_to_list(<<?">> <> val))
        ["@" <> kw, <<?[>> <> val] -> store("@" <> kw, literal_string_to_list(<<?[>> <> val))
        ["@" <> kw, val] -> store("@" <> kw, String.to_integer(val))
        _ -> :ok
      end
    end)
    
    instructions
    |> Enum.map(fn {inst, idx} ->
      [h | t] = inst |> String.trim() |> String.split(~r/[\t ]+/) 
      {
        case [h, Enum.join(t, " ")] do
          [":" <> _, ""] ->
            %Inst{opcode: @insts_by_keyword["nop"].opcode}
          ["@" <> _, _] ->
            %Inst{opcode: @insts_by_keyword["nop"].opcode}
          ["", ""]->
            %Inst{opcode: @insts_by_keyword["nop"].opcode}
          [kw, ""] ->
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

              # operand is a integer                    
              is_string_integer(op) ->
                %Inst{opcode: @insts_by_keyword[kw].opcode, operand: to_integer(op)}
              
              # operand is a label  
              match?(":"<>_, op) and is_integer(recover(op)) ->
                %Inst{opcode: @insts_by_keyword[kw].opcode, operand: recover(op) - idx}
              
              # operand is a constant
              match?("@"<>_, op) and recover(op) ->
                %Inst{opcode: @insts_by_keyword[kw].opcode, operand: recover(op)}
              
              # operand is a port
              # match?("$"<>_, op) ->
              #   %Inst{opcode: @insts_by_keyword[kw].opcode, operand: String.slice(op, 1..-1//1)}
              
              # operand is length operator
              match?("#"<>_, op) and ("@" |> Kernel.<>(String.slice(op, 1..-1//1)) |> recover()) ->
                %Inst{
                  opcode: @insts_by_keyword[kw].opcode, 
                  operand: "@" 
                    |> Kernel.<>(String.slice(op, 1..-1//1)) 
                    |> recover() 
                    |> BBM.Lib.flatten() 
                    |> length()
                }
              
              # operand is literal string  
              String.match?(op, ~r/^".+"$/) -> 
                %Inst{
                  opcode: @insts_by_keyword[kw].opcode, 
                  operand: literal_string_to_list(op)
                }
            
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
    %Machine{program: program, steps_counter: 0}
    |> Machine.mem_init()
    |> Machine.set_connections(opts[:connections])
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
              "- POINTERS: #{inspect Enum.reverse(machine.pointers_stack), charlists: :as_lists}" <>
              "- REGS [#{machine.r0} #{machine.r1} #{machine.r2} #{machine.r3} #{machine.r4} #{machine.r5} #{machine.r6} #{machine.r7} | mp: #{machine.mp}] " <>
              "- MEM: #{machine.memory |> ArrayHelper.slice(0, 15) |> :array.to_orddict() |> Enum.filter(fn {_, v} -> v != :undefined end) |> Enum.map(fn {k,v} -> {String.to_atom("#{k}"), v} end) |> inspect}"
      )
      
    machine
    |> Map.update(:steps_counter, 0, fn sc -> sc + 1 end)
    |> run(opts)
  end
  def run(machine, opts) do
    opts[:debug] == true && IO.puts("-- END OF RUN --")
    machine
  end
  
  ################################################################################################
  ## Circuits
  ################################################################################################
  defcircuit :jump do
    %{ip: ip} = machine
    %{operation: fun, count: pop_c} = instruction
    {operand, machine} = 
      if pop_c > 0 do 
        {[pointer], machine} = Machine.pointers_pop(machine, pop_c) 
        {pointer, machine}
      else
        {operand, machine}
      end
    
    machine = 
      if pop_c < 0 do
        Machine.pointers_push(machine, ip + 1)
      else 
        machine
      end
    
    machine
    |> Machine.set_ip(apply(fun, [ip, operand]))
  end
    
  defcircuit :push do
    %{ip: ip} = machine
    %{operation: fun} = instruction
    data = apply(fun, [operand])
    machine
    |> Machine.set_ip(ip + 1)
    |> Machine.stack_push(data)
  end

  defcircuit :pop_push do
    %{ip: ip} = machine
    %{operation: fun, count: pop_c} = instruction
    {poped, machine} = Machine.stack_pop(machine, pop_c)
    machine
    |> Machine.set_ip(ip + 1)
    |> Machine.stack_push(apply(fun, poped))
  end
    
  defcircuit :pop_jump do
    %{ip: ip} = machine
    %{operation: fun, count: pop_c} = instruction
    {poped, machine} = Machine.stack_pop(machine, pop_c)
    machine
    |> Machine.set_ip(apply(fun, [ip, poped, operand]))
  end
    
  defcircuit :read_push do
    %{ip: ip} = machine
    %{operation: fun, count: pop_c} = instruction
    {poped, machine} = Machine.stack_pop(machine, (operand || 0) + 1)
    %{machine | stack: (Enum.reverse(poped) ++ machine.stack)}
    |> Machine.set_ip(ip + 1)
    |> Machine.stack_push(apply(fun, [poped, pop_c]))
  end

  defcircuit :reg_push do
    %{ip: ip} = machine
    %{operation: fun, register: reg} = instruction
    reg = operand && String.to_atom("r#{operand}") || reg
    machine
    |> Machine.set_ip(ip + 1)
    |> Machine.stack_push(apply(fun, [Map.get(machine, reg)]))
  end

  defcircuit :pop_reg do
    %{ip: ip} = machine
    %{operation: fun, count: pop_c, register: reg} = instruction
    {poped, machine} = Machine.stack_pop(machine, pop_c)
    reg = operand && String.to_atom("r#{operand}") || reg
    machine
    |> Machine.set_ip(ip + 1)
    |> Machine.reg_write(reg, apply(fun, [poped]))
  end

  defcircuit :reg do
    %{ip: ip} = machine
    %{operation: fun, register: reg} = instruction
    machine
    |> Machine.set_ip(ip + 1)
    |> Machine.reg_write(reg, apply(fun, [Map.get(machine, reg), operand]))
  end

  defcircuit :reg_reg do
    %{ip: ip} = machine
    %{operation: fun, register: r_to} = instruction
    r_from = String.to_atom("r#{operand}")
    machine
    |> Machine.set_ip(ip + 1)
    |> Machine.reg_write(r_to, apply(fun, [Map.get(machine, r_from)]))
  end

  defcircuit :pointer_reg do
    %{ip: ip} = machine
    %{operation: fun, register: r_from} = instruction
    r_to = String.to_atom("r#{operand}")
    machine
    |> Machine.set_ip(ip + 1)
    |> Machine.reg_write(r_to, apply(fun, [Map.get(machine, r_from)]))
  end

  defcircuit :reg_mem do
    %{ip: ip, mp: mp} = machine
    %{operation: fun} = instruction
    r_from = String.to_atom("r#{operand}")
    machine
    |> Machine.set_ip(ip + 1)
    |> Machine.mem_set(mp, apply(fun, [Map.get(machine, r_from)]))
  end

  defcircuit :mem_reg do
    %{ip: ip, mp: mp} = machine
    %{operation: fun} = instruction
    r_to = String.to_atom("r#{operand}")
    [value] = apply(fun, [Machine.mem_get(machine, mp, 1)])
    machine
    |> Machine.set_ip(ip + 1)
    |> Machine.reg_write(r_to, value)
  end

  defcircuit :mem_push do
    %{ip: ip, mp: mp} = machine
    %{operation: fun, count: pop_c} = instruction
    {mem, machine} = 
      if pop_c > 0 do
        {[count], machine} = Machine.stack_pop(machine, pop_c)
        {machine |> Machine.mem_get(mp, count) |> Enum.reverse(), machine}
      else
        count = operand || 1
        {machine |> Machine.mem_get(mp, count) |> Enum.reverse(), machine}
      end
    
    machine 
    |> Machine.set_ip(ip + 1)
    |> Machine.stack_push(apply(fun, [mem]))
  end

  defcircuit :pop_mem do
    %{ip: ip, mp: mp} = machine
    %{operation: fun, count: pop_c} = instruction
    {poped, machine} = 
      if pop_c > 0 do 
        {[count], machine} = Machine.stack_pop(machine, pop_c)
        Machine.stack_pop(machine, count)
      else
        Machine.stack_pop(machine, operand || 1)
      end

    machine
    |> Machine.set_ip(ip + 1)
    |> Machine.mem_set(mp, apply(fun, [poped]))
  end

  defcircuit :mem_out do
    %{ip: ip, mp: mp} = machine
    %{operation: fun, count: pop_c} = instruction
    {count, port, machine} = 
      case Machine.stack_pop(machine, pop_c) do
        {[count], machine} -> {count, operand, machine}
        {[port, count], machine} -> {count, port, machine}
      end
    
    mem = Machine.mem_get(machine, mp, count) 
    mem = apply(fun, [mem])

    machine
    |> Machine.conn_write(port, mem)
    |> Machine.set_ip(ip + 1)
  end

  defcircuit :in_mem do
    %{ip: ip, mp: mp} = machine
    %{operation: fun, count: pop_c} = instruction
    {count, port, machine} = 
      case Machine.stack_pop(machine, pop_c) do
        {[count], machine} -> {count, operand, machine}
        {[port, count], machine} -> {count, port, machine}
      end
    
    read = Machine.conn_read(machine, port, count)
    read = apply(fun, [read])

    machine
    |> Machine.mem_set(mp, read) 
    |> Machine.set_ip(ip + 1)
  end

  ################################################################################################
  ## Privates
  ################################################################################################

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

  defp is_string_integer(str) when is_binary(str) do
    try do
      case Code.eval_string(str) do
        {n, []} when is_integer(n) -> true
        _ -> false
      end
    rescue 
      _ -> false
    end
  end
  defp is_string_integer(_), do: false
  
  defp to_integer(str), do: str |> Code.eval_string() |> elem(0)
  
  defp literal_string_to_list(<<?">> <> _ = str) do
    str 
    |> String.slice(1..-2//1) 
    |> Macro.unescape_string()
    |> to_charlist()
  end
  defp literal_string_to_list(<<?[>> <> _ = list) do
    list 
    |> Code.eval_string 
    |> elem(0)
  end
end
