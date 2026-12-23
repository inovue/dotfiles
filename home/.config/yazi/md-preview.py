#!/usr/bin/env python3
"""Render Markdown via glow, converting ```mermaid blocks locally with mermaid-ascii."""

import os
import re
import subprocess
import sys

MERMAID_BLOCK = re.compile(r"(^```mermaid[ \t]*\r?\n)(.*?)(^```[ \t]*$)", re.MULTILINE | re.DOTALL)


def render_mermaid(src: str, width: str) -> str:
    try:
        res = subprocess.run(
            ["mermaid-ascii", "-f", "-", "--max-width", width],
            input=src,
            text=True,
            capture_output=True,
            timeout=2,
        )
    except (OSError, subprocess.TimeoutExpired):
        return ""
    if res.returncode != 0:
        return ""
    return res.stdout.rstrip("\n")


def main() -> int:
    if len(sys.argv) < 2:
        return 1
    path = sys.argv[1]
    width = sys.argv[2] if len(sys.argv) >= 3 else "80"

    env = os.environ.copy()
    env["CLICOLOR_FORCE"] = "1"
    glow_cmd = ["glow", f"-w={width}", "-s=dark"]

    try:
        text = open(path, encoding="utf-8").read()
    except (OSError, UnicodeDecodeError):
        os.execvpe("glow", [*glow_cmd, path], env)

    if "```mermaid" not in text:
        os.execvpe("glow", [*glow_cmd, path], env)

    def replace(match: re.Match[str]) -> str:
        rendered = render_mermaid(match.group(2), width)
        if not rendered:
            return match.group(0)
        return f"```\n{rendered}\n```"

    transformed = MERMAID_BLOCK.sub(replace, text)
    proc = subprocess.run([*glow_cmd, "-"], input=transformed, text=True, env=env)
    return proc.returncode


if __name__ == "__main__":
    raise SystemExit(main())
