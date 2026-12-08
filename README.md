# STM32 Auto-Builder

[![STM32 Build](https://github.com/Empa-Electronics/Stm32-Auto-Builder/actions/workflows/build.yml/badge.svg)](https://github.com/Empa-Electronics/Stm32-Auto-Builder/actions/workflows/build.yml)
[![Create Release](https://github.com/Empa-Electronics/Stm32-Auto-Builder/actions/workflows/release.yml/badge.svg)](https://github.com/Empa-Electronics/Stm32-Auto-Builder/actions/workflows/release.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**Professional CI/CD automation platform for STM32 microcontroller projects with GitHub Actions integration.**

STM32 Auto-Builder provides a robust, enterprise-ready solution for automated building, testing, and releasing of STM32CubeMX projects with Makefile toolchain. It features intelligent cross-platform compatibility, automatic toolchain management, and seamless integration with modern development workflows.

## 🚀 Features

- **🔧 Intelligent Build System**: Automatically detects STM32CubeMX projects with Makefile toolchain
- **⚡ Cross-Platform Support**: Works on macOS (Homebrew), Linux (apt), and GitHub Actions
- **🛠️ Smart Toolchain Management**: Auto-installs ARM GCC 14.3.1 with compatibility fixes
- **📦 Automated Releases**: Tag-triggered releases with firmware artifacts
- **🔍 Path Intelligence**: Automatically fixes absolute linker script paths
- **📊 Build Analytics**: Detailed build reports with memory usage statistics
- **🎯 Multi-MCU Support**: Comprehensive STM32 family support (F1, F4, L4, H7, U3, U5)
- **🔒 Enterprise Ready**: Production-grade CI/CD with artifact management
- **🛡️ Code Quality Assurance**: Integrated static analysis with Cppcheck, Flawfinder, and Clang tools

## 📁 Project Architecture

```
STM32_Project/
├── .github/workflows/
│   ├── build.yml                     # Main CI/CD pipeline
│   ├── release.yml                   # Automated release workflow
│   └── code-quality.yml              # Static analysis and code quality checks
├── Project/                          # 📂 Your STM32CubeMX projects go here
│   └── Test_U3/                      # Example STM32U385xx project
│       ├── Test_U3.ioc               # STM32CubeMX configuration file
│       ├── Makefile                  # Root-level Makefile (generated)
│       ├── STM32U385xx_FLASH.ld      # Linker script
│       ├── STM32U385xx_RAM.ld        # RAM linker script
│       ├── startup_stm32u385xx.s     # Startup assembly file
│       ├── Core/                     # Application source code
│       │   ├── Inc/                  # Header files
│       │   └── Src/                  # Source files (main.c, etc.)
│       ├── Drivers/                  # STM32 HAL drivers
│       │   ├── STM32U3xx_HAL_Driver/ # MCU-specific HAL
│       │   ├── BSP/                  # Board support package
│       │   ├── CMSIS/                # ARM CMSIS libraries
│       │   │   ├── DSP/              # CMSIS DSP library
│       │   │   └── NN/               # CMSIS Neural Network library
│       └── build/                    # Build output directory
│           ├── Test_U3.elf           # Main firmware file
│           ├── Test_U3.hex           # Intel HEX format
│           └── Test_U3.bin           # Binary format
├── scripts/
│   ├── build.sh                      # Intelligent build orchestrator
│   └── configure.sh                  # MCU configuration helper
├── .gitignore                        # STM32-optimized git ignore
└── README.md                         # Comprehensive documentation
```

## 🛠️ Quick Start Guide

### Step 1: Create Your STM32CubeMX Project

1. **Open STM32CubeMX** and create a new project
2. **Select your STM32 microcontroller** (e.g., STM32U385xx)
3. **Configure peripherals** as needed for your application
4. **Go to Project Manager tab**:
   - Set **Project Name** (e.g., `Test_U3`)
   - Set **Toolchain/IDE** to **`Makefile`** ⚡ **(This is crucial!)**
   - Choose **Project Location** inside the `Project/` directory
   - Enable **Generate Under Root** for cleaner structure
5. **Click "Generate Code"** to create the project

### Step 2: Verify Generated Project Structure

STM32CubeMX with Makefile toolchain creates this modern structure:

```text
Project/
└── YourProjectName/
    ├── YourProject.ioc               # ✅ STM32CubeMX configuration
    ├── Makefile                      # ✅ Root-level Makefile (auto-generated)
    ├── STM32XXXXXX_FLASH.ld          # ✅ Linker script
    ├── startup_stm32xxxxxx.s         # ✅ Startup assembly
    ├── Core/
    │   ├── Inc/                      # ✅ Headers
    │   └── Src/                      # ✅ Source (main.c)
    ├── Drivers/                      # ✅ HAL drivers
    │   ├── STM32XXxx_HAL_Driver/     # MCU-specific HAL
    │   ├── BSP/                      # Board support (if applicable)
    │   └── CMSIS/                    # ARM CMSIS libraries
    └── build/                        # ✅ Build output (created during build)
```

### Step 3: Test Locally

Install ARM GCC toolchain:

**macOS:**

```bash
brew install --cask gcc-arm-embedded
```

**Ubuntu/Debian:**

```bash
sudo apt-get install gcc-arm-none-eabi
```

**Build your project:**

```bash
# Make script executable
chmod +x ./scripts/build.sh

# Build with automatic project detection
./scripts/build.sh

# The script will automatically detect your STM32CubeMX project
# and build using the root-level Makefile
```

### Step 4: Push and Automate

```bash
git add .
git commit -m "Add STM32CubeMX project with Makefile toolchain"
git push origin master
```

GitHub Actions will automatically:

- ✅ Detect your STM32CubeMX project (`.ioc` file)
- ✅ Install ARM GCC 14.3.1 toolchain
- ✅ Build firmware using the root-level Makefile
- ✅ Generate `.elf`, `.hex`, and `.bin` files
- ✅ Upload build artifacts
- ✅ Generate build reports

## 🔄 Project Approach: STM32CubeMX + Makefile

This project has been updated to use the **modern STM32CubeMX approach** with **Makefile toolchain** instead of the traditional STM32CubeIDE workflow. Here's why this is better:

### ✅ **STM32CubeMX + Makefile (Recommended)**

- **🎯 Clean Structure**: Root-level Makefile, no nested Debug folders
- **🔧 Cross-Platform**: Works identically on Windows, macOS, and Linux
- **⚡ CI/CD Friendly**: Perfect for automated builds and GitHub Actions
- **📁 Organized**: Clean build output in dedicated `build/` directory
- **🛠️ Toolchain Independent**: Not tied to a specific IDE
- **🔄 Regeneration Safe**: STM32CubeMX can regenerate without breaking builds

### ⚠️ **Legacy STM32CubeIDE Approach (Still Supported)**

- **📂 Nested Structure**: Makefile buried in Debug/Release folders
- **🏢 IDE Dependent**: Requires STM32CubeIDE for Makefile generation
- **🔧 Platform Specific**: IDE behavior varies across platforms
- **📊 Mixed Outputs**: Build files mixed with source code

### 🔧 **Key Technical Differences**

| Aspect | STM32CubeMX + Makefile | STM32CubeIDE |
|--------|------------------------|---------------|
| **Project File** | `*.ioc` | `.project` + `.cproject` |
| **Makefile Location** | Root directory | `Debug/` or `Release/` |
| **Build Output** | `build/` directory | `Debug/` or `Release/` |
| **Regeneration** | Safe, preserves custom code | May overwrite customizations |
| **CI/CD Integration** | Native support | Requires build step |
| **Cross-Platform** | Identical behavior | IDE-dependent |

## 🏗️ CI/CD Workflows

### Main Build Pipeline (`build.yml`)

**Triggers:**
- Push to `master` or `develop` branches
- Pull requests to `master`

**Process:**
1. **Environment Setup**: Ubuntu latest with build dependencies
2. **Toolchain Installation**: ARM GCC 14.3.1 with cross-platform support
3. **Smart Building**: Automatic project detection and building
4. **Artifact Management**: Upload .elf firmware files
5. **Reporting**: Memory usage and build statistics

### Release Automation (`release.yml`)

**Triggers:**
- Version tags (e.g., `v1.0.0`, `v2.1.3`)

**Process:**
1. **Build Execution**: Complete firmware compilation
2. **Asset Preparation**: Package .elf files for distribution
3. **Release Creation**: Automatic GitHub release with changelog
4. **Artifact Publishing**: Downloadable firmware binaries

**Create a release:**
```bash
# Tag your version
git tag v1.0.0 -m "Release version 1.0.0

Features:
- Initial firmware release
- STM32U385RG support
- Basic GPIO functionality"

# Push the tag to trigger release
git push origin v1.0.0
```

### Code Quality Analysis (`code-quality.yml`)

**Triggers:**
- Push to `master` or `develop` branches
- Pull requests to `master`
- Manual workflow dispatch

**Static Analysis Tools:**
- **Cppcheck**: Detects bugs, undefined behavior, and code quality issues
- **Flawfinder**: Security vulnerability scanner for C/C++ code
- **Clang-Format**: Code formatting verification and style checking
- **Clang-Tidy**: Advanced static analysis and linting

**Process:**
1. **Source Discovery**: Automatically finds C/C++ files (excludes HAL drivers)
2. **Static Analysis**: Runs multiple analysis tools in parallel
3. **Security Scan**: Checks for common security vulnerabilities
4. **Format Verification**: Ensures consistent code styling
5. **Report Generation**: Creates detailed analysis reports with recommendations
6. **Artifact Upload**: Saves analysis results for review

**Manual Trigger:**
```bash
# Trigger code quality analysis manually
gh workflow run code-quality.yml
```

## 🔧 Advanced Configuration

### Multi-MCU Support

The system automatically detects and configures builds for various STM32 families:

| MCU Family | Example Models | CPU Core | FPU Support |
|------------|----------------|----------|-------------|
| STM32F1    | F103C8, F103RB | Cortex-M3 | None |
| STM32F4    | F407VG, F411RE, F429ZI | Cortex-M4 | FPv4-SP |
| STM32L4    | L476RG, L432KC | Cortex-M4 | FPv4-SP |
| STM32H7    | H743ZI, H750VB | Cortex-M7 | FPv5-D16 |
| STM32U3    | U385RG | Cortex-M33 | FPv5-SP |
| STM32U5    | U585AI | Cortex-M33 | FPv5-SP |

### Build Script Intelligence

The `build.sh` script provides:

- **🔍 Automatic Project Detection**: Scans for STM32CubeMX projects (`.ioc` files) and legacy STM32CubeIDE projects
- **� Smart Makefile Detection**: Handles both root-level Makefiles and nested Debug/Release folders
- **�🛠️ Path Fixing**: Converts absolute linker script paths to relative
- **⚙️ Compiler Compatibility**: Handles GCC version differences and removes unsupported flags
- **📊 Build Analytics**: Memory usage reports and file size analysis
- **🔄 Multi-Configuration**: Debug/Release build support
- **🧹 Clean Builds**: Automatic cleaning and dependency management

### Custom Build Configuration

**Environment Variables:**
```bash
export TOOLCHAIN_PATH="/custom/arm-gcc/path"
export BUILD_TYPE="Release"
export MCU_MODEL="STM32F407VG"
```

**CMake Support:**
For advanced projects, create `CMakeLists.txt`:

```cmake
cmake_minimum_required(VERSION 3.16)
project(MySTM32Project)

# Toolchain configuration
set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR ARM)
set(CMAKE_C_COMPILER arm-none-eabi-gcc)
set(CMAKE_CXX_COMPILER arm-none-eabi-g++)

# MCU-specific settings
set(MCU_MODEL STM32U385RG)
set(CPU_PARAMETERS 
    -mcpu=cortex-m33
    -mthumb
    -mfpu=fpv5-sp-d16
    -mfloat-abi=hard
)

# Source files
file(GLOB_RECURSE SOURCES 
    "Core/Src/*.c"
    "Drivers/**/*.c"
    "startup/*.s"
)

# Include directories
include_directories(
    Core/Inc
    Drivers/STM32U3xx_HAL_Driver/Inc
    Drivers/CMSIS/Device/ST/STM32U3xx/Include
    Drivers/CMSIS/Include
)

# Executable target
add_executable(${PROJECT_NAME} ${SOURCES})

# Compiler flags
target_compile_options(${PROJECT_NAME} PRIVATE
    ${CPU_PARAMETERS}
    -Wall -Wextra -Wpedantic
    -O2 -g3
    -fdata-sections -ffunction-sections
    -fstack-usage
)

# Linker configuration
target_link_options(${PROJECT_NAME} PRIVATE
    ${CPU_PARAMETERS}
    -T${CMAKE_SOURCE_DIR}/STM32U385RGTXQ_FLASH.ld
    -Wl,--gc-sections
    -Wl,--print-memory-usage
    --specs=nano.specs
)

# Post-build commands
add_custom_command(TARGET ${PROJECT_NAME} POST_BUILD
    COMMAND arm-none-eabi-objcopy -O binary ${PROJECT_NAME} ${PROJECT_NAME}.bin
    COMMAND arm-none-eabi-objcopy -O ihex ${PROJECT_NAME} ${PROJECT_NAME}.hex
    COMMAND arm-none-eabi-size ${PROJECT_NAME}
)
```

## 🔍 Troubleshooting Guide

### Common Build Issues

| Issue | Symptoms | Solution |
|-------|----------|----------|
| **Toolchain Not Found** | `arm-none-eabi-gcc: command not found` | Install ARM GCC or check PATH |
| **Linker Script Error** | `cannot open linker script file` | Ensure .ld file exists and paths are relative |
| **Missing Dependencies** | Undefined references during linking | Check all source files are included |
| **Memory Overflow** | `region 'FLASH' overflowed` | Optimize code or check memory configuration |

### Debug Workflow

1. **Local Build Test:**
   ```bash
   ./scripts/build.sh
   # Check for errors and fix locally first
   ```

2. **Verify Project Structure:**
   ```bash
   find Project/ -name "*.project" -o -name "makefile"
   # Should show your .project and generated makefiles
   ```

3. **Check GitHub Actions Logs:**
   - Navigate to Actions tab in your repository
   - Review build logs for specific error messages
   - Check artifact uploads

4. **Validate Dependencies:**
   ```bash
   # Ensure all required files exist
   ls Project/YourProject/.project
   ls Project/YourProject/Debug/makefile
   ls Project/YourProject/*.ld
   ```

### Advanced Debugging

**Enable verbose build output:**
```bash
export VERBOSE=1
./scripts/build.sh
```

**Check ARM GCC compatibility:**
```bash
arm-none-eabi-gcc --version
# Should show version 14.3.1 or compatible
```

**Validate linker script syntax:**
```bash
arm-none-eabi-ld --verbose your_linker_script.ld
```

## 🤝 Contributing

We welcome contributions! Here's how to get started:

### Development Workflow

1. **Fork** the repository
2. **Create** a feature branch: `git checkout -b feature/amazing-feature`
3. **Add** your STM32 project to `Project/` folder
4. **Test** locally: `./scripts/build.sh`
5. **Commit** changes: `git commit -m "Add amazing feature"`
6. **Push** branch: `git push origin feature/amazing-feature`
7. **Create** Pull Request

### Contribution Guidelines

- ✅ **Test locally** before submitting
- ✅ **Follow** existing project structure
- ✅ **Include** comprehensive commit messages
- ✅ **Update** documentation for new features
- ✅ **Ensure** CI/CD passes

### Adding New MCU Support

1. Update `scripts/configure.sh` with new MCU configurations
2. Test with a sample project
3. Update documentation with supported models

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🌟 Acknowledgments

- **STMicroelectronics** for STM32CubeMX, STM32CubeIDE, and HAL libraries
- **ARM** for GNU Toolchain and CMSIS libraries
- **GitHub Actions** community for CI/CD inspiration
- **Contributors** who help improve this platform

## 📞 Support

- 🐛 **Issues**: [GitHub Issues](https://github.com/Empa-Electronics/Stm32-Auto-Builder/issues)
- 💬 **Discussions**: [GitHub Discussions](https://github.com/Empa-Electronics/Stm32-Auto-Builder/discussions)
- 📧 **Contact**: [Empa Electronics](https://github.com/Empa-Electronics)

---

**Ready to automate your STM32 development?** Add your project to the `Project/` folder and let GitHub Actions handle the rest! 🚀
