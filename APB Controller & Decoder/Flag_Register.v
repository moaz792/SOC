module Flag_Register (
input wire clk ,
input wire reset ,
input wire in_1 ,
input wire in_2 ,
output reg out
);

always @( posedge clk or negedge reset)
	begin
		if(~reset)
			out <= 'd0 ;
		else 
			begin
				if(in_1)
					out <= 'd1 ;
				if(in_2)
					out <= 'd0 ;
				
			end
	end

endmodule