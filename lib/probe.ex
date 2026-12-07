defmodule Probe do
  @moduledoc """
  Demonstrates OTP 26+ stdlib :json module usage.

  OTP 26 ships :json in stdlib. With no explicit :jason in mix.exs,
  this module uses :json directly — proving we do NOT need the jason
  hex package for JSON encoding on OTP 26+.

  If Mend incorrectly reports jason as a transitive dependency of
  phoenix (because phoenix declares it as optional: true), this file
  is the semantic signal: the app works without jason because OTP
  provides :json.
  """

  @doc """
  Encode a map to JSON using OTP 26+ stdlib :json module.
  Calling this function confirms OTP 26+ is in use; it will raise
  UndefinedFunctionError on OTP < 26.
  """
  def go do
    :json.encode(%{ok: true, otp: :stdlib})
  end
end
