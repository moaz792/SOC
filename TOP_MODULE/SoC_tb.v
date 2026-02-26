`timescale 1us/1ns

module SoC_tb();

    // 1. Signal Declarations
    reg  clk_tb;
    reg  reset_tb;
    reg  rx_tb;
    reg  uart_rx_clk_tb;
    wire tx_tb;

    // Parameters
    parameter EVEN = 0, ODD = 1;
    parameter WITH_PARITY = 1, WITHOUT_PARITY = 0;
    parameter CLK_PERIOD = 16;
    parameter INSTRUCTIONS_COUNT = 18;
    parameter RX_PRESCALE = 8;

    // Clock Generation
    always #(CLK_PERIOD / 2.0) clk_tb = ~clk_tb;
    always #(CLK_PERIOD / 2.0 / RX_PRESCALE) uart_rx_clk_tb = ~uart_rx_clk_tb;

    integer i;

    initial begin
        $dumpfile("SoC.vcd");
        $dumpvars;
        
        initialize();
        
        // --- Run Main Program ---
        run_program(); 
        
        $stop;
    end

    // --- Tasks ---

    task initialize;
        begin
            clk_tb         = 1'b0;
            uart_rx_clk_tb = 1'b0;
            reset_tb       = 1'b1; // Active Low Reset
            rx_tb          = 1'b1; // Idle state for UART RX is High
            
            // Load Data Memory
            // Path: SOC -> MIPS -> data_MEM
            $readmemh("data.txt", DUT.MIPS.data_memory.data_memory); [cite: 296]
        end
    endtask

    task apply_reset;
        begin
            reset_tb = 1'b0; // Assert Reset
            @(negedge clk_tb);
            reset_tb = 1'b1; // De-assert Reset
        end
    endtask

    task run_program;
        begin
            // Load Instruction Memory
            // Path: SOC -> MIPS -> inst_MEM
            $readmemh("test_program_1.txt", DUT.MIPS.inst_MEM.inst_memory); [cite: 301]
            apply_reset();
            repeat (INSTRUCTIONS_COUNT) @(negedge clk_tb);
        end
    endtask

    // UART Transmission Simulation (Host sending to SOC)
    task transmit_no_par;
        input [7:0] data;
        begin
            rx_tb = 1'b0; // Start Bit
            @(negedge clk_tb); 
            
            for(i = 0; i < 8; i = i + 1) begin
                rx_tb = data[i];
                @(negedge clk_tb);
            end
            
            rx_tb = 1'b1; // Stop Bit
            @(negedge clk_tb);
        end
    endtask 

    task transmit_par;
        input [7:0] data;
        input parity_bit;
        begin
            rx_tb = 1'b0; // Start Bit
            @(negedge clk_tb);

            for(i = 0; i < 8; i = i + 1) begin
                rx_tb = data[i];
                @(negedge clk_tb);
            end
            
            rx_tb = parity_bit; // Parity Bit
            @(negedge clk_tb);
            
            rx_tb = 1'b1; // Stop Bit
            @(negedge clk_tb);
        end
    endtask

    // 2. SOC Instantiation
    SOC DUT (
        .clk(clk_tb),
        .uart_rx_clk(uart_rx_clk_tb),
        .reset(reset_tb),
        .RX(rx_tb),
        .TX(tx_tb)
    );

endmodule