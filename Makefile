# Host test bench for the Arduino parking firmware (no Arduino hardware needed).
CXX      ?= g++
CXXFLAGS ?= -std=c++17 -O2 -Wall -Wextra -pedantic
BUILD    := build
PY       ?= python3

.PHONY: all build smoke experiments fuzz timing figures clean

all: build smoke

build: $(BUILD)/hil_baseline $(BUILD)/hil_final

$(BUILD)/hil_baseline: tests/harness.cpp firmware/parking_baseline/parking_baseline.ino tests/protos.h tests/idle_baseline.h
	@mkdir -p $(BUILD)
	$(CXX) $(CXXFLAGS) -Itests/stubs -DSKETCH='"$(CURDIR)/firmware/parking_baseline/parking_baseline.ino"' \
	    -include tests/protos.h -include tests/idle_baseline.h -o $@ tests/harness.cpp

$(BUILD)/hil_final: tests/harness.cpp firmware/parking_final/parking_final.ino tests/protos.h tests/idle_final.h
	@mkdir -p $(BUILD)
	$(CXX) $(CXXFLAGS) -Itests/stubs -DSKETCH='"$(CURDIR)/firmware/parking_final/parking_final.ino"' \
	    -include tests/protos.h -include tests/idle_final.h -o $@ tests/harness.cpp

smoke: build            ## fast sanity checks (a few seconds)
	$(PY) tests/smoke_test.py

experiments: build      ## experiments E1-E6 -> results/experiments.json (about 2 minutes)
	$(PY) tests/run_experiments.py

fuzz: build             ## 1000 random pulse sets -> results/fuzz.json
	$(PY) tests/fuzz.py

timing: build           ## code-derived timing -> results/timing.json and figures/fig12
	$(PY) tests/timing.py

figures:                ## regenerate the drawn figures (needs results/experiments.json for Fig. 11)
	$(PY) figures/src/make_figures.py

clean:
	rm -rf $(BUILD)
