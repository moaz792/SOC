module APB_Controller (
input wire clk ,
input wire reset ,
input wire P_READY ,
input wire transfer ,
output reg P_SEL ,
output reg P_ENABLE , 
output reg done
);

localparam idle = 2'b00  , setup = 2'b01 , access = 2'b10 ;

reg [1:0] current_state , next_state ;

always @ (posedge clk or negedge reset )
	begin
		if(~reset)
			current_state <= idle ;
		else
			current_state <= next_state ;
	end

always @(*)
	begin
	// Default outputs
	P_SEL = 'd0 ;
	P_ENABLE ='d0 ;
	done ='d0 ;
	case(current_state)
		
		idle :
			begin
				if(transfer) //Start new transfer
					next_state = setup ;
				else 
					next_state = idle    ;
			end
		
		setup :
			begin // Assert select
				P_SEL = 'd1 ;
				next_state = access ;
			end

		access :
			begin 
			P_SEL = 'd1 ;
			P_ENABLE = 'd1 ;// Enable phase
			if(!P_READY)
				next_state = access ; // Wait until ready
			else if(transfer)
				begin
					done = 'd1 ;  // Transfer complete
					next_state = setup ; // Start another transfer
				end
			else
				begin	
					done = 'd1 ;
					next_state = idle ; // Go back to idle
				end
			end			
		
		default 
			begin
				P_SEL = 'd0 ;
				P_ENABLE ='d0 ;
				done ='d0 ;
			end
	endcase
	end


endmodule 