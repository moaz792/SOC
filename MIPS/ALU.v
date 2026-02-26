module ALU (
input wire [31:0] src_a ,
input wire [31:0] src_b ,
input wire [2:0] alu_control ,
output reg [31:0] alu_out ,
output wire zero
);

always @(*)
	begin
		case(alu_control)
			'b000: alu_out = src_a & src_b ;
			'b001: alu_out = src_a | src_b ;
			'b010: alu_out = src_a + src_b ;
			'b110: alu_out = src_a - src_b ;
			'b111: alu_out = src_a < src_b ;
			default: 
				begin
					alu_out = src_a ; // Default case
				end
		endcase
	end
	
assign zero = (alu_out == 0) ; // Set zero flag if result is 0

endmodule 