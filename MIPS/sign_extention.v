module sign_extention (	
input wire  [15:0] in,
output wire [31:0] out  
);
// Concatenate 16 copies of the most significant bit (MSB) with the input.
    // This preserves the sign (Positive stays positive, Negative stays negative).
assign out = {{16{in[15]}} ,in} ;
endmodule