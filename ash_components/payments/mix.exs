defmodule RegentPayments.MixProject do
  use Mix.Project

  @version "0.1.0"
  @description "Regent Payments: paid actions for every Regent site, in USDC on Base."

  def project do
    [
      app: :regent_payments,
      version: @version,
      elixir: "~> 1.20",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      description: @description,
      package: package(),
      deps: deps(),
      usage_rules: usage_rules(),
      aliases: aliases(),
      docs: docs()
    ]
  end

  def application do
    [extra_applications: [:logger, :crypto]]
  end

  # dev/ holds the repository this package's own build checks its resources
  # against. A site names its own repository, and never compiles dev/ in :prod.
  defp elixirc_paths(:prod), do: ["lib"]
  defp elixirc_paths(_env), do: ["lib", "dev"]

  defp deps do
    [
      {:ash, "~> 3.36"},
      # Regent's copy of 2.15.2 with ash-project/ash_postgres#910: upserts use the
      # repo's prefix, which picks each site's schema on the shared database.
      {:ash_postgres,
       git: "https://github.com/regents-ai/ash_postgres.git",
       ref: "cc886ab3efc8b05d51b7b1f57e609341fb6a0873",
       override: true},
      {:simple_sat, "~> 0.1"},
      {:x402, "0.9.0"},
      {:ethers, "0.8.0"},
      # 7.1.0 has EEF-CVE-2026-117678 (punycode DoS); ethers 0.8.0 pins ~> 7.1.
      {:idna, "~> 8.0", override: true},
      {:ex_secp256k1, "~> 0.8.0"},
      {:ex_keccak, "~> 0.7.8"},
      {:finch, "~> 0.19"},
      {:req, "~> 0.5"},
      {:plug_crypto, "~> 2.1"},
      {:regent_chain, path: "../../chain"},
      {:regent_agents, path: "../agents"},
      {:ex_doc, "~> 0.38", only: :dev, runtime: false},
      {:usage_rules, "~> 1.3", only: :dev, runtime: false},
      {:credo, "~> 1.7", only: :dev, runtime: false},
      {:ex_slop, "~> 0.4", only: :dev, runtime: false},
      {:credo_ash, path: "../../credo_ash", only: :dev, runtime: false}
    ]
  end

  defp package do
    [
      files: [
        ".formatter.exs",
        "CHANGELOG.md",
        "LICENSE",
        "lib",
        "priv",
        "mix.exs"
      ],
      licenses: ["MIT"],
      links: %{
        "Source" => "https://github.com/regents-ai/elixir-utils/tree/main/ash_components/payments"
      }
    ]
  end

  defp aliases do
    [
      check: [
        "compile --warnings-as-errors",
        "deps.unlock --check-unused",
        "format --check-formatted",
        "credo --strict",
        "usage_rules.sync --check"
      ],
      precommit: ["check"]
    ]
  end

  defp docs do
    [
      main: "RegentPayments",
      extras: ["CHANGELOG.md"]
    ]
  end

  # `mix usage_rules.sync` writes the marked block at the end of AGENTS.md: how to
  # read the installed version's docs, and links to each package's own rules in deps/.
  defp usage_rules do
    [
      file: "AGENTS.md",
      usage_rules: [
        {:usage_rules, sub_rules: []},
        {:usage_rules, sub_rules: :all, main: false, link: :markdown},
        {:ash, link: :markdown, except: ["testing"]},
        {~r/^ash_/, link: :markdown}
      ]
    ]
  end
end
