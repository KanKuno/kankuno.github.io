#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
ruby cv/research.rb > "$build/research.tex"
cp cv/main.tex "$build/"
(cd "$build" && pdflatex -halt-on-error -interaction=nonstopmode main.tex)
mkdir -p assets/pdf
cp "$build/main.pdf" assets/pdf/kankuno_cv.pdf
