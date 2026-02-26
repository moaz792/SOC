module pc (
input wire reset ,
input wire clk ,
input wire [31:0] pc_in ,
output reg [31:0] pc_out 
);

always @( posedge clk or negedge reset)
	begin
		if (~reset)
			pc_out <= 'd0 ;
		else 
			pc_out <= pc_in ;
	end

endmodule 