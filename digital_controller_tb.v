`timescale 1ns/1ps

module digital_controller_tb;
    reg reset, enable, input_a, input_b;
    wire output_y;
    reg expected;
    integer i;
    integer pass_count;
    integer fail_count;

    reg [4:0] vectors [0:15];

    digital_controller dut (
        .reset(reset),
        .enable(enable),
        .input_a(input_a),
        .input_b(input_b),
        .output_y(output_y)
    );

    initial begin
        // {reset, enable, input_a, input_b, expected_output}
        vectors[0]  = 5'b00000;
        vectors[1]  = 5'b00010;
        vectors[2]  = 5'b00100;
        vectors[3]  = 5'b00110;
        vectors[4]  = 5'b01000;
        vectors[5]  = 5'b01010;
        vectors[6]  = 5'b01100;
        vectors[7]  = 5'b01111;
        vectors[8]  = 5'b10000;
        vectors[9]  = 5'b10010;
        vectors[10] = 5'b10100;
        vectors[11] = 5'b10110;
        vectors[12] = 5'b11000;
        vectors[13] = 5'b11010;
        vectors[14] = 5'b11100;
        vectors[15] = 5'b11110;

        pass_count = 0;
        fail_count = 0;

        $display("case reset enable A B | expected observed result");
        for (i = 0; i < 16; i = i + 1) begin
            {reset, enable, input_a, input_b, expected} = vectors[i];
            #10;
            if (output_y === expected) begin
                pass_count = pass_count + 1;
                $display("T%02d   %b     %b    %b %b |    %b        %b     PASS",
                         i+1, reset, enable, input_a, input_b, expected, output_y);
            end else begin
                fail_count = fail_count + 1;
                $display("T%02d   %b     %b    %b %b |    %b        %b     FAIL",
                         i+1, reset, enable, input_a, input_b, expected, output_y);
            end
        end

        // Diagnostic case: missing/unknown input is represented by X in simulation.
        reset = 0; enable = 1; input_a = 1'bx; input_b = 1;
        #10;
        $display("MISSING INPUT: input_a=X, observed output_y=%b (expected unknown/X)", output_y);

        // Constraint diagnostic: controls and data are expected to be binary 0/1.
        // X on reset represents an invalid/unknown control value in simulation.
        reset = 1'bx; enable = 1; input_a = 1; input_b = 1;
        #10;
        $display("CONSTRAINT CHECK: reset=X, observed output_y=%b (unknown-state diagnostic)", output_y);

        $display("SUMMARY: %0d PASS, %0d FAIL out of 16 supplied binary cases",
                 pass_count, fail_count);
        $finish;
    end
endmodule
