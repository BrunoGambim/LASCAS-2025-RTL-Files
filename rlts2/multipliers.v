module MUL
    # (parameter N=16)
    (a, b, r);

    input [N-1:0] a;
    input [N-1:0] b;
    output [2*N-1:0] r;

    wire [N-1:0] a_temp;
    wire [N-1:0] b_temp;
    wire [2*N-1:0] r_temp;
    wire out_sign;

    assign r_temp = a_temp * b_temp;

    assign a_temp = a[N-1] ? ((~a) + 1) : a;
    assign b_temp = b[N-1] ? ((~b) + 1) : b;
    assign out_sign = a[N-1] ^ b[N-1];
    assign r = out_sign ? ((~r_temp) + 1) : r_temp;
endmodule

module MUL
    # (parameter N=16)
    (a, b, r);

    input signed [N-1:0] a;
    input signed [N-1:0] b;
    output signed [2*N-1:0] r;

    assign r = a * b;
endmodule
