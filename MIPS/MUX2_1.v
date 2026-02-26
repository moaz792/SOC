module MUX2_1 #(parameter width = 32)(
input wire [width-1:0]i0 ,
input wire [width-1:0]i1 ,
input wire sel ,
output wire [width-1:0]	out 
);

assign out = sel?i1:i0 ;

endmodule