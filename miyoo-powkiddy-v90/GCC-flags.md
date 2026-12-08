# GCC Compiler Flags for Powkiddy V90 (ARM Cortex-A8)

To compile software for the **Powkiddy V90** (which uses the **Allwinner F1C100S SoC** based on the **ARM Cortex-A8** architecture), use the following GCC flags:

## Compiler Flags: CFLAGS

- `-mcpu=cortex-a8`  
  Target the ARM Cortex-A8 processor.

- `-mfpu=vfpv3-d16`  
  Enable VFPv3 with double-precision support (for floating-point operations).

- `-mfloat-abi=hard`  
  Use hardware floating-point instructions (recommended for ARM Cortex-A8).

- `-mthumb`  
  Use Thumb instructions to reduce code size and improve performance.

- `-O2`  
  Optimization level 2 (balanced between performance and size).

- `-fomit-frame-pointer`  
  Omit the frame pointer to further optimize performance.

- `-ffast-math`  
  Enable fast math optimizations (use with caution as it may break some floating-point operations).

- `-std=c99`  
  Use the C99 standard for C programs (if applicable).

## Example Compilation Command

```bash
arm-linux-gnueabihf-gcc -mcpu=cortex-a8 -mfpu=vfpv3-d16 -mfloat-abi=hard -mthumb -O2 -fomit-frame-pointer -ffast-math -std=c99 -o myprogram myprogram.c

