
module alu32bit #(
    parameter WIDTH = 32
)(
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    input  logic [1:0] ALUControl,

    output logic [WIDTH-1:0] Result,
    output logic [3:0] ALUFlags
);

    // Intermediate signals
    logic [WIDTH-1:0] condinvb;
    logic [WIDTH:0] sum;

    logic neg, zero, carry, overflow;

    // Conditional inversion of B
    // ALUControl[0] = 0 : Addition
    // ALUControl[0] = 1 : Subtraction

    assign condinvb = ALUControl[0] ? ~b : b;

    // Shared adder for addition and subtraction
    assign sum = {1'b0, a} + {1'b0, condinvb}
                 + ALUControl[0];

    // ALU operations
    always_comb begin

        case (ALUControl)

            2'b00: Result = sum[WIDTH-1:0]; // ADD

            2'b01: Result = sum[WIDTH-1:0]; // SUB

            2'b10: Result = a & b;          // AND

            2'b11: Result = a | b;          // OR

            default: Result = '0;

        endcase

    end

    // STATUS FLAGS

    // Negative flag: MSB of result
    assign neg = Result[WIDTH-1];

    // Zero flag: Result is zero
    assign zero = (Result == '0);

    // Carry flag: Valid for arithmetic operations
    assign carry = (ALUControl == 2'b00 ||
                    ALUControl == 2'b01)
                    ? sum[WIDTH] : 1'b0;

    // Signed overflow flag
    assign overflow =
        (ALUControl == 2'b00)
        ? (~(a[WIDTH-1] ^ b[WIDTH-1])
           & (a[WIDTH-1] ^ Result[WIDTH-1]))
        :
        (ALUControl == 2'b01)
        ? ((a[WIDTH-1] ^ b[WIDTH-1])
           & (a[WIDTH-1] ^ Result[WIDTH-1]))
        : 1'b0;

    // Flag arrangement: N Z C V
    assign ALUFlags = {neg, zero, carry, overflow};

endmodule
