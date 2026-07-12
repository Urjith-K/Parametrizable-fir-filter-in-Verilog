`timescale 1ns/1ps
module fir_filter_fileio_tb;
    reg clk;
    reg rst;
    reg signed [15:0] x_in;
    wire signed [15:0] y_out;

// Instantiating the parameterized version for N = 4
    fir_filter_n #(
        .N(4),
        .COEFFS({4{16'h2000}}) // Explicitly passing four 0.25 coefficients
    ) DUT (
        .clk(clk), .rst(rst), .x_in(x_in), .y_out(y_out)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    integer infile, outfile;
    integer sample_in;
    integer status;

    initial begin
        infile  = $fopen("audio_in.txt", "r");
        outfile = $fopen("audio_out.txt", "w");

        if (infile == 0) begin
            $display("ERROR: could not open audio_in.txt");
            $finish;
        end

        // reset for 2 cycles
        rst = 1;
        x_in = 0;
        #20;
        @(negedge clk);
        rst = 0;

        // TODO: loop over the file.
        // Assuming audio_in.txt contains hex strings (e.g., 4000, 2000, etc.), 
        // we use "%x" or "%h". If it uses decimal integers, use "%d".
        status = $fscanf(infile, "%d\n", sample_in);
        
        while (status == 1) begin
            // Assign the 16-bit sliced sample to the filter input
            x_in = sample_in[15:0];
            
            // Wait one clock cycle until the falling edge so the DUT captures it cleanly
            @(negedge clk);
            
            // Write the current calculated y_out to outfile in hex format (4-character width)
            $fwrite(outfile, "%04x\n", y_out);
            
            // Attempt to read the next sample for the next loop iteration evaluation
            status = $fscanf(infile, "%d\n", sample_in);
        end

        // Flush and close the file descriptors
        $fclose(infile);
        $fclose(outfile);
        $finish;
    end
endmodule