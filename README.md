# kommando

Automation for Kubernetes tasks on AWS — a [Click](https://click.palletsprojects.com/)
CLI you can extend with commands that perform complex EKS/AWS operations.

## Prerequisites

- [uv](https://docs.astral.sh/uv/) — Python packaging & environment manager
- [just](https://github.com/casey/just) — task runner
- `kubectl` and the AWS CLI v2 (the `setup` recipe can install/verify these)

> **Local Python:** all work happens inside the project virtual environment
> (`.venv`), created and managed by `uv`. Recipes run tools via `uv run`, so
> commands never use the system or `pyenv` Python.

## Getting started

```sh
git clone --recurse-submodules git@github.com:<org>/kommando.git
cd kommando
just setup      # verify kubectl + latest AWS CLI, sync the vendored reference, uv sync
```

Already cloned without `--recurse-submodules`? Run `just sync-vendor`.

## Usage

```sh
just run hello --name eks     # -> Hello, eks!
# or, once installed into the venv:
uv run kommando --help
```

Add new commands in [`src/kommando/cli.py`](src/kommando/cli.py) using the
`@cli.command()` decorator. Group related tasks into their own `click.Group`
and attach them with `cli.add_command(...)` as the CLI grows.

## Development

```sh
just check          # lint + tests (the pre-commit gate)
just lint           # ruff check + format --check
just lint fix       # auto-fix lint issues and format
just format         # ruff format
just test           # pytest (args pass through: just test -k hello)
```

## Project layout

```
src/kommando/          # package source
  cli.py               # Click entry point (console script: `kommando`)
tests/                 # pytest suite
vendor/
  platform-infrastructure/   # git submodule — read-only reference (Terraform IaC)
justfile               # task recipes
```

## Vendored reference

[`platform-infrastructure`](https://github.com/Geo-Comm/platform-infrastructure)
is included as a **git submodule** under `vendor/` for read-only reference. It is
pinned to a specific commit recorded in this repo.

```sh
just sync-vendor      # initialize/update to the pinned commit
just update-vendor    # bump the pin to the latest upstream commit (then commit the change)
```
