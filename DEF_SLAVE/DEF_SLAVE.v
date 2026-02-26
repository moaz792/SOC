module DEF_SLAVE (
input wire clk ,
input wire reset ,
input wire p_sel ,
input wire p_enable ,
output wire p_ready ,
output wire p_slverr
);

assign p_ready = 1'b1; 
    
assign PSLVERR = p_sel & p_enable;

endmodule