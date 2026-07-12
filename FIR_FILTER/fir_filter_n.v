module fir_filter_n #(
    parameter N = 4,
    parameter [16*N-1:0] COEFFS = {N{16'h2666}}   // Flattened array: N coeffs, 16 bits each
)(
    input  wire clk,
    input  wire rst,
    input  wire signed [15:0] x_in,
    output reg  signed [15:0] y_out
);

    // Headroom formula calculates dynamic bit growth based on N taps
    localparam SUM_WIDTH = 16 + $clog2(N);

    // Shift register memory array
    reg signed [15:0] x_reg [0:N-1];
    integer i;

    // TODO 1: Procedural shift register implementation
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < N; i = i + 1) begin
                x_reg[i] <= 16'sh0000;
            end
        end else begin
            x_reg[0] <= x_in;
            for (i = 1; i < N; i = i + 1) begin
                x_reg[i] <= x_reg[i-1];
            end
        end
    end

    // Array to gather product outputs from the generated MAC blocks
    wire signed [15:0] products [0:N-1];

    // TODO 2: Structural generate block instantiation of N MAC units
    genvar g;
    generate
        for (g = 0; g < N; g = g + 1) begin : mac_gen
            mac_q15 mac_inst (
                .clk(clk),
                .rst(rst),
                .a(x_reg[g]),
                .b(COEFFS[g*16 +: 16]), // Extracting indexed 16-bit coefficient slices
                .result(products[g])
            );
        end
    endgenerate

    reg signed [SUM_WIDTH-1:0] sum;
    integer k;
    
    // TODO 3: Procedural combinational summation loop
    always @(*) begin
        sum = {SUM_WIDTH{1'b0}}; // Initialize accumulator to 0
        for (k = 0; k < N; k = k + 1) begin
            // Sign-extended accumulation happens automatically because all components are signed
            sum = sum + products[k]; 
        end
    end

    // TODO 4: Robust dynamic width saturation logic block
    always @(*) begin
        // Check if all bits from the MSB down to bit 15 are identical
        if (sum[SUM_WIDTH-1:15] != {(SUM_WIDTH-15){sum[SUM_WIDTH-1]}}) begin
            if (sum[SUM_WIDTH-1] == 1'b0) begin
                y_out = 16'h7FFF; // Positive overflow saturation
            end else begin
                y_out = 16'h8000; // Negative overflow saturation
            end
        end else begin
            y_out = sum[15:0];    // Safe to slice out the low 16 bits
        end
    end

endmodule