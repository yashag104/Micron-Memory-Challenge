#!/bin/bash

# AES S-Box Simulation Runner Script
# This script provides instructions for running the Verilog simulation

echo "=============================================="
echo "   AES S-Box Verilog Simulation"
echo "=============================================="
echo ""

# Check if iverilog is installed
if command -v iverilog &> /dev/null; then
    echo "✓ Icarus Verilog detected"
    echo ""
    echo "Compiling design..."
    iverilog -o aes_sbox_sim aes_sbox.v aes_sbox_tb.v
    
    if [ $? -eq 0 ]; then
        echo "✓ Compilation successful"
        echo ""
        echo "Running simulation..."
        echo ""
        vvp aes_sbox_sim
    else
        echo "✗ Compilation failed"
        exit 1
    fi
else
    echo "⚠ Icarus Verilog (iverilog) not found"
    echo ""
    echo "To install on Ubuntu/Debian:"
    echo "  sudo apt-get install iverilog"
    echo ""
    echo "To install on macOS:"
    echo "  brew install icarus-verilog"
    echo ""
    echo "To install on Windows:"
    echo "  Download from: http://bleyer.org/icarus/"
    echo ""
    echo "=============================================="
    echo ""
    echo "Alternative: Use an online Verilog simulator:"
    echo "  - EDA Playground: https://www.edaplayground.com/"
    echo "  - Copy aes_sbox.v and aes_sbox_tb.v to the site"
    echo "  - Select 'Icarus Verilog' as simulator"
    echo "  - Click 'Run'"
    echo ""
    echo "=============================================="
    echo ""
    echo "Manual compilation commands:"
    echo "  iverilog -o aes_sbox_sim aes_sbox.v aes_sbox_tb.v"
    echo "  vvp aes_sbox_sim"
    echo ""
    exit 1
fi
