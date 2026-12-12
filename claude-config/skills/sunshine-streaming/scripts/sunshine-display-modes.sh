#!/bin/bash
# Every display mode with points AND pixels side by side, and which one is current.
# Font size follows points; Sunshine streams pixels. HiDPI = pixels > points.
exec swift "$(dirname "$0")/display-modes.swift" "$@"
