 module reg_file (
 input wire clk ,
 input wire reset ,
 input wire WE ,
 input wire[4:0] A1 ,
 input wire[4:0] A2 ,
 input wire[4:0] A3 ,
 input wire [31:0] WD ,
 output reg [31:0] RD1 ,
 output reg [31:0] RD2
 );
 
 reg [31:0] reg_file_MEM [0:31] ; // 32 registers, each 32-bits wide
 
 always @ (posedge clk or negedge reset)
	begin
	// If Write Enable is high, store Write Data (WD) into address A3
		if(WE)
			reg_file_MEM[A3] <= WD ;
	end
	
always @(*)
	begin
	// MIPS Convention: If Address 1 is 0, Read Data 1 is 0
		if(A1)
			RD1 = reg_file_MEM[A1] ;
		else
			RD1 = 'd0 ;
			// MIPS Convention: If Address 2 is 0, Read Data 2 is 0
		if(A2)
			RD2 = reg_file_MEM[A2] ;
		else
			RD2 = 'd0 ;
	end
	
 
 endmodule