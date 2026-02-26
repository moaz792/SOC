module data_MEM (
input wire clk ,
input wire reset ,
input wire WE ,
input wire [6:0] A ,
input wire [31:0] WD ,
output wire [31:0] RD
);

reg [31:0] data_memory [0:127] ; // 128 x 32-bit memory

always @(posedge clk or negedge reset)
	begin
		if(WE)
			data_memory[A] <=  WD; // Write data on clock edge
	end
	
assign RD = data_memory[A] ; // Read current address

endmodule