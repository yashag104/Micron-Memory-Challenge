# Makefile for AES S-Box Verilog Simulation

# Compiler
IVERILOG = iverilog
VVP = vvp
GTKWAVE = gtkwave

# Source files
SRC = aes_sbox.v
TB = aes_sbox_tb.v

# Output files
COMPILE_OUT = aes_sbox_sim
VCD_OUT = aes_sbox_waveform.vcd

# Default target
all: compile simulate

# Compile the design and testbench
compile:
	@echo "Compiling AES S-Box design and testbench..."
	$(IVERILOG) -o $(COMPILE_OUT) $(SRC) $(TB)
	@echo "Compilation successful!"

# Run simulation
simulate: compile
	@echo "\nRunning simulation..."
	$(VVP) $(COMPILE_OUT)

# Generate waveform (VCD file)
wave: compile
	@echo "\nGenerating waveform..."
	$(VVP) $(COMPILE_OUT) -vcd
	@echo "Waveform saved to $(VCD_OUT)"

# View waveform with GTKWave
view: wave
	$(GTKWAVE) $(VCD_OUT) &

# Clean generated files
clean:
	@echo "Cleaning generated files..."
	rm -f $(COMPILE_OUT) $(VCD_OUT)
	@echo "Clean complete!"

# Help
help:
	@echo "AES S-Box Verilog Simulation Makefile"
	@echo ""
	@echo "Available targets:"
	@echo "  make all       - Compile and run simulation (default)"
	@echo "  make compile   - Compile design and testbench"
	@echo "  make simulate  - Compile and run simulation"
	@echo "  make wave      - Generate VCD waveform file"
	@echo "  make view      - Generate and view waveform with GTKWave"
	@echo "  make clean     - Remove generated files"
	@echo "  make help      - Show this help message"

.PHONY: all compile simulate wave view clean help
