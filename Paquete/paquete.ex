defmodule Paquete do
  @enforce_keys [:id, :peso, :fragil]
  # fragil: boolean()
  defstruct [:id, :peso, :fragil]
end
