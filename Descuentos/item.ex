defmodule Item do
  @enforce_keys [:categoria, :precio, :cantidad]
  defstruct [:categoria, :precio, :cantidad]
end
