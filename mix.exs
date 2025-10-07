defmodule BZ58.MixProject do
  use Mix.Project

  @version "1.0.0"

  @source_url "https://github.com/VasiliyS/bz58l"

  def project do
    [
      app: :bz58l,
      version: @version,
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps(),

      # Hex
      description:
        "Elixir library for encoding and decoding Base58 and Base58Check using the Bitcoin/IPFS alphabet",
      package: package(),

      # Docs
      name: "Base 58 Light",
      source_url: @source_url,
      docs: docs()
    ]
  end

  def application do
    [
      extra_applications: [:logger, :crypto]
    ]
  end

  defp package do
    [
      maintainers: [
        "VasiliyS"
      ],
      licenses: ["MIT"],
      links: %{github: @source_url},
      files: ~w(lib LICENSE.md mix.exs README.md)
    ]
  end

  defp docs do
    [
      source_ref: "v#{@version}",
      main: "bz58l",
      extra_section: "PAGES",
      extras: extras(),
      groups_for_extras: groups_for_extras()
    ]
  end

  defp extras do
    [
    ]
  end

  defp groups_for_extras do
    []
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:benchee, "~> 1.4", only: [:dev]},
      {:b58, "~> 1.0", only: [:dev]},
      {:ex_doc, "~> 0.38", only: [:dev, :test], runtime: false},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false}
    ]
  end
end
