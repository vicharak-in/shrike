# Builds an example with the open-source flow. Each examples/<name>/open_source/Makefile lists the
# design's SOURCES and includes this file. See utils/open_flow/README.md.
#
#   make         build the bitstream: build/<name>_open.bin
#   make clean   remove the build folder

# Where open-shrike is cloned (default: next to this repository)
OPEN_SHRIKE ?= $(dir $(lastword $(MAKEFILE_LIST)))../../../open-shrike
FLOW        := $(OPEN_SHRIKE)/forgefpga-flow/flow.sh
TOP         := $(basename $(wildcard *.pcf))

# The flow uses podman or docker if there is one. Otherwise use the tools on this computer.
ifeq ($(ENGINE)$(shell command -v podman || command -v docker),)
ENGINE := native
endif
export ENGINE

build/$(TOP).bin: $(TOP).v $(TOP).pcf $(SOURCES)
	@test -f $(FLOW) || { echo "open-shrike not found: clone it with its submodules next to this repository, or set OPEN_SHRIKE=<folder>" >&2; exit 1; }
	$(FLOW) $(TOP) $(TOP).pcf build $(TOP).v $(SOURCES)
	@cp build/bitstream_spi.bin $@
	@echo "Bitstream ready: $@"

clean:
	rm -rf build

.PHONY: clean
