module MUX4_1 #(parameter width = 32)(
input wire [width-1:0]i0 ,
input wire [width-1:0]i1 ,
input wire [width-1:0]i2 ,
input wire [width-1:0]i3 ,
input wire [1:0] sel ,
output reg [width-1:0]	out 
);

always @ (*)
	begin
		case(sel)
			'b00:out = i0 ;
			'b01:out = i1 ;
			'b10:out = i2 ;
			'b11:	out = i3 ;
				default : out = i0 ;
			endcase	
	end	
endmodule