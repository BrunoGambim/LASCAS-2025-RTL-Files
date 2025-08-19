module LOBAs
    # (parameter N=16, parameter K=4)
    (a, b, r);

    input [N-1:0] a;
    input [N-1:0] b;
    output [2*N-1:0] r;

    wire [N-1:0] a_temp;
    wire [N-1:0] b_temp;
    wire [2*N-1:0] r_temp;
    wire out_sign;

    LOBAu #(.N(N), .K(K)) u1 (.a(a_temp), .b(b_temp), .r(r_temp));

    assign a_temp = a[N-1] ? ((~a) + 1) : a;
    assign b_temp = b[N-1] ? ((~b) + 1) : b;
    assign out_sign = a[N-1] ^ b[N-1];
    assign r = out_sign ? ((~r_temp) + 1) : r_temp;
endmodule

module LOBAu
    # (parameter N=16, parameter K=4)
    (a, b, r);

    input [N-1:0] a;
    input [N-1:0] b;
    output [2*N-1:0] r;

    wire [K-1:0] Ah;
    wire [$clog2(N)-1:0] k1a;

    wire [K-1:0] Bh;
    wire [$clog2(N)-1:0] k1b;

    LOBA_SPLIT_X #(.N(N),.K(K)) u1 (.X(a), .Xh(Ah), .kh(k1a));
    LOBA_SPLIT_X #(.N(N),.K(K)) u2 (.X(b), .Xh(Bh), .kh(k1b));

    assign r = ((Ah*Bh)<<(k1a+k1b-(2*(K-1))));
endmodule

module LOBA_SPLIT_X
    # (parameter N=16, parameter K=4)
    (X, Xh, kh);

    input [N-1:0] X;
    output reg [K-1:0] Xh;
    output [$clog2(N)-1:0] kh;

    reg [$clog2(N)-1:0] kh1;
    wire [N-1:0] lobh;

    LOBA_LOB_X #(.N(N)) u1 (.x(X), .y(lobh));
    LOBA_MUX_X #(.K(K), .N(N)) u3 (.in_a(X), .select(kh), .out(Xh));

    integer i;
    always @ (*) begin
      kh1 = 0;
      for (i=N-1; i>=K-1; i=i-1) begin
        if (lobh[i] == 1) begin
          kh1 = i;
        end
      end
    end
    assign kh = (kh1 == 0) ? (K-1) : kh1;
endmodule


module LOBA_MUX_X #(parameter N=16, parameter K=4) (in_a, select, out);
  input [$clog2(N)-1:0] select;
  input [N-1:0] in_a;
  output reg [K-1:0] out;
  integer i;

  always @ (*) begin
    out = 0;
    for (i=K-1; i<(N); i=i+1) begin
      if (select == i) begin
          out = in_a[i -: K];
      end
    end
  end
endmodule

module LOBA_LOB_X  #(parameter N=16)(x, y);
  input [N-1:0] x;
  output reg [N-1:0] y;
  integer k;
  reg [N-1:0] w;
  always @ (*) begin
    y[N-1]=x[N-1]; 
    w[N-1]=x[N-1]?0:1; 
    for (k=N-2;k>=0;k=k-1) begin
      w[k]=x[k]?0:w[k+1];
      y[k]=w[k+1]&x[k];
    end
  end
endmodule

module pe(
    w_0, w_1, w_2, w_3, w_4, w_5, w_6, w_7,
    x_0, x_1, x_2, x_3, x_4, x_5, x_6, x_7,
    bias, y, set_bias, clk, rst
);
    input signed [7:0] w_0, w_1, w_2, w_3, w_4, w_5, w_6, w_7;
    input signed [7:0] x_0, x_1, x_2, x_3, x_4, x_5, x_6, x_7;
    input signed [7:0] bias;
    input clk, rst, set_bias;
    output signed [15:0] y;
    
    reg signed [15:0] p_0, p_1, p_2, p_3, p_4, p_5, p_6, p_7;
    wire signed [15:0] p_t_0, p_t_1, p_t_2, p_t_3, p_t_4, p_t_5, p_t_6, p_t_7;
    reg signed [15:0] s_0_0, s_0_1;
    reg signed [15:0] acc;
    reg signed [7:0] bias_0, bias_1;
    
    LOBAs #(8, 3) mult_0 (w_0, x_0, p_t_0);
    LOBAs #(8, 3) mult_1 (w_1, x_1, p_t_1);
    LOBAs #(8, 3) mult_2 (w_2, x_2, p_t_2);
    LOBAs #(8, 3) mult_3 (w_3, x_3, p_t_3);
    LOBAs #(8, 3) mult_4 (w_4, x_4, p_t_4);
    LOBAs #(8, 3) mult_5 (w_5, x_5, p_t_5);
    LOBAs #(8, 3) mult_6 (w_6, x_6, p_t_6);
    LOBAs #(8, 3) mult_7 (w_7, x_7, p_t_7);

    
    always @(posedge clk or posedge rst) 
    begin
        if (rst) begin
            p_0 <= 16'b0;
            p_1 <= 16'b0;
            p_2 <= 16'b0;
            p_3 <= 16'b0;
            p_4 <= 16'b0;
            p_5 <= 16'b0;
            p_6 <= 16'b0;
            p_7 <= 16'b0;
            s_0_0 <= 16'b0;
            s_0_1 <= 16'b0;
            acc <= 16'b0;
        end else begin
            p_0 <= p_t_0;
            p_1 <= p_t_1;
            p_2 <= p_t_2;
            p_3 <= p_t_3;
            p_4 <= p_t_4;
            p_5 <= p_t_5;
            p_6 <= p_t_6;
            p_7 <= p_t_7;
            bias_0 <= bias;

            s_0_0 <= (p_0 + p_1) + (p_2 + p_3);
            s_0_1 <= (p_4 + p_5) + (p_6 + p_7);
            bias_1 <= bias_0;
            
            if(set_bias) begin
                acc <= ({{2{bias_1[7]}}, bias_1} << 6) + (s_0_0 + s_0_1);
            end else begin
                acc <= acc + (s_0_0 + s_0_1);
            end
        end
    end

    assign y = acc;
endmodule

module seg5_tanh(x, y); 
    input signed [15:0] x;
    output signed [15:0] y;

    reg [15:0] out;
    always @(*) begin
        if (x > 16'sb1100000000000) begin
            out <= 16'sb1000000000000;
        end else if (x > 16'sb100000000000) begin
            out <= (x >>> 1) + 16'sb10000000000;
        end else if (x > -16'sb100000000000) begin
            out <= x;
        end else if (x > -16'sb1100000000000) begin
            out <= (x >>> 1) + -16'sb10000000000;
        end else begin
            out <= -16'sb1000000000000;
        end
    end
    assign y = out;
endmodule

module seg5_sigmoid(x, y); 
    input signed [15:0] x;
    output signed [15:0] y;

    reg [15:0] out;
    always @(*) begin
        if (x > 16'sb11000000000000) begin
            out <= 16'sb1000000000000;
        end else if (x > 16'sb1000000000000) begin
            out <= (x >>> 3) + 16'sb101000000000;
        end else if (x > -16'sb1000000000000) begin
            out <= (x >>> 2) + 16'sb100000000000;
        end else if (x > -16'sb11000000000000) begin
            out <= (x >>> 3) + 16'sb11000000000;
        end else begin
            out <= 16'sb0;
        end
    end
    assign y = out;
endmodule

module top(
    clk, rst, write_state, mvm_ctrl,
    w_0_0, w_0_1,
    w_1_0, w_1_1,
    w_2_0, w_2_1,
    w_3_0, w_3_1,
    w_4_0, w_4_1,
    w_5_0, w_5_1,
    w_6_0, w_6_1,
    w_7_0, w_7_1,
    bias_0, bias_1,
    x_0, x_1,
    state_in_0, state_in_1, state_in_2, state_in_3,
    out_0, out_1, state_out_0, state_out_1, state_out_2, state_out_3, 
    read_output
);
    input [31:0] w_0_0, w_0_1;
    input [31:0] w_1_0, w_1_1;
    input [31:0] w_2_0, w_2_1;
    input [31:0] w_3_0, w_3_1;
    input [31:0] w_4_0, w_4_1;
    input [31:0] w_5_0, w_5_1;
    input [31:0] w_6_0, w_6_1;
    input [31:0] w_7_0, w_7_1;
    input [31:0] bias_0, bias_1;
    input [31:0] x_0, x_1;
    input signed [31:0] state_in_0, state_in_1, state_in_2, state_in_3;
    output signed [31:0] out_0, out_1;
    output signed [31:0] state_out_0, state_out_1, state_out_2, state_out_3;
    input clk, rst, mvm_ctrl;
    output read_output, write_state;

    integer i;
    genvar j;
    parameter UNITS = 8;

    wire signed [15:0] state_in [0:UNITS-1];
    wire signed [7:0] x [0:7];
    wire signed [7:0] bias [0:UNITS-1];
    wire signed [7:0] mvm_in [0:7][0:UNITS-1];
    wire signed [15:0] mvm_out [0:UNITS-1];

    assign state_in[0] = state_in_0[15:0];
    assign state_in[1] = state_in_0[31:16];
    assign state_in[2] = state_in_1[15:0];
    assign state_in[3] = state_in_1[31:16];
    assign state_in[4] = state_in_2[15:0];
    assign state_in[5] = state_in_2[31:16];
    assign state_in[6] = state_in_3[15:0];
    assign state_in[7] = state_in_3[31:16];

    assign x[0] = x_0[7:0];
    assign x[1] = x_0[15:8];
    assign x[2] = x_0[23:16];
    assign x[3] = x_0[31:24];
    assign x[4] = x_1[7:0];
    assign x[5] = x_1[15:8];
    assign x[6] = x_1[23:16];
    assign x[7] = x_1[31:24];

    assign bias[0] = bias_0[7:0];
    assign bias[1] = bias_0[15:8];
    assign bias[2] = bias_0[23:16];
    assign bias[3] = bias_0[31:24];
    assign bias[4] = bias_1[7:0];
    assign bias[5] = bias_1[15:8];
    assign bias[6] = bias_1[23:16];
    assign bias[7] = bias_1[31:24];

    assign mvm_in[0][0] = w_0_0[7:0];
    assign mvm_in[0][1] = w_0_0[15:8];
    assign mvm_in[0][2] = w_0_0[23:16];
    assign mvm_in[0][3] = w_0_0[31:24];
    assign mvm_in[0][4] = w_0_1[7:0];
    assign mvm_in[0][5] = w_0_1[15:8];
    assign mvm_in[0][6] = w_0_1[23:16];
    assign mvm_in[0][7] = w_0_1[31:24];

    assign mvm_in[1][0] = w_1_0[7:0];
    assign mvm_in[1][1] = w_1_0[15:8];
    assign mvm_in[1][2] = w_1_0[23:16];
    assign mvm_in[1][3] = w_1_0[31:24];
    assign mvm_in[1][4] = w_1_1[7:0];
    assign mvm_in[1][5] = w_1_1[15:8];
    assign mvm_in[1][6] = w_1_1[23:16];
    assign mvm_in[1][7] = w_1_1[31:24];
    
    assign mvm_in[2][0] = w_2_0[7:0];
    assign mvm_in[2][1] = w_2_0[15:8];
    assign mvm_in[2][2] = w_2_0[23:16];
    assign mvm_in[2][3] = w_2_0[31:24];
    assign mvm_in[2][4] = w_2_1[7:0];
    assign mvm_in[2][5] = w_2_1[15:8];
    assign mvm_in[2][6] = w_2_1[23:16];
    assign mvm_in[2][7] = w_2_1[31:24];

    assign mvm_in[3][0] = w_3_0[7:0];
    assign mvm_in[3][1] = w_3_0[15:8];
    assign mvm_in[3][2] = w_3_0[23:16];
    assign mvm_in[3][3] = w_3_0[31:24];
    assign mvm_in[3][4] = w_3_1[7:0];
    assign mvm_in[3][5] = w_3_1[15:8];
    assign mvm_in[3][6] = w_3_1[23:16];
    assign mvm_in[3][7] = w_3_1[31:24];

    assign mvm_in[4][0] = w_4_0[7:0];
    assign mvm_in[4][1] = w_4_0[15:8];
    assign mvm_in[4][2] = w_4_0[23:16];
    assign mvm_in[4][3] = w_4_0[31:24];
    assign mvm_in[4][4] = w_4_1[7:0];
    assign mvm_in[4][5] = w_4_1[15:8];
    assign mvm_in[4][6] = w_4_1[23:16];
    assign mvm_in[4][7] = w_4_1[31:24];

    assign mvm_in[5][0] = w_5_0[7:0];
    assign mvm_in[5][1] = w_5_0[15:8];
    assign mvm_in[5][2] = w_5_0[23:16];
    assign mvm_in[5][3] = w_5_0[31:24];
    assign mvm_in[5][4] = w_5_1[7:0];
    assign mvm_in[5][5] = w_5_1[15:8];
    assign mvm_in[5][6] = w_5_1[23:16];
    assign mvm_in[5][7] = w_5_1[31:24];

    assign mvm_in[6][0] = w_6_0[7:0];
    assign mvm_in[6][1] = w_6_0[15:8];
    assign mvm_in[6][2] = w_6_0[23:16];
    assign mvm_in[6][3] = w_6_0[31:24];
    assign mvm_in[6][4] = w_6_1[7:0];
    assign mvm_in[6][5] = w_6_1[15:8];
    assign mvm_in[6][6] = w_6_1[23:16];
    assign mvm_in[6][7] = w_6_1[31:24];

    assign mvm_in[7][0] = w_7_0[7:0];
    assign mvm_in[7][1] = w_7_0[15:8];
    assign mvm_in[7][2] = w_7_0[23:16];
    assign mvm_in[7][3] = w_7_0[31:24];
    assign mvm_in[7][4] = w_7_1[7:0];
    assign mvm_in[7][5] = w_7_1[15:8];
    assign mvm_in[7][6] = w_7_1[23:16];
    assign mvm_in[7][7] = w_7_1[31:24];

    reg write_gate, write_gate_temp;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            write_gate <= 1'b0;
            write_gate_temp <= 1'b0;
        end else begin
            write_gate_temp <= mvm_ctrl;
            write_gate <= write_gate_temp;
        end
    end

    reg [2:0] fsm_gates;
    parameter idle_g=3'b0, input_g_state=3'b1, c_g_state=3'b10, forget_g_state=3'b11, output_g_state=3'b100;
    always @(posedge clk or posedge rst)
    begin
        if(rst)
            fsm_gates <= 2'b0;
        else begin
            if(write_gate)
                case (fsm_gates)
                    idle_g:
                        fsm_gates <= forget_g_state;
                    forget_g_state:
                        fsm_gates <= input_g_state;
                    input_g_state:
                        fsm_gates <= c_g_state;
                    c_g_state:
                        fsm_gates <= output_g_state;
                    output_g_state:
                        fsm_gates <= forget_g_state;
                    default: ;
                endcase
        end
    end

    reg fw, iw, ow, cw;
    always @(fsm_gates or write_gate) begin
        case (fsm_gates)
            idle_g: begin
                fw <= 1'b0;
                iw <= 1'b0;
                ow <= 1'b0;
                cw <= 1'b0;
            end
            output_g_state: begin
                fw <= 1'b0;
                iw <= 1'b0;
                ow <= write_gate;
                cw <= 1'b0;
            end
            input_g_state: begin
                fw <= 1'b0;
                iw <= write_gate;
                ow <= 1'b0;
                cw <= 1'b0;
            end
            c_g_state: begin
                fw <= 1'b0;
                iw <= 1'b0;
                ow <= 1'b0;
                cw <= write_gate;
            end
            forget_g_state: begin
                fw <= write_gate;
                iw <= 1'b0;
                ow <= 1'b0;
                cw <= 1'b0;
            end
            3'b101: begin
                fw <= 1'b0;
                iw <= 1'b0;
                ow <= 1'b0;
                cw <= 1'b0;
            end
            3'b110: begin
                fw <= 1'b0;
                iw <= 1'b0;
                ow <= 1'b0;
                cw <= 1'b0;
            end
            3'b111: begin
                fw <= 1'b0;
                iw <= 1'b0;
                ow <= 1'b0;
                cw <= 1'b0;
            end
        endcase
    end

    generate
        for (j = 0; j < UNITS; j = j + 1) begin : gen_modules
            pe pe_inst (
                mvm_in[0][j], mvm_in[1][j], mvm_in[2][j], mvm_in[3][j],
                mvm_in[4][j], mvm_in[5][j], mvm_in[6][j], mvm_in[7][j],
                x[0], x[1], x[2], x[3], x[4], x[5], x[6], x[7],
                bias[j], mvm_out[j], write_gate, clk, rst
            );
        end
    endgenerate
    
    reg signed [15:0] state [0:UNITS-1];
    reg signed [15:0] tanh_in [0:UNITS-1];
    reg new_state_ok;
    always @(*) begin
        if (new_state_ok) begin
            for (i = 0; i < UNITS; i = i+1) begin
                tanh_in[i] <= state[i];
            end
        end else begin
            for (i = 0; i < UNITS; i = i+1) begin
                tanh_in[i] <= mvm_out[i];
            end
        end
    end

    wire signed [15:0] tanh_out [0:UNITS-1];
    generate
        for (j = 0; j < UNITS; j = j + 1) begin : gen_modules
            seg5_tanh tanh_inst (tanh_in[j], tanh_out[j]);
        end
    endgenerate

    wire signed [15:0] sig_out [0:UNITS-1];
    generate
        for (j = 0; j < UNITS; j = j + 1) begin : gen_modules
            seg5_sigmoid sig_inst (mvm_out[j], sig_out[j]);
        end
    endgenerate
    
    reg signed [15:0] i_out [0:UNITS-1];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < UNITS; i = i+1) begin
                i_out[i] <= 16'b0;
            end
        end else begin
            if (iw)
                for (i = 0; i < UNITS; i = i+1) begin
                    i_out[i] <= sig_out[i];
                end
        end
    end

    reg signed [15:0] f_out [0:UNITS-1];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < UNITS; i = i+1) begin
                f_out[i] <= 16'b0;
            end
        end else begin
            if (fw)
                for (i = 0; i < UNITS; i = i+1) begin
                    f_out[i] <= sig_out[i];
                end           
        end
    end

    reg f_out_ok;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            f_out_ok <= 1'b0;
        end else begin
            if (f_out_ok) begin
                f_out_ok <= 1'b0;
            end else begin
                f_out_ok <= fw;
            end
        end
    end

    reg signed [15:0] c_out [0:UNITS-1];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < UNITS; i = i+1) begin
                c_out[i] <= 16'b0;
            end
        end else begin
            if (cw)
                for (i = 0; i < UNITS; i = i+1) begin
                    c_out[i] <= tanh_out[i];
                end           
        end
    end

    reg c_out_ok;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            c_out_ok <= 1'b0;
        end else begin
            if (c_out_ok) begin
                c_out_ok <= 1'b0;
            end else begin
                c_out_ok <= cw;
            end
        end
    end

    reg signed [15:0] o_out [0:UNITS-1];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < UNITS; i = i+1) begin
                o_out[i] <= 16'b0;
            end
        end else begin
            if (ow)
                for (i = 0; i < UNITS; i = i+1) begin
                    o_out[i] <= sig_out[i];
                end            
        end
    end

    reg o_out_ok;
    reg state_tanh_ok;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            o_out_ok <= 1'b0;
        end else begin
            if(state_tanh_ok & o_out_ok) begin
                o_out_ok <= 1'b0;
            end else begin
                if (ow)
                    o_out_ok <= 1'b1;
            end
        end
    end

    wire signed [31:0] new_state_input_part_prod [0:UNITS-1];
    generate
        for (j = 0; j < UNITS; j = j + 1) begin : gen_modules
            LOBAs #(16, 6) mult_part_1 (
                i_out[j], c_out[j], new_state_input_part_prod[j]
            );
        end
    endgenerate
    

    reg signed [15:0] new_state_input_part [0:UNITS-1];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < UNITS; i = i+1) begin
                new_state_input_part[i] <= 16'b0;
            end
        end else begin
            if (c_out_ok)
                for (i = 0; i < UNITS; i = i+1) begin
                    new_state_input_part[i] <= new_state_input_part_prod[i][27:12];
                end            
        end
    end

    wire signed [31:0] new_state_forget_part_prod [0:UNITS-1];
    generate
        for (j = 0; j < UNITS; j = j + 1) begin : gen_modules
            LOBAs #(16, 6) mult_part_2 (
                f_out[j], state_in[j], new_state_forget_part_prod[j]
            );
        end
    endgenerate

    reg signed [15:0] new_state_forget_part [0:UNITS-1];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < UNITS; i = i+1) begin
                new_state_forget_part[i] <= 16'b0;
            end
        end else begin
            if (f_out_ok)
                for (i = 0; i < UNITS; i = i+1) begin
                    new_state_forget_part[i] <= new_state_forget_part_prod[i][27:12];
                end            
        end
    end

    assign write_state = f_out_ok;

    reg new_state_parts_ok;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            new_state_parts_ok <= 1'b0;
        end else begin
            if(new_state_parts_ok) begin
                new_state_parts_ok <= 1'b0;
            end else begin
                new_state_parts_ok <= c_out_ok;
            end
        end
    end

    wire signed [16:0] new_state [0:UNITS-1]; 
    generate
        for (j = 0; j < UNITS; j = j + 1) begin : gen_modules
            assign new_state[j] = new_state_input_part[j] + new_state_forget_part[j];
        end
    endgenerate

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < UNITS; i = i+1) begin
                state[i] <= 16'b0;
            end
        end else begin
            if (new_state_parts_ok)
                for (i = 0; i < UNITS; i = i+1) begin
                    state[i] <= (new_state[i][16] ^ new_state[i][15]) 
                        ? ({new_state[i][16], {15{~new_state[i][16]}}}) : new_state[i][15:0];
                end           
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            new_state_ok <= 1'b0;
        end else begin
            if (new_state_ok) begin
                new_state_ok <= 1'b0;
            end else begin
                new_state_ok <= new_state_parts_ok;
            end
        end
    end

    reg signed [15:0] state_tanh [0:UNITS-1];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < UNITS; i = i+1) begin
                state_tanh[i] <= 16'b0;
            end
        end else begin
            if (new_state_ok)
                for (i = 0; i < UNITS; i = i+1) begin
                    state_tanh[i] <= tanh_out[i];
                end            
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state_tanh_ok <= 1'b0;
        end else begin
            if (state_tanh_ok & o_out_ok) begin
                state_tanh_ok <= 1'b0;
            end else begin
                if (new_state_ok)
                    state_tanh_ok <= 1'b1;
            end
        end
    end

    wire signed [31:0] out_prod [0:UNITS-1];
    generate
        for (j = 0; j < UNITS; j = j + 1) begin : gen_modules
            LOBAs #(16, 6) mult_output (
                state_tanh[j], o_out[j], out_prod[j]
            );
        end
    endgenerate

    reg signed [15:0] lstm_output [0:UNITS-1];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < UNITS; i = i+1) begin
                lstm_output[i] <= 16'b0;
            end
        end else begin
            if (state_tanh_ok & o_out_ok)
                for (i = 0; i < UNITS; i = i+1) begin
                    lstm_output[i] <= out_prod[i][27:12];
                end        
        end
    end

    reg output_ok;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            output_ok <= 1'b0;
        end else begin
            if (output_ok) begin
                output_ok <= 1'b0;
            end else begin
                output_ok <= state_tanh_ok & o_out_ok;
            end
        end
    end

    reg rounded_output_ok;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rounded_output_ok <= 1'b0;
        end else begin
            if (rounded_output_ok) begin
                rounded_output_ok <= 1'b0;
            end else begin
                rounded_output_ok <= output_ok;
            end
        end
    end

    assign read_output = rounded_output_ok;

    reg signed [8:0] rounded_output [0:UNITS-1];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < UNITS; i = i+1) begin
                rounded_output[i] <= 8'b0;
            end
        end else begin
            if (output_ok)
                for (i = 0; i < UNITS; i = i+1) begin
                    rounded_output[i] <= lstm_output[i][13:6] + lstm_output[i][5];
                end        
        end
    end

    assign out_0[7:0] = rounded_output[0];
    assign out_0[15:8] = rounded_output[1];
    assign out_0[23:16] = rounded_output[2];
    assign out_0[31:24] = rounded_output[3];
    assign out_1[7:0] = rounded_output[4];
    assign out_1[15:8] = rounded_output[5];
    assign out_1[23:16] = rounded_output[6];
    assign out_1[31:24] = rounded_output[7];

    assign state_out_0[15:0] = state[0];
    assign state_out_0[31:16] = state[1];
    assign state_out_1[15:0] = state[2];
    assign state_out_1[31:16] = state[3];
    assign state_out_2[15:0] = state[4];
    assign state_out_2[31:16] = state[5];
    assign state_out_3[15:0] = state[6];
    assign state_out_3[31:16] = state[7];
endmodule
