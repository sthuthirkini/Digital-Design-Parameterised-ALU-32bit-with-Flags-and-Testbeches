
`timescale 1ns/1ps

module alu32bit_tv_tb();

    parameter WIDTH = 32;

    logic clk, reset;

    logic [WIDTH-1:0] a, b;
    logic [1:0] ALUControl;

    logic [WIDTH-1:0] Result;
    logic [3:0] ALUFlags;

    logic [WIDTH-1:0] expected_result;
    logic [3:0] expected_flags;

    integer vectornum, errors;

    // 102-bit test vectors
    // Indices 0-9 contain test vectors
    // Index 10 is reserved for X-based termination
    logic [101:0] testvectors [0:10];

    // Instantiate Device Under Test (DUT)
    alu32bit #(.WIDTH(WIDTH)) dut (
        .a(a),
        .b(b),
        .ALUControl(ALUControl),
        .Result(Result),
        .ALUFlags(ALUFlags)
    );

    // Generate clock
    always begin
        clk = 1; #5;
        clk = 0; #5;
    end

    // Load test vectors and initialise
    initial begin

        $dumpfile("alu32bit_tv_waveform.vcd");
        $dumpvars(0, alu32bit_tv_tb);

        $readmemb("alu32bit.tv", testvectors);

        vectornum = 0;
        errors = 0;

        reset = 1;
        #27;
        reset = 0;

    end

    // Apply test vectors on positive clock edge
    always @(posedge clk) begin

        if (!reset && testvectors[vectornum] !== {102{1'bx}}) begin

            {a, b, ALUControl, expected_result, expected_flags}
                = testvectors[vectornum];

        end

    end

    // Check outputs on negative clock edge
    always @(negedge clk) begin

        if (!reset) begin

            // Check for end of test vectors
            if (testvectors[vectornum] === {102{1'bx}}) begin

                $display("");
                $display("------------------------------------");
                $display("     ALU TESTBENCH SUMMARY          ");
                $display("------------------------------------");

                $display("Total tests  : %0d", vectornum);
                $display("Passed tests : %0d", vectornum - errors);
                $display("Failed tests : %0d", errors);

                if (errors == 0)
                    $display("RESULT: ALL TESTS PASSED!");
                else
                    $display("RESULT: SOME TESTS FAILED!");

                $display("------------------------------------");

                $finish;

            end

            else begin

                // Compare actual and expected outputs
                if ((Result !== expected_result) ||
                    (ALUFlags !== expected_flags)) begin

                    errors = errors + 1;

                    $display("");
                    $error("TEST %0d FAILED", vectornum + 1);

                    $display("Inputs:");
                    $display("  a           = %h", a);
                    $display("  b           = %h", b);
                    $display("  ALUControl  = %b", ALUControl);

                    $display("Result:");
                    $display("  Expected    = %h", expected_result);
                    $display("  Actual      = %h", Result);

                    $display("Flags (NZCV):");
                    $display("  Expected    = %b", expected_flags);
                    $display("  Actual      = %b", ALUFlags);

                    $display("------------------------------------");

                end

                else begin

                    $display("TEST %0d PASSED | Result=%h | Flags=%b",
                             vectornum + 1, Result, ALUFlags);

                end

                vectornum = vectornum + 1;

            end

        end

    end

endmodule
