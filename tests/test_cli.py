"""Tests for the kommando CLI."""

from __future__ import annotations

from click.testing import CliRunner

from kommando import __version__
from kommando.cli import cli


def test_version() -> None:
    result = CliRunner().invoke(cli, ["--version"])
    assert result.exit_code == 0
    assert __version__ in result.output


def test_hello_default() -> None:
    result = CliRunner().invoke(cli, ["hello"])
    assert result.exit_code == 0
    assert "Hello, world!" in result.output


def test_hello_named() -> None:
    result = CliRunner().invoke(cli, ["hello", "--name", "kubernetes"])
    assert result.exit_code == 0
    assert "Hello, kubernetes!" in result.output
