defmodule LatestOtp26Probe.MixProject do
  use Mix.Project

  def project do
    [
      app: :latest_otp26_probe,
      version: "0.1.0",
      elixir: "~> 1.16",
      deps: deps()
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  defp deps do
    [
      # NO explicit :jason — relying on OTP 26's :json stdlib module.
      # phoenix declares :jason as optional: true, so without an explicit
      # requester in THIS project, the optional dep should NOT be fetched.
      {:phoenix, "~> 1.7"},
      {:plug, "~> 1.16"}
    ]
  end
end
