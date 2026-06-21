set shell := ["bash", "-c"]
set tempdir := "/tmp"

# Load the Nix development environment via direnv for local recipes.
skip_direnv := env_var_or_default("SKIP_DIRENV", "")
direnv_prefix := if skip_direnv != "" { "" } else { "direnv exec . " }

# Display list of commands.
default:
	@just --list

# Approve the direnv environment after reviewing `.envrc` and Nix flake changes.
allow-env:
	direnv allow

# Start the local Postgres and RustFS (S3) service graph.
servers:
	{{ direnv_prefix }} nix run .

# Remove local service state.
clean-service-state:
	rm -rf data/postgres data/rustfs

# Format all files through the Nix formatter.
fmt:
	{{ direnv_prefix }} nix fmt
