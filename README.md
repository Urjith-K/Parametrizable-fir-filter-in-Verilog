# Parameterizable FIR Digital Filter Core

A parameterizable $N$-tap Finite Impulse Response (FIR) digital filter implemented in Verilog for real-time discrete-time convolution of streaming audio signals. 

## Architecture
- **Fixed-Point Engine:** Implements custom $Q1.15$ signed Multiply-Accumulate (MAC) units.
- **Dynamic Headroom Architecture:** Features an optimized accumulator width calculated as $16 + \lceil\log_2 N\rceil$ bits to allow full sign-extension without wrap-around errors.
- **Overflow Saturation Logic:** Truncates data safely to a 16-bit target output by ensuring upper sign-extension blocks match before committing, clipping clean peak outputs at `16'h7FFF` (+max) and `16'h8000` (-max).

## Verification Workflow
The implementation features a regression-testing framework built using Verilog File I/O system tasks (`$fscanf`/`$fwrite`) to stream binary text formats of real audio datasets through the hardware core to verify bit-level algorithmic accuracy against a golden behavioral model.
