# Makefile for the project
#
#   make install   create a virtual environment and install all dependencies
#   make data      download the UCI allhypo train/test files into data/
#   make run       execute the notebook and save results to outputs/
#   make test      run the unit tests
#   make all       install + data + run (this is what plain `make` does)
#   make clean     delete generated results and caches
#   make distclean also delete the virtual environment and the downloaded data
#
# Notebook execution requires GNU Make and Python 3.10+.

VENV     ?= .venv
ifeq ($(OS),Windows_NT)
PYTHON   ?= python
PY       := $(VENV)/Scripts/python.exe
else
PYTHON   ?= python3
PY       := $(VENV)/bin/python
endif
STAMP    := $(VENV)/.installed
DATA_DIR ?= data
OUT_DIR  ?= outputs
NOTEBOOK := cs506-thyroid-cancer-prediction-project.ipynb

.DEFAULT_GOAL := all
.NOTPARALLEL:
.PHONY: all install data run test clean distclean help

all: run

help:
	@sed -n '3,9p' Makefile

# 1. Install dependencies 
install: $(STAMP)

$(STAMP): requirements.txt
	$(PYTHON) -m venv "$(VENV)"
	"$(PY)" -m pip install --upgrade pip
	"$(PY)" -m pip install -r requirements.txt
	"$(PY)" -c "from pathlib import Path; import sys; Path(sys.argv[1]).touch()" "$@"

# 2. Data collection (skips files that already exist)
data:
	$(PYTHON) scripts/download_data.py --data-dir "$(DATA_DIR)"

# 3. Execute every notebook cell and keep a copy with the new results.
run: export THYROID_DATA_DIR = $(DATA_DIR)
run: export THYROID_OUT_DIR = $(OUT_DIR)
run: install data
	"$(PY)" -m nbconvert --to notebook --execute --ExecutePreprocessor.timeout=600 --output-dir="$(OUT_DIR)" --output=thyroid-notebook.executed.ipynb "$(NOTEBOOK)"

# 4. Tests
test: install
	"$(PY)" -m pytest -q

clean:
	rm -rf $(OUT_DIR) .pytest_cache
	find . -name "__pycache__" -type d -prune -exec rm -rf {} +

distclean: clean
	rm -rf $(VENV) $(DATA_DIR)
