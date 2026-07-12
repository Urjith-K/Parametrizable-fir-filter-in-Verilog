module mac_q15 (
    input wire clk,
    input wire rst,
    input wire signed [15:0] a,
    input wire signed [15:0] b,
    output reg signed [15:0] result
);

    // Internal wire to hold the full 32-bit signed product (combinational)
    wire signed [31:0] product;

    // Signed combinational multiplication
    assign product = a * b;

    // Clocked block for registered output with synchronous reset and saturation
    always @(posedge clk) begin
        if (rst) begin
            result <= 16'sh0000;
        end else begin
            // Check for overflow/underflow by comparing the redundant sign bit (31) 
            // with the actual result sign bit (30).
            if (product[31] != product[30]) begin
                if (product[31] == 1'b0) begin
                    // Positive overflow: Limit to maximum positive value (+0.999969)
                    result <= 16'h7FFF; 
                end else begin
                    // Negative overflow: Limit to maximum negative value (-1.0)
                    result <= 16'h8000; 
                end
            end else begin
                // No overflow: Extract bits [30:15] to maintain Q1.15 format
                result <= product[30:15];
            end
        end
    end

endmodule