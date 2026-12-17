defmodule BBM.Machine do
  @memory_size 64 * 1_024
  defstruct [
    program: %{},
    stack: [],
    memory: nil,
    ip: 0,
    mp: 0,
    r0: 0,
    r1: 0,
    r2: 0,
    r3: 0
  ]

  ################################################################################################
  ## Exceptions
  ################################################################################################

  defmodule RuntimeError.StackUnderflow do
    defexception [:message]
  end
  defmodule RuntimeError.OutOfMemory do
    defexception [:message]
  end
  defmodule CompileError.InvalidOperand do
    defexception [:message, :line]
    @impl true
    def message(exc) do
      "#{exc.message} " <> (exc.line && "<- line #{exc.line}")
    end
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
  
  def mem_init(machine) do
    %{machine | memory: :array.new(size: @memory_size, fixed: true)}
  end
  def mem_reset(machine), do: mem_init(machine)
  
  
  def mem_get(machine, i, c \\ 1) do
    if i < 0 or i >= :array.size(machine.memory) do
      raise RuntimeError.OutOfMemory, 
            message: "Attemp to access memory out of range [0..#{:array.size(machine.memory)}] " <>
                     "- mp: #{machine.mp}"
    end
    :array.slice(i, c, machine.memory) |> :array.to_list()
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
end
