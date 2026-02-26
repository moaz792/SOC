module UART # (parameter DATA_WIDTH = 8)
(
    // System Signals
    input  wire         CLK,            // System Clock
    input  wire         RESETn,         // Active-low Reset
    input  wire         UART_RX_CLK,    // Specialized clock for the Receiver
    input  wire         RX_IN,          // Serial Input line
    output wire         TX_OUT,         // Serial Output line
    
    // Bus Interface (APB-style)
    input  wire         SEL,            // Select signal from Bus
    input  wire         ENABLE,         // Enable signal for the transaction
    input  wire [31:0]  ADDR,           // Address bus
    input  wire         WRITE,          // Write/Read control (1=Write, 0=Read)
    input  wire [31:0]  WDATA,          // Data to be written to registers
    input  wire [3:0]   STRB,           // Byte strobe for write operations
    output wire         READY,          // Ready signal to the master
    output wire         SLVERR,         // Slave Error signal (always 0 here)
    output reg  [31:0]  RDATA           // Data read from registers
);

    localparam REG_DEPTH = 5;           // Number of internal registers
    integer k;

    assign READY  = 1'b1;               // Always ready for transactions
    assign SLVERR = 1'b0;               // No error conditions implemented

    // Internal wires for status and control
    wire busy_signal, rx_valid_wire, framing_err_wire, parity_err_wire, apb_read_en;
    
    // Read Enable logic based on bus control signals
    assign apb_read_en = !WRITE && ENABLE && SEL && READY;

    // Address Decoding: Maps the 128+ address range to 0, 1, 2, 3, 4
    wire [8:0] reg_index;
    assign reg_index = (ADDR - 32'd128) >> 2;

    // Register File array
    reg [31:0] mem_array [0: REG_DEPTH-1];

    // Transmission Trigger Logic
    wire start_tx;
    reg  start_tx_q;
    // Start TX if writing specifically to the TX Data Register (index 3)
    assign start_tx = WRITE && ENABLE && SEL && READY && (reg_index == 9'd3);

    wire [7:0] rx_data_byte;
    wire rx_valid_latched;

    // Register Mapping
    wire [31:0] ctrl_reg_wire, stat_reg_wire, tx_data_reg_wire, prescale_reg_wire;
    
    // Index 0: Status Register (Read Only)
    assign stat_reg_wire     = {28'b0, parity_err_wire, framing_err_wire, rx_valid_latched, busy_signal};
    // Index 2: Prescale (Baud rate control)
    assign prescale_reg_wire = mem_array[2];
    // Index 3: TX Data (Write to send)
    assign tx_data_reg_wire  = mem_array[3];
    // Index 4: Control (Parity type/enable)
    assign ctrl_reg_wire     = mem_array[4];

    // Sequential Logic: Status and Buffer Updates
    always @(posedge CLK) begin
        start_tx_q <= start_tx;             // Delay trigger for TX timing
        mem_array[0] <= stat_reg_wire;      // Continually update Status Reg
        mem_array[1] <= {24'b0, rx_data_byte}; // Store received data in Reg 1
    end

    // Bus Access Logic: Writes and Reads
    always @(negedge CLK or negedge RESETn) begin
        if (!RESETn) begin
            for(k = 0; k < REG_DEPTH; k = k + 1) begin
                mem_array[k] <= 32'b0;      // Clear all registers on reset
            end
        end
        else if(WRITE && ENABLE && SEL && READY && reg_index != 9'd0 && reg_index != 9'd1) begin
            mem_array[reg_index] <= WDATA;  // Write to writable registers
        end
        else if(apb_read_en) begin
            RDATA <= mem_array[reg_index];  // Read data to the bus
        end
    end

    // UART Transmitter Instance
    UART_TX #(.DATA_WIDTH(DATA_WIDTH)) U0_UART_TX (
        .CLK(CLK),
        .RST(RESETn),
        .P_DATA(tx_data_reg_wire[7:0]),
        .Data_Valid(start_tx_q),
        .parity_enable(ctrl_reg_wire[0]),
        .parity_type(ctrl_reg_wire[1]), 
        .TX_OUT(TX_OUT),
        .busy(busy_signal)
    );
 
    // UART Receiver Instance
    UART_RX #(.DATA_WIDTH(DATA_WIDTH)) U0_UART_RX (
        .CLK(UART_RX_CLK),
        .RST(RESETn),
        .RX_IN(RX_IN),
        .Prescale(prescale_reg_wire[5:0]),
        .parity_enable(ctrl_reg_wire[0]),
        .parity_type(ctrl_reg_wire[1]),
        .P_DATA(rx_data_byte), 
        .data_valid(rx_valid_wire),
        .parity_error(parity_err_wire),
        .framing_error(framing_err_wire)
    );
 
    // Flag logic to manage valid data handshake
    Flag_Register Flag_Register_Inst (
        .clk(UART_RX_CLK),
        .reset(RESETn),
        .in_1(rx_valid_wire),   // Set when RX gets new data
        .in_2(apb_read_en),     // Clear when CPU reads the data
        .out(rx_valid_latched)
    );

endmodule