
`timescale 1ns/1ps

module alu32bit_sc_tb();

    logic [31:0] a, b;
    logic [1:0]  ALUControl;
    logic [31:0] Result;
    logic [3:0]  ALUFlags;

    logic [31:0] expected_result;
    logic [3:0]  expected_flags;

    integer test_count;
    integer error_count;

    // Instantiate Device Under Test (DUT)
    alu32bit dut (
        .a(a),
        .b(b),
        .ALUControl(ALUControl),
        .Result(Result),
        .ALUFlags(ALUFlags)
    );

    initial begin

        $dumpfile("alu32bit_sc_waveform.vcd");
        $dumpvars(0, alu32bit_sc_tb);

        test_count = 0;
        error_count = 0;

        // TEST 1: ADDITION
        a = 32'd5;
        b = 32'd3;
        ALUControl = 2'b00;
        expected_result = 32'd8;
        expected_flags = 4'b0000;
        #10;

        test_count = test_count + 1;
        if (Result !== expected_result || ALUFlags !== expected_flags) begin
            error_count = error_count + 1;
            $error("TEST 1 FAILED: ADDITION");
        end
        else
            $display("TEST 1 PASSED: ADDITION");

        // TEST 2: SUBTRACTION
        a = 32'd5;
        b = 32'd3;
        ALUControl = 2'b01;
        expected_result = 32'd2;
        expected_flags = 4'b0010;
        #10;

        test_count = test_count + 1;
        if (Result !== expected_result || ALUFlags !== expected_flags) begin
            error_count = error_count + 1;
            $error("TEST 2 FAILED: SUBTRACTION");
        end
        else
            $display("TEST 2 PASSED: SUBTRACTION");

        // TEST 3: UNSIGNED ADDITION OVERFLOW
        a = 32'hFFFFFFFF;
        b = 32'd1;
        ALUControl = 2'b00;
        expected_result = 32'h00000000;
        expected_flags = 4'b0110;
        #10;

        test_count = test_count + 1;
        if (Result !== expected_result || ALUFlags !== expected_flags) begin
            error_count = error_count + 1;
            $error("TEST 3 FAILED: UNSIGNED ADDITION OVERFLOW");
        end
        else
            $display("TEST 3 PASSED: UNSIGNED ADDITION OVERFLOW");

        // TEST 4: SUBTRACTION WITH BORROW
        a = 32'd0;
        b = 32'd1;
        ALUControl = 2'b01;
        expected_result = 32'hFFFFFFFF;
        expected_flags = 4'b1000;
        #10;

        test_count = test_count + 1;
        if (Result !== expected_result || ALUFlags !== expected_flags) begin
            error_count = error_count + 1;
            $error("TEST 4 FAILED: SUBTRACTION WITH BORROW");
        end
        else
            $display("TEST 4 PASSED: SUBTRACTION WITH BORROW");

        // TEST 5: SIGNED ADDITION OVERFLOW
        a = 32'h7FFFFFFF;
        b = 32'd1;
        ALUControl = 2'b00;
        expected_result = 32'h80000000;
        expected_flags = 4'b1001;
        #10;

        test_count = test_count + 1;
        if (Result !== expected_result || ALUFlags !== expected_flags) begin
            error_count = error_count + 1;
            $error("TEST 5 FAILED: SIGNED ADDITION OVERFLOW");
        end
        else
            $display("TEST 5 PASSED: SIGNED ADDITION OVERFLOW");

        // TEST 6: SIGNED SUBTRACTION OVERFLOW
        a = 32'h80000000;
        b = 32'd1;
        ALUControl = 2'b01;
        expected_result = 32'h7FFFFFFF;
        expected_flags = 4'b0011;
        #10;

        test_count = test_count + 1;
        if (Result !== expected_result || ALUFlags !== expected_flags) begin
            error_count = error_count + 1;
            $error("TEST 6 FAILED: SIGNED SUBTRACTION OVERFLOW");
        end
        else
            $display("TEST 6 PASSED: SIGNED SUBTRACTION OVERFLOW");

        // TEST 7: AND OPERATION
        a = 32'hFFFF0000;
        b = 32'h0FF00FF0;
        ALUControl = 2'b10;
        expected_result = 32'h0FF00000;
        expected_flags = 4'b0000;
        #10;

        test_count = test_count + 1;
        if (Result !== expected_result || ALUFlags !== expected_flags) begin
            error_count = error_count + 1;
            $error("TEST 7 FAILED: AND OPERATION");
        end
        else
            $display("TEST 7 PASSED: AND OPERATION");

        // TEST 8: OR OPERATION
        a = 32'hFFFF0000;
        b = 32'h0000FFFF;
        ALUControl = 2'b11;
        expected_result = 32'hFFFFFFFF;
        expected_flags = 4'b1000;
        #10;

        test_count = test_count + 1;
        if (Result !== expected_result || ALUFlags !== expected_flags) begin
            error_count = error_count + 1;
            $error("TEST 8 FAILED: OR OPERATION");
        end
        else
            $display("TEST 8 PASSED: OR OPERATION");

        // TEST 9: ZERO RESULT FROM AND
        a = 32'h00000000;
        b = 32'hFFFFFFFF;
        ALUControl = 2'b10;
        expected_result = 32'h00000000;
        expected_flags = 4'b0100;
        #10;

        test_count = test_count + 1;
        if (Result !== expected_result || ALUFlags !== expected_flags) begin
            error_count = error_count + 1;
            $error("TEST 9 FAILED: ZERO RESULT FROM AND");
        end
        else
            $display("TEST 9 PASSED: ZERO RESULT FROM AND");

        // TEST 10: ZERO RESULT FROM SUBTRACTION
        a = 32'd10;
        b = 32'd10;
        ALUControl = 2'b01;
        expected_result = 32'd0;
        expected_flags = 4'b0110;
        #10;

        test_count = test_count + 1;
        if (Result !== expected_result || ALUFlags !== expected_flags) begin
            error_count = error_count + 1;
            $error("TEST 10 FAILED: ZERO RESULT FROM SUBTRACTION");
        end
        else
            $display("TEST 10 PASSED: ZERO RESULT FROM SUBTRACTION");

        // FINAL TEST SUMMARY
        $display("------------------------------------");
        $display("SELF-CHECKING TESTBENCH SUMMARY");
        $display("------------------------------------");
        $display("Total tests : %0d", test_count);
        $display("Passed      : %0d", test_count - error_count);
        $display("Failed      : %0d", error_count);
        $display("------------------------------------");

        if (error_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;

    end

endmodule
