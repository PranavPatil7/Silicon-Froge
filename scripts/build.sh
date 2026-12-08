#!/bin/bash

# STM32 Project Build Script
# This script can be used locally and in CI/CD

set -e

PROJECT_DIR="Project"
BUILD_TYPE="${1:-Debug}"  # Default to Debug build

# Auto-detect ARM GCC toolchain path
if command -v arm-none-eabi-gcc >/dev/null 2>&1; then
    TOOLCHAIN_PATH=$(dirname "$(which arm-none-eabi-gcc)")
elif [ -d "/opt/gcc-arm-none-eabi/bin" ]; then
    TOOLCHAIN_PATH="/opt/gcc-arm-none-eabi/bin"
elif [ -d "/opt/homebrew/bin" ] && [ -f "/opt/homebrew/bin/arm-none-eabi-gcc" ]; then
    TOOLCHAIN_PATH="/opt/homebrew/bin"
else
    TOOLCHAIN_PATH="${TOOLCHAIN_PATH:-/usr/local/bin}"
fi

echo "========================================="
echo "STM32 Project Build Script"
echo "========================================="
echo "Project Directory: $PROJECT_DIR"
echo "Build Type: $BUILD_TYPE"
echo "Toolchain Path: $TOOLCHAIN_PATH"
echo "========================================="

# Add toolchain to PATH if not already there
if [[ ":$PATH:" != *":$TOOLCHAIN_PATH:"* ]]; then
    export PATH="$TOOLCHAIN_PATH:$PATH"
fi

# Verify ARM GCC is available
if ! command -v arm-none-eabi-gcc >/dev/null 2>&1; then
    echo "Error: arm-none-eabi-gcc not found in PATH!"
    echo "Please install ARM GCC toolchain:"
    echo "  macOS: brew install --cask gcc-arm-embedded"
    echo "  Linux: sudo apt-get install gcc-arm-none-eabi"
    exit 1
fi

echo "Using ARM GCC: $(which arm-none-eabi-gcc)"
echo "Version: $(arm-none-eabi-gcc --version | head -n1)"
echo ""

# Check if project directory exists
if [ ! -d "$PROJECT_DIR" ]; then
    echo "Error: Project directory '$PROJECT_DIR' not found!"
    echo "Please place your STM32CubeIDE project in the Project folder."
    exit 1
fi

cd "$PROJECT_DIR"

# Find STM32 projects and build them
PROJECT_FOUND=false
BUILD_DIR=""

# Look for STM32 projects (STM32CubeIDE .project files or STM32CubeMX .ioc files)
for project_folder in */; do
    project_name=$(basename "$project_folder")
    
    # Check for STM32CubeIDE project
    if [ -f "${project_folder}.project" ]; then
        echo "Found STM32CubeIDE project: $project_folder"
        cd "$project_folder"
        PROJECT_FOUND=true
        
        # Look for Makefile in Debug, Release, or project root
        if [ -f "Debug/makefile" ] || [ -f "Debug/Makefile" ]; then
            BUILD_DIR="Debug"
            echo "Found build files in Debug folder"
        elif [ -f "Release/makefile" ] || [ -f "Release/Makefile" ]; then
            BUILD_DIR="Release"
            echo "Found build files in Release folder"
        elif [ -f "makefile" ] || [ -f "Makefile" ]; then
            BUILD_DIR="."
            echo "Found build files in project root"
        else
            echo "Warning: No Makefile found in $project_folder"
            echo "Skipping this project..."
            cd ..
            continue
        fi
    # Check for STM32CubeMX project
    elif [ -f "${project_folder}"*.ioc ] || (cd "$project_folder" && ls *.ioc >/dev/null 2>&1); then
        echo "Found STM32CubeMX project: $project_folder"
        cd "$project_folder"
        PROJECT_FOUND=true
        
        # Modern STM32CubeMX projects have Makefile in project root
        if [ -f "Makefile" ] || [ -f "makefile" ]; then
            BUILD_DIR="."
            echo "Found build files in project root"
        else
            echo "Warning: No Makefile found in $project_folder"
            echo "Skipping this project..."
            cd ..
            continue
        fi
    else
        # No valid project found in this folder
        continue
    fi
    
    # Build the project
    cd "$BUILD_DIR"
    
    if [ -f "makefile" ] || [ -f "Makefile" ]; then
        echo "Building with make in $(pwd)..."
        
        # Check if makefile or any subdir.mk files contain unsupported GCC flags
        MAKEFILE_TO_CHECK=""
        if [ -f "makefile" ]; then
            MAKEFILE_TO_CHECK="makefile"
        else
            MAKEFILE_TO_CHECK="Makefile"
        fi
        
        # Fix absolute paths to linker scripts in makefile
        LINKER_SCRIPT_FIXED=false
        if grep -q "/.*STM32.*\.ld" "$MAKEFILE_TO_CHECK" 2>/dev/null; then
            echo "Warning: Found absolute paths to linker scripts in makefile"
            echo "Creating temporary makefile with fixed relative paths..."
            
            # Create a copy of the makefile to fix
            cp "$MAKEFILE_TO_CHECK" "${MAKEFILE_TO_CHECK}.fixed"
            
            # Find linker script files in the parent directory
            for ld_file in $(find .. -maxdepth 1 -name "*.ld" 2>/dev/null); do
                ld_basename=$(basename "$ld_file")
                echo "Fixing path for linker script: $ld_basename"
                
                # Replace absolute paths with relative paths in the fixed copy
                if [[ "$OSTYPE" == "darwin"* ]]; then
                    # macOS sed syntax
                    sed -i '' "s|[^[:space:]\"]*/${ld_basename}|../${ld_basename}|g" "${MAKEFILE_TO_CHECK}.fixed"
                else
                    # Linux sed syntax
                    sed -i "s|[^[:space:]\"]*/${ld_basename}|../${ld_basename}|g" "${MAKEFILE_TO_CHECK}.fixed"
                fi
            done
            
            LINKER_SCRIPT_FIXED=true
            MAKEFILE_TO_CHECK="${MAKEFILE_TO_CHECK}.fixed"
        fi
        
        # Check main makefile and all subdir.mk files for unsupported flags
        UNSUPPORTED_FLAGS_FOUND=false
        if grep -q "\-fcyclomatic-complexity" "$MAKEFILE_TO_CHECK" 2>/dev/null; then
            UNSUPPORTED_FLAGS_FOUND=true
        fi
        
        # Check all subdir.mk files
        for subdir_mk in $(find . -name "subdir.mk" 2>/dev/null); do
            if grep -q "\-fcyclomatic-complexity" "$subdir_mk" 2>/dev/null; then
                UNSUPPORTED_FLAGS_FOUND=true
                break
            fi
        done
        
        if [ "$UNSUPPORTED_FLAGS_FOUND" = true ]; then
            echo "Warning: Detected unsupported GCC flag '-fcyclomatic-complexity'"
            echo "This is usually caused by newer ARM GCC versions that don't support this flag."
            echo "Temporarily removing the unsupported flag for this build..."
            
            # If we haven't already created a fixed makefile for linker scripts, create one now
            if [ "$LINKER_SCRIPT_FIXED" = false ]; then
                cp "$MAKEFILE_TO_CHECK" "${MAKEFILE_TO_CHECK}.fixed"
                MAKEFILE_TO_CHECK="${MAKEFILE_TO_CHECK}.fixed"
            fi
            
            # Remove unsupported flags from the fixed makefile
            if [[ "$OSTYPE" == "darwin"* ]]; then
                sed -i '' 's/-fcyclomatic-complexity//g' "$MAKEFILE_TO_CHECK"
            else
                sed -i 's/-fcyclomatic-complexity//g' "$MAKEFILE_TO_CHECK"
            fi
            
            # Create fixed versions of all subdir.mk files
            for subdir_mk in $(find . -name "subdir.mk" 2>/dev/null); do
                sed 's/-fcyclomatic-complexity//g' "$subdir_mk" > "${subdir_mk}.fixed"
                mv "${subdir_mk}.fixed" "$subdir_mk"
            done
        fi
        
        # Build with the (possibly fixed) makefile
        MAKEFILE_NAME="$MAKEFILE_TO_CHECK"
        make clean -f "$MAKEFILE_NAME"
        make all -f "$MAKEFILE_NAME" -j$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)
        
        # Clean up temporary files and restore originals
        if [ "$UNSUPPORTED_FLAGS_FOUND" = true ]; then
            # Restore original subdir.mk files from git if available
            if command -v git >/dev/null 2>&1 && git rev-parse --git-dir >/dev/null 2>&1; then
                echo "Restoring original subdir.mk files..."
                for subdir_mk in $(find . -name "subdir.mk" 2>/dev/null); do
                    git checkout HEAD -- "$subdir_mk" 2>/dev/null || true
                done
            fi
        fi
        
        # Remove temporary fixed makefile if created
        if [ -f "makefile.fixed" ]; then
            rm -f "makefile.fixed"
        elif [ -f "Makefile.fixed" ]; then
            rm -f "Makefile.fixed"
        fi
    fi
    
    # Go back to project directory
    cd ..
    if [ "$BUILD_DIR" != "." ]; then
        cd ..
    fi
    break
done

# If no STM32 project found, try CMake or direct Makefile
if [ "$PROJECT_FOUND" = false ]; then
    if [ -f "CMakeLists.txt" ]; then
        echo "Found CMakeLists.txt, building with CMake..."
        mkdir -p build
        cd build
        cmake -DCMAKE_BUILD_TYPE=$BUILD_TYPE ..
        make
        cd ..
    elif [ -f "makefile" ] || [ -f "Makefile" ]; then
        echo "Found Makefile in project root, building with make..."
        make clean
        make all -j$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)
    else
        echo "Error: No STM32 project, Makefile, or CMakeLists.txt found!"
        echo ""
        echo "Expected project structure:"
        echo "Project/"
        echo "├── YourProjectName/"
        echo "│   ├── .project              # STM32CubeIDE project file"
        echo "│   │   OR"
        echo "│   ├── *.ioc                 # STM32CubeMX project file"
        echo "│   ├── Makefile              # Root-level Makefile (modern)"
        echo "│   │   OR"
        echo "│   ├── Debug/               # Build configuration (legacy)"
        echo "│   │   ├── makefile         # Generated makefile"
        echo "│   │   └── sources.mk       # Generated sources"
        echo "│   ├── Core/                # Source code"
        echo "│   └── Drivers/             # HAL drivers"
        echo ""
        echo "To generate build files:"
        echo "STM32CubeIDE:"
        echo "1. Open your project in STM32CubeIDE"
        echo "2. Build the project once (Ctrl+B or Project -> Build Project)"
        echo "3. This will generate the makefile in Debug/ folder"
        echo ""
        echo "STM32CubeMX:"
        echo "1. Open your .ioc file in STM32CubeMX"
        echo "2. Go to Project Manager tab"
        echo "3. Set Toolchain/IDE to 'Makefile'"
        echo "4. Generate code - this creates root-level Makefile"
        exit 1
    fi
fi

echo ""
echo "Build completed successfully!"
echo ""

# List generated files
echo "Generated files:"
find . -name "*.elf" -o -name "*.bin" -o -name "*.hex" | while read file; do
    size=$(stat -c%s "$file" 2>/dev/null || stat -f%z "$file" 2>/dev/null || echo "unknown")
    echo "  $file ($size bytes)"
done
