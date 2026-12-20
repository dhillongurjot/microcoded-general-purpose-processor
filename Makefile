GHDL ?= ghdl
FLAGS = --std=08 -fsynopsys --workdir=build
.PHONY: test analyze trace clean

test: analyze
	$(GHDL) --elab-run $(FLAGS) logic_tb --assert-level=error
	$(GHDL) --elab-run $(FLAGS) sequence_tb --assert-level=error

analyze:
	mkdir -p build
	$(GHDL) -a $(FLAGS) src/*.vhd tb/*.vhd

trace: analyze
	$(GHDL) --elab-run $(FLAGS) sequence_tb --assert-level=error --vcd=build/sequence.vcd

clean:
	rm -rf build
