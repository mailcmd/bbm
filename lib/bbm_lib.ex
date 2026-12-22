defmodule BBM.Lib do
  def nxt(ip, _), do: ip + 1
  
  def pipe(v), do: v
  def reverse_pipe(v), do: v |> flatten() |> Enum.reverse()
  
  def jmp(ip, o), do: ip + o
  
  def jmpabs(_, o), do: o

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
  
  def mvfr(rv), do: rv

  def mvtr([a]), do: a

  def incr(rv, nil), do: rv + 1 
  def incr(rv, op), do: rv + op 
   
  def decr(rv, nil), do: rv - 1 
  def decr(rv, op), do: rv - op 
  
  def strr(_rv, op), do: op
  
  def flatten(v), do: v |> List.wrap() |> List.flatten()
end
