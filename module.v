module Encrypt(
    input [63:0]  plaintext  ,
    input [63:0]  secretKey  ,
    output [63:0] ciphertext 
);
    wire [63:0] out [0:21];
    assign out[0]=secretKey;
    AddRoundKey a(.currentState(plaintext),.roundKey(secretKey),.nextState(out[11]));
    genvar i;
    generate
        for(i=0;i<10;i=i+1) begin
            NextKey c(.currentKey(out[i]),.nextKey(out[i+1]));
            Round b(.currentState(out[i+11]),.roundKey(out[i+1]),.nextState(out[i+12]));
            
        end
    endgenerate
    assign ciphertext=out[21];
endmodule

module Round(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    wire [63:0] s_box_out;
    wire [63:0] shift_rows_out;
    genvar  i;
    generate
        for(i=0;i<64;i=i+4) begin
            SBox a(.out(s_box_out[i+3:i]),.in(currentState[i+3:i]));
        end
    endgenerate
    
    ShiftRows b(.currentState(s_box_out),.nextState(shift_rows_out));
    AddRoundKey c(.currentState(shift_rows_out),.roundKey(roundKey),.nextState(nextState));
endmodule

module SBox(
    input [3:0]in ,
    output [3:0]out
);
    assign out[0]=(~in[3]&~in[1]&in[0])|(in[2]&~in[0])|(in[3]&in[2]&in[1])|(in[3]&in[1]&~in[0]);
    assign out[1]=(~in[1]&in[0])|(~in[3]&in[2]&in[1]&~in[0])|(in[3]&~in[2]&~in[0])|(~in[3]&~in[2]&~in[1]);
    assign out[2]=(~in[3]&~in[1]&~in[0])|(~in[2]&in[1]&in[0])|(~in[3]&in[2]&~in[0])|(in[3]&~in[2]&in[1])|(in[3]&in[2]&~in[1]);
    assign out[3]=(~in[3]&~in[2]&~in[1]&in[0])|(in[3]&~in[2]&~in[1]&~in[0])|(~in[3]&in[2]&~in[0])|(in[2]&in[1]&in[0])|(in[3]&in[1]&in[0])|(in[3]&in[2]&in[0]);

endmodule

module NextKey(
    input  [63:0] currentKey,
    output [63:0] nextKey
);
    assign nextKey[63:4]=currentKey[59:0];
    assign nextKey[3:0]=currentKey[63:60];
endmodule

module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);
    assign nextState[15:0]=currentState[15:0];
    assign nextState[27:16]=currentState[31:20];
    assign nextState[31:28]=currentState[19:16];
    assign nextState[39:32]=currentState[47:40];
    assign nextState[47:40]=currentState[39:32];
    assign nextState[51:48]=currentState[63:60];
    assign nextState[63:52]=currentState[59:48];
endmodule

module AddRoundKey(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);

    assign nextState=(currentState&~roundKey)|(~currentState&roundKey);
    
endmodule
