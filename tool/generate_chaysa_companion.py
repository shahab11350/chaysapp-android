#!/usr/bin/env python3
"""Unpack and run the deterministic, standard-library GLB generator."""
from pathlib import Path
import gzip, runpy
here=Path(__file__).resolve().parent
packed=here/"generate_chaysa_companion.py.gz"
runtime=here/"_generate_chaysa_companion_runtime.py"
runtime.write_bytes(gzip.decompress(packed.read_bytes()))
try:
    runpy.run_path(str(runtime),run_name="__main__")
finally:
    runtime.unlink(missing_ok=True)
