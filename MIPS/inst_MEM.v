module inst_MEM (
input wire [9:0] A ,
output wire [31:0] RD
);

reg [31:0] inst_memory [0:1023] ;


assign RD = inst_memory[A] ; 

endmodule