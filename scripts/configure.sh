#!/bin/bash

# STM32 Configuration Script
# This script helps configure the build for different STM32 microcontrollers

# Common STM32 configurations
declare -A STM32_CONFIGS

# STM32F4 Series
STM32_CONFIGS["STM32F407VG"]="cortex-m4 fpv4-sp-d16 hard"
STM32_CONFIGS["STM32F411RE"]="cortex-m4 fpv4-sp-d16 hard"
STM32_CONFIGS["STM32F429ZI"]="cortex-m4 fpv4-sp-d16 hard"

# STM32F1 Series
STM32_CONFIGS["STM32F103C8"]="cortex-m3 none soft"
STM32_CONFIGS["STM32F103RB"]="cortex-m3 none soft"

# STM32L4 Series
STM32_CONFIGS["STM32L476RG"]="cortex-m4 fpv4-sp-d16 hard"
STM32_CONFIGS["STM32L432KC"]="cortex-m4 fpv4-sp-d16 hard"

# STM32H7 Series
STM32_CONFIGS["STM32H743ZI"]="cortex-m7 fpv5-d16 hard"
STM32_CONFIGS["STM32H750VB"]="cortex-m7 fpv5-d16 hard"

# STM32U5 Series
STM32_CONFIGS["STM32U585AI"]="cortex-m33 fpv5-sp-d16 hard"

# STM32U3 Series
STM32_CONFIGS["STM32U385RG"]="cortex-m33 fpv5-sp-d16 hard"

# Function to get configuration for a specific MCU
get_mcu_config() {
    local mcu=$1
    if [[ -n "${STM32_CONFIGS[$mcu]}" ]]; then
        echo "${STM32_CONFIGS[$mcu]}"
    else
        echo "cortex-m4 fpv4-sp-d16 hard"  # Default fallback
    fi
}

# Function to generate compiler flags
generate_flags() {
    local mcu=$1
    local config=$(get_mcu_config "$mcu")
    read -r cpu fpu float_abi <<< "$config"
    
    echo "MCU Configuration for $mcu:"
    echo "  CPU: $cpu"
    echo "  FPU: $fpu"
    echo "  Float ABI: $float_abi"
    echo ""
    echo "Compiler flags:"
    echo "  -mcpu=$cpu"
    echo "  -mthumb"
    if [[ "$fpu" != "none" ]]; then
        echo "  -mfpu=$fpu"
        echo "  -mfloat-abi=$float_abi"
    fi
    echo ""
}

# Main execution
if [[ $# -eq 0 ]]; then
    echo "STM32 Configuration Helper"
    echo "Usage: $0 <MCU_MODEL>"
    echo ""
    echo "Supported MCUs:"
    for mcu in "${!STM32_CONFIGS[@]}"; do
        echo "  $mcu"
    done
    echo ""
    echo "Example: $0 STM32F407VG"
else
    generate_flags "$1"
fi
