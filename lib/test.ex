defmodule BBM.Tests do
  def source_code do
    """
      push 0
      push 1
    :loop  
      dup 1
      dup 1
      add
      dup 0
      skgt 2584
      jump :loop
    :sumup
      add 
      jump :sumup

    """
  end
end

