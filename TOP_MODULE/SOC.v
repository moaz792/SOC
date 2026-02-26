module SOC (
    input  wire  clk ,
    input  wire  reset ,
    input  wire  uart_rx_clk ,
    input  wire  RX ,
    output wire  TX,
    output wire  TIMERINT // Exposed Timer Interrupt
);

    wire ready_in, transfer_in, P_ENABLE_in, done_in, write_in, P_SEL_IN;
    wire sel_uart_in, sel_timer_in, sel_def_slave_in;
    wire [31:0] address_in, W_DATA_IN, RDATA_IN;
    
    // MUX output for Slave Error (Useful if MIPS ever handles bus exceptions)
    wire slverr_in; 

    // Peripheral Outputs
    wire [31:0] uart_prdata, timer_prdata;
    wire uart_ready, timer_ready, def_ready;
    wire uart_slverr, timer_slverr, def_slverr;

    MIPS MIPS(
        .clk(clk) ,
        .reset(reset) ,
        .R_DATA(RDATA_IN) ,
        .ready(ready_in) ,
        .enable(P_ENABLE_in) ,
        .done(done_in) ,
        .transfer(transfer_in) ,
        .write(write_in) ,
        .address(address_in) ,
        .W_DATA(W_DATA_IN)
    );

    APB_Controller APB_Controller(
        .clk(clk) ,
        .reset(reset) ,
        .P_READY(ready_in) ,
        .transfer(transfer_in) ,
        .P_SEL(P_SEL_IN) ,
        .P_ENABLE(P_ENABLE_in) , 
        .done(done_in)
    );

    APB_DECODER APB_DECODER(
        .P_SEL(P_SEL_IN) ,
        .address(address_in) ,
        .sel_uart(sel_uart_in) ,
        .sel_timer(sel_timer_in) ,
        .sel_def_slave(sel_def_slave_in)
    );

    UART UART(
        .CLK(clk) ,
        .RESETn(reset) ,
        .UART_RX_CLK(uart_rx_clk) ,
        .RX_IN(RX) ,
        .TX_OUT(TX) ,
        .SEL(sel_uart_in) ,
        .ENABLE(P_ENABLE_in) ,
        .ADDR(address_in) ,
        .WRITE(write_in) ,
        .WDATA(W_DATA_IN) ,
        .STRB(4'b1111) ,
        .READY(uart_ready) ,
        .SLVERR(uart_slverr) ,
        .RDATA(uart_prdata)
    );

    cmsdk_apb_timer APB_TIMER (
        .PCLK(clk),
        .PCLKG(clk), 
        .PRESETn(reset),
        .PSEL(sel_timer_in),
        .PADDR(address_in[11:2]), 
        .PENABLE(P_ENABLE_in),
        .PWRITE(write_in),
        .PWDATA(W_DATA_IN),
        .ECOREVNUM(4'b0000), 
        .PRDATA(timer_prdata),
        .PREADY(timer_ready),
        .PSLVERR(timer_slverr),
        .EXTIN(1'b0), // Tie to 0 if external input is unused
        .TIMERINT(TIMERINT)
    );

    DEF_SLAVE DEF_SLAVE (
        .clk(clk),
        .reset(reset),
        .p_sel(sel_def_slave_in),
        .p_enable(P_ENABLE_in),
        .p_ready(def_ready),
        .p_slverr(def_slverr)
    );

    // --- Multiplexing APB Slave Outputs back to Master ---
    assign RDATA_IN  = sel_uart_in  ? uart_prdata  :
                       sel_timer_in ? timer_prdata : 32'b0;

    assign ready_in  = sel_uart_in  ? uart_ready   :
                       sel_timer_in ? timer_ready  :
                       sel_def_slave_in ? def_ready : 1'b1;

    assign slverr_in = sel_uart_in  ? uart_slverr  :
                       sel_timer_in ? timer_slverr :
                       sel_def_slave_in ? def_slverr : 1'b0;

endmodule