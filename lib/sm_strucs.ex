defmodule SM.Structs do
  defmodule InstDef do
    @moduledoc """
    Types
     - :jump
     - :push
     - :pop_push
     - :pop_jump
     - :read_push
    
    """
    defstruct [
      :keyword,
      :bytecode,
      type: nil,
      pop_count: 0,
      operation: nil
    ]
    
    def nxt(ip, _), do: ip + 1
    
    def jmp(ip, o), do: ip + o
    
    def jeq(ip, [a, b], o) when a == b, do: ip + o
    def jeq(ip, _, _), do: ip + 1
    
    def jne(ip, [a, b], o) when a != b, do: ip + o
    def jne(ip, _, _), do: ip + 1
    
    def jez(ip, [a], o) when a == 0, do: ip + o
    def jez(ip, _, _), do: ip + 1
    
    def jnz(ip, [a], o) when a != 0, do: ip + o
    def jnz(ip, _, _), do: ip + 1
    
    def dup(lst, c) do
      lst
      |> Enum.take(c)
    end
    
  end

  defmodule Inst do
    defstruct [
      :bytecode,
      operand: nil,
    ]
  end
  
  defmodule Program do
    defstruct [
      instructs: %{
        0 => %Inst{
          bytecode: 0
        }
      },
      ip: 0
    ]
  end
  
end

defmodule SM.Test do
  alias SM.Structs.Inst
  alias SM.Structs.Program

  def program do
    %Program{
      instructs: %{
        0 => %Inst{bytecode: 1, operand: 1},
        1 => %Inst{bytecode: 1, operand: 2},
        2 => %Inst{bytecode: 2},
        3 => %Inst{bytecode: 1, operand: 1},
        4 => %Inst{bytecode: 3},
        
      }
    }
  end
  
  def source_code do
    """
    push 0
    push 1
    dup 1
    dup 1
    add
    jmp -3
    

    """
  end
end

