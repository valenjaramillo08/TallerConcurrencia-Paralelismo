defmodule Notif do
  @enforce_keys [:canal, :usuario, :plantilla]
  # canal: :push | :email | :sms
  defstruct [:canal, :usuario, :plantilla]
end
