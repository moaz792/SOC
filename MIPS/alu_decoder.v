module alu_decoder (
input wire [5:0] funct ,
input wire [1:0] alu_op ,
output reg [2:0] alu_control
);

always @ (*)
	begin
		case(alu_op)
		2'b00 : alu_control = 'b010 ; // ADD (for lw, sw)
		2'b01 : alu_control = 'b110 ; // SUB (for beq)
		2'b10 : 
				begin
					case(funct) // R-type instructions
						6'b100000: alu_control = 'b010 ;
						6'b100010: alu_control = 'b110 ;
						6'b100100: alu_control = 'b000 ;
						6'b100101: alu_control = 'b001 ;
						6'b101010: alu_control = 'b111 ;
						default : alu_control = 'b011 ; // idel case
					endcase
				end
			default :alu_control = 'b011 ; // idel case
		endcase
	end
endmodule