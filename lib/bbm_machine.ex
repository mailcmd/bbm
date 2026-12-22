defmodule BBM.Machine.Device do
  defstruct [
    :name,
    :init_handler,
    :action_handler 
  ]
  
  ################################################################################################
  ## Devices
  ################################################################################################
  def display() do
    %__MODULE__{
      name: :fake_display,
      init_handler: &dummy_init/2,
      action_handler: &fake_display/1
    }
  end

  def keyboard() do
    %__MODULE__{
      name: :fake_keyboard,
      init_handler: &dummy_init/2,
      action_handler: &fake_keyboard/1
    }
  end
  ################################################################################################
  ## Handlers
  ################################################################################################
  defp fake_display(data) do
    data |> to_string() |> IO.write()
  end
  
  defp fake_keyboard(count) do
    Enum.map(1..count, fn _ -> Enum.random(?A..?Z) end)
  end
  
  defp dummy_init(_, _), do: :ok
end

defmodule BBM.Machine.Connector do
  defstruct [
    :direction,  # :out | :in | :in_out
    :device   
  ]
end

defmodule BBM.Machine do
  @memory_size 64 * 1_024
  @stack_size 1_024
  
  alias BBM.Machine.Connector
  
  defstruct [
    connectors: %{
      0 => %Connector{
        direction: :in,
        device: nil
      },
      1 => %Connector{
        direction: :out,
        device: nil
      }
    },
    program: %{},
    steps_counter: 0,
    stack: [],
    pointers_stack: [],
    memory: nil,
    ip: 0,
    mp: 0,
    r0: 0,
    r1: 0,
    r2: 0,
    r3: 0,
    r4: 0,
    r5: 0,
    r6: 0,
    r7: 0
  ]

  ################################################################################################
  ## Exceptions
  ################################################################################################

  defmodule RuntimeError.StackUnderflow do
    defexception [:message]
  end
  defmodule RuntimeError.StackOverflow do
    defexception [:message]
  end
  defmodule RuntimeError.OutOfMemory do
    defexception [:message]
  end
  defmodule RuntimeError.IlegalOperand do
    defexception [:message]
  end
  defmodule Runtime.MismatchConnectorDirection do
    defexception [:message]
  end

  defmodule CompileError.InvalidOperand do
    defexception [:message, :line]
    @impl true
    def message(exc) do
      "#{exc.message} " <> (exc.line && "<- line #{exc.line}" || "")
    end
  end
  defmodule CompileError.UnknownInstruction do
    defexception [:message, :line]
    @impl true
    def message(exc) do
      "#{exc.message} " <> (exc.line && "<- line #{exc.line}" || "")
    end
  end
  defmodule CompileError.OpenFileFail do
    defexception [:message]
  end
  defmodule BootError.UnknownConnector do
    defexception [:message]
  end
  ################################################################################################
  ## Public Utils
  ################################################################################################
  
  def mem_init(machine) do
    %{machine | memory: :array.new(size: @memory_size, fixed: true, default: :undefined)}
  end
  def mem_reset(machine), do: mem_init(machine)
  
  
  def mem_get(machine, i, c \\ 1) do
    if i < 0 or i >= :array.size(machine.memory) do
      raise RuntimeError.OutOfMemory, 
            message: "Attemp to access memory out of range [0..#{:array.size(machine.memory)}] " <>
                     "- mp: #{machine.mp}"
    end
    ArrayHelper.slice(machine.memory, i, c) |> :array.to_list()
  end
  
  def mem_set(machine, _, []), do: machine
  def mem_set(machine, i, [v | values]) do
    if i < 0 or i >= :array.size(machine.memory) do
      raise RuntimeError.OutOfMemory, 
            message: "Attemp to access memory out of range [0..#{:array.size(machine.memory)}] " <>
                     "- mp: #{machine.mp}"
    end
    %{machine | memory: :array.set(i, v, machine.memory)}
    |> mem_set(i + 1, values)
  end
  def mem_set(machine, i, value) do
    if i < 0 or i >= :array.size(machine.memory) do
      raise RuntimeError.OutOfMemory, 
            message: "Attemp to access memory out of range [0..#{:array.size(machine.memory)}] " <>
                     "- mp: #{machine.mp}"
    end
    %{machine | memory: :array.set(i, value, machine.memory)}
  end

  def stack_pop(machine, count, acc \\ [])
  def stack_pop(machine, 0, acc), do: {acc, machine}
  def stack_pop(%{stack: [a | stack]} = machine, count, acc) do
    machine
    |> Map.put(:stack, stack)
    |> stack_pop(count - 1, [a | acc])
  end
  def stack_pop(%{stack: []}, _, _) do
    raise RuntimeError.StackUnderflow,
          message: "There is not enough data in the stack to perform this operation"
  end
  
  def stack_push(machine, values) do
    %{stack: stack} = machine
    if length(List.flatten([values] ++ stack)) > @stack_size do
    raise RuntimeError.StackOverflow,
          message: "Attemp to push datas above the stack limit"
    end
    %{machine | stack: List.flatten([values] ++ stack)}
  end
  
  def pointers_pop(machine, count, acc \\ [])
  def pointers_pop(machine, 0, acc), do: {acc, machine}
  def pointers_pop(%{pointers_stack: [a | pointers_stack]} = machine, count, acc) do
    machine
    |> Map.put(:pointers_stack, pointers_stack)
    |> pointers_pop(count - 1, [a | acc])
  end
  def pointers_pop(%{pointers_stack: []}, _, _) do
    raise RuntimeError.StackUnderflow,
          message: "There is not enough data in the pointer stack to perform this operation"
  end

  def pointers_push(machine, values) do
    %{pointers_stack: pointers_stack} = machine
    %{machine | pointers_stack: List.flatten([values] ++ pointers_stack)}
  end

  def conn_write(machine, port, data) do
    if machine.connectors[port] == nil do
      raise BootError.UnknownConnector,
            message: "Attempt to write to the unknown connector #{port}"
    end
    if machine.connectors[port].direction == :in do
      raise Runtime.MismatchConnectorDirection,
            message: "Attempt to write to the input connector #{port}"
    end
    apply(machine.connectors[port].device.action_handler, [data])
    machine
  end

  def conn_read(machine, port, count) do
    if machine.connectors[port] == nil do
      raise BootError.UnknownConnector,
            message: "Attempt to write to the unknown connector #{port}"
    end
    if machine.connectors[port].direction == :out do
      raise Runtime.MismatchConnectorDirection,
            message: "Attempt to read from the input connector #{port}"
    end
    machine.connectors[port].device.action_handler
    |> apply([count])
    |> List.wrap()
    |> List.flatten()
  end
  
  def reg_write(machine, reg, value) do
    if not is_integer(value) do
      raise RuntimeError.IlegalOperand,
            message: "Attempt to write to register #{reg} ilegal operand: #{value}"
    end
    Map.put(machine, reg, value)
  end
  
  def set_ip(machine, ip) do
    %{machine | ip: ip}
  end
  
  def set_connections(machine, nil), do: machine
  def set_connections(machine, conns) do
    Enum.reduce(conns, machine, fn {port, device}, mch -> 
      %{connectors: connectors} = mch
      if connectors[port] == nil do
        raise BootError.UnknownConnector,
              message: "Attempt to connect device #{device.name} in unknown connector #{port}"
      end
      connectors = %{connectors | port => %{connectors[port] | device: device}}
      apply(device.init_handler, [mch, device])
      %{mch | connectors: connectors}
    end) 
  end
end
