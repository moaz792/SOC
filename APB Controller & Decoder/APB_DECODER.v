module APB_DECODER (
input wire P_SEL ,                // APB select from controller
input wire [31:0] address ,       // Address bus
output reg sel_uart ,             // Select UART slave
output reg sel_timer ,            // Select Timer slave
output reg sel_def_slave          // Select default slave
);

always @(*)
	begin
	// Default outputs (no slave selected)
	sel_uart = 'd0 ;
	sel_timer = 'd0 ;
	sel_def_slave = 'd0 ;  
		if(~P_SEL)
			sel_def_slave = 'd0 ; // No transfer active
		else if(address < 32'd512 && address > 32'd127 )
			sel_uart = 'd1 ;
		else if(address < 32'd1024 && address > 32'd512 )
			sel_timer = 'd1 ;
		else
			sel_def_slave = 'd0 ;
	end

endmodule