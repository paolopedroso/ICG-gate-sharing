MKFILE_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

export DESIGN_NAME ?= test_clockgate
export PLATFORM ?= sky130hd
export PLATFORM_LIB := lib/$(PLATFORM)/sky130_fd_sc_hd__tt_025C_1v80.lib

.PHONY: clean demo_schem test

test:
	yosys -c synth_test.tcl

demo_schem:
	yosys -q -p "read_verilog -sv  $(MKFILE_DIR)demo.sv; \
		hierarchy -check -top demo; proc; opt; clean; rmports; opt_clean -purge; \
		show -notitle -stretch -format dot -prefix $(MKFILE_DIR)demo $$module" 2>&1 | grep -v "Warning:" || true; \
		dot -Tpdf $(MKFILE_DIR)demo.dot -o $(MKFILE_DIR)demo.pdf; \
	done

clean:
	rm -rf json/* \
	outputs/* \
	schematics/*