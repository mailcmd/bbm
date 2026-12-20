defmodule ArrayHelper do
  # Ensure :array is loaded so function_exported?/3 gives an accurate compile-time check
  Code.ensure_loaded!(:array)

  if function_exported?(:array, :slice, 3) do
    def slice(array, start, length)
        when is_integer(start) and start >= 0 and is_integer(length) and length >= 0 do
      # Note: Erlang's :array.slice/3 takes (Start, Length, Array)
      :array.slice(start, length, array)
    end
  else
    def slice(array, start, length)
        when is_integer(start) and start >= 0 and is_integer(length) and length >= 0 do
      end_idx = start + length - 1
      size = :array.size(array)
      actual_end = min(end_idx, size - 1)
      default = :array.default(array)
      fixed = :array.is_fix(array)
      new_size = max(0, actual_end - start + 1)

      init = :array.new(size: new_size, fixed: fixed, default: default)

      :array.sparse_foldl(
        fn
          idx, val, acc when idx >= start and idx <= actual_end ->
            :array.set(idx - start, val, acc)

          _idx, _val, acc ->
            acc
        end,
        init,
        array
      )
    end
  end
end
