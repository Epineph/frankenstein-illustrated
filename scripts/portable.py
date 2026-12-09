#!/usr/bin/env python3
"""Embed local image references in a copy of the editable Markdown."""

import argparse
import base64
import mimetypes
import re
from pathlib import Path


def main():
  parser = argparse.ArgumentParser(description=__doc__)
  parser.add_argument("source", type=Path, help="editable Markdown")
  parser.add_argument("output", type=Path, help="standalone Markdown copy")
  args = parser.parse_args()
  source = args.source.resolve()
  if args.output.resolve() == source:
    parser.error("Choose an output path different from the editable source.")

  # The book uses reference definitions so the prose stays legible.
  pattern = re.compile(r"^(\[[^\]\n]+\]:\s+)(assets/[^\s]+)$", re.M)
  root = source.parent
  assets = (root / "assets").resolve()

  def embed(match):
    path = (root / match[2]).resolve()
    if not path.is_relative_to(assets):
      raise ValueError(f"Unexpected image path: {match[2]}")
    mime = mimetypes.guess_type(path.name)[0]
    if not mime or not mime.startswith("image/"):
      raise ValueError(f"Unknown image format: {path.name}")
    encoded = base64.b64encode(path.read_bytes()).decode("ascii")
    return f"{match[1]}data:{mime};base64,{encoded}"

  text = source.read_text(encoding="utf-8")
  output, count = pattern.subn(embed, text)
  if count == 0:
    parser.error("No local image definitions were found.")
  args.output.write_text(output, encoding="utf-8")
  print(f"Embedded {count} local image reference(s).")


if __name__ == "__main__":
  main()
