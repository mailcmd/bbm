defmodule SMTest do
  use ExUnit.Case
  doctest SM

  test "greets the world" do
    assert SM.hello() == :world
  end
end
