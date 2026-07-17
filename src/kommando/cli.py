"""Command-line interface for kommando.

Add new subcommands with the ``@cli.command()`` decorator (or group them into
their own ``click.Group`` and attach with ``cli.add_command(...)``) as the set
of Kubernetes/AWS tasks grows.
"""

from __future__ import annotations

import click

from kommando import __version__


@click.group(context_settings={"help_option_names": ["-h", "--help"]})
@click.version_option(version=__version__, prog_name="kommando")
@click.option("-v", "--verbose", is_flag=True, help="Enable verbose output.")
@click.pass_context
def cli(ctx: click.Context, verbose: bool) -> None:
    """Automate Kubernetes tasks on AWS."""
    ctx.ensure_object(dict)
    ctx.obj["verbose"] = verbose


@cli.command()
@click.option("--name", default="world", help="Who to greet.")
@click.pass_context
def hello(ctx: click.Context, name: str) -> None:
    """Example command — replace with real tasks."""
    if ctx.obj.get("verbose"):
        click.echo("(verbose mode enabled)", err=True)
    click.echo(f"Hello, {name}!")


if __name__ == "__main__":  # pragma: no cover
    cli()
