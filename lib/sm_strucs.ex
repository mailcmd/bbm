defmodule SM.Structs do
  defmodule InstDef do
    @moduledoc """
    Types
     - :jump
        Do not touch the stack, just move ip <operand> offset
        
     - :push
        Add operand to stack and move to ip+1
       
     - :pop_push
        Pop from stack pop_count elements, apply operation and add result to stack; 
        the move to ip+1
        APPLY: operation(poped_value_1, poped_value_2, ..., poped_value_N)
        
     - :pop_jump
        Pop from stack pop_count elements, apply operation to alter ip
        APPLY: operation(ip, [poped_value_1, poped_value_2, ..., poped_value_N], operand)
        
     - :read_push
        Read without pop <operand> values of the stack, apply operation to this values and the
        pop_count value, and the add the result to the stack
        APPLY: operation([poped_value_1, poped_value_2, ..., poped_value_N], pop_count)
     
     - :reg_push
        Read the value stored in register <reg> and push at the top of the stack
        APPLY: operation(reg_value, operand)

     - :pop_reg
        Pop from stack pop_count elements, apply operation and store result in register
        APPLY: operation(machine, [poped_value_1, poped_value_2, ..., poped_value_N], reg, operand)

     - :reg
        Apply operation and store result in register
        APPLY: operation(machine, reg, operand)

     - :read_jump
        Not implemented yet
    
    """
    defstruct [
      :keyword,
      :bytecode,
      type: nil,
      pop_count: 0,
      register: nil,
      operation: nil
    ]
    
    def nxt(ip, _), do: ip + 1
    
    def jmp(ip, o), do: ip + o
    
    def jeq(ip, [a, b], o) when a == b, do: ip + o
    def jeq(ip, _, _), do: ip + 1
    
    def jne(ip, [a, b], o) when a != b, do: ip + o
    def jne(ip, _, _), do: ip + 1
    
    def jgt(ip, [a, b], o) when a > b, do: ip + o
    def jgt(ip, _, _), do: ip + 1
    
    def jge(ip, [a, b], o) when a >= b, do: ip + o
    def jge(ip, _, _), do: ip + 1
    
    def jlt(ip, [a, b], o) when a < b, do: ip + o
    def jlt(ip, _, _), do: ip + 1
    
    def jle(ip, [a, b], o) when a <= b, do: ip + o
    def jle(ip, _, _), do: ip + 1
    
    def jez(ip, [a], o) when a == 0, do: ip + o
    def jez(ip, _, _), do: ip + 1
    
    def jnz(ip, [a], o) when a != 0, do: ip + o
    def jnz(ip, _, _), do: ip + 1
    
    def skeq(ip, [a], b) when a == b, do: ip + 2
    def skeq(ip, _, _), do: ip + 1
    
    def skne(ip, [a], b) when a != b, do: ip + 2
    def skne(ip, _, _), do: ip + 1
    
    def skgt(ip, [a], b) when a > b, do: ip + 2
    def skgt(ip, _, _), do: ip + 1
    
    def skge(ip, [a], b) when a >= b, do: ip + 2
    def skge(ip, _, _), do: ip + 1
    
    def sklt(ip, [a], b) when a < b, do: ip + 2
    def sklt(ip, _, _), do: ip + 1
    
    def skle(ip, [a], b) when a <= b, do: ip + 2
    def skle(ip, _, _), do: ip + 1

    def dup(lst, c), do: Enum.take(lst, c)
    
    def mvfr(rv, _op), do: rv

    def mvtr(_machine, [a], _reg, _op), do: a

    def incr(reg, machine, nil) do
      %{^reg => rv} = machine
      rv + 1 
    end
    def incr(reg, machine, op) do
      %{^reg => rv} = machine
      rv + op 
    end
     
    def decr(reg, machine, nil) do
      %{^reg => rv} = machine
      rv - 1 
    end
    def decr(reg, machine, op) do
      %{^reg => rv} = machine
      rv - op 
    end
    
    def strr(_reg, _machine, op), do: op
    
    
  end

  defmodule Inst do
    defstruct [
      :bytecode,
      operand: nil,
    ]
  end
  
  defmodule Machine do
    defstruct [
      program: %{},
      main_stack: [],
      temp_stack: [],
      buffer: [],
      ip: 0,
      ra: 0,
      rb: 0,
      rc: 0,
      rd: 0
    ]
  end
  
end


