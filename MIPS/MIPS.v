module MIPS(
    input wire clk,
    input wire reset,
    input wire [31:0] R_DATA,      // Data read from external source
    input wire ready,              // Signal indicating external data is ready
    input wire enable,             // System enable signal
    input wire done,               // Signal indicating an external transfer is complete
    output wire transfer,          // High during external data transfer
    output wire write,             // External write enable signal
    output wire [31:0] address,    // Address bus for both internal and external memory
    output wire [31:0] W_DATA      // Data to be written to external memory
);

// --- Internal Interconnects (Wires) ---
wire [31:0] INSTR, sign_imm_in, Src_A_in, Src_B_in, RD_2_IN, alu_out_in, WB_Resualt,
            WD_3_in, sign_imm_in_out, PC_branch, PC_PLUS_4, PC_MUX_in, Pc_Jump,
            pc_dash, pc_output, RD_IN;
wire [4:0] A3_in;
wire [2:0] Alu_Ctrl;
wire [1:0] ALUOp_in;
wire RegWrite_in, reg_dst_in, Alu_Src, Branch_in, zero_in, MEM_to_reg,
     Mem_Write_IN, write_data_mem_in, jump_in, Pc_Src, temp_write, stall;
reg temp_write_reg, transfer_reg_in;	

// --- Register File: Stores the 32 MIPS registers ---
reg_file reg_file_unit (
    .clk(clk),
    .reset(reset),
    .WE(((RegWrite_in & !transfer_reg_in) || temp_write_reg)), // Write if normal RegWrite OR external temp write
    .A1(INSTR[25:21]), // rs
    .A2(INSTR[20:16]), // rt
    .A3(A3_in),        // Destination register
    .WD(WD_3_in),      // Data to write
    .RD1(Src_A_in),
    .RD2(RD_2_IN)
);

// --- Instruction Memory: Fetches the instruction based on PC ---
inst_MEM inst_MEM(
    .A({pc_output[9:2], 2'b00} >> 2), // Word-aligned address
    .RD(INSTR)
);

// --- Sign Extension: Converts 16-bit immediate to 32-bit ---
sign_extention sign_extention_unit (
    .in(INSTR[15:0]),
    .out(sign_imm_in)
);

// --- ALU Decoder: Decodes funct field for R-type instructions ---
alu_decoder alu_decoder (
    .funct(INSTR[5:0]),
    .alu_op(ALUOp_in),
    .alu_control(Alu_Ctrl) 
);

// --- Main Control Unit: Generates signals based on Opcode ---
Cu CU (
    .opcode(INSTR[31:26]),
    .Mem_Write(Mem_Write_IN),
    .RegWrite(RegWrite_in),
    .ALU_SRC(Alu_Src),
    .ALUOp(ALUOp_in), 
    .Branch(Branch_in), 
    .jump(jump_in), 
    .reg_dst(reg_dst_in), 
    .MEM_to_reg(MEM_to_reg) 
); 

// --- MUX: Selects Destination Register (rt or rd) ---
MUX2_1 #(.width(5)) DEC_A3_MUX(
    .i0(INSTR[20:16]),
    .i1(INSTR[15:11]),
    .sel(reg_dst_in),
    .out(A3_in) 
);

// --- ALU: Performs arithmetic and logic operations ---
ALU ALU (
    .src_a(Src_A_in),
    .src_b(Src_B_in),
    .alu_control(Alu_Ctrl),
    .alu_out(alu_out_in), 
    .zero(zero_in) 
);

// --- MUX: Selects ALU second operand (Register or Immediate) ---
MUX2_1 Src_B_MUX(
    .i0(RD_2_IN),
    .i1(sign_imm_in),
    .sel(Alu_Src),
    .out(Src_B_in) 
); 

// --- Branch Logic: PCSrc is true if Branch is active and ALU Zero is set ---
AND_block AND_block(
    .in_1(Branch_in),
    .in_2(zero_in),
    .out(Pc_Src) 
);

// --- MUX: Selects Write Back data (ALU result or Memory Data) ---
MUX2_1 WB_MUX(
    .i0(alu_out_in),
    .i1(RD_IN), 
    .sel(MEM_to_reg),
    .out(WB_Resualt) 
);  

// --- MUX: Final Write Data selection (Internal or External) ---
MUX2_1 WD_3_MUX(
    .i0(WB_Resualt),
    .i1(R_DATA), 
    .sel(temp_write_reg), 
    .out(WD_3_in) 
); 

// --- Shift Logic for Branch Target ---
shift_left_2 shift_left_1(
    .in(sign_imm_in),
    .out(sign_imm_in_out)
);

// --- Adder for Branch Target Address ---
adder adder_after_shift (
    .a(sign_imm_in_out),
    .b(PC_PLUS_4),
    .sum(PC_branch) 
);

// --- MUX: Selects next PC (PC+4 or Branch Target) ---
MUX2_1 PC_MUX(
    .i0(PC_PLUS_4),
    .i1(PC_branch), 
    .sel(Pc_Src), 
    .out(PC_MUX_in) 
); 

// --- Adder: Calculates PC + 4 ---
adder PC_adder (
    .a(pc_output),
    .b(32'd4),
    .sum(PC_PLUS_4) 
); 

// --- MUX: Selects between Branch/Sequential and Jump Target ---
MUX2_1 PC_dash_MUX(
    .i0(PC_MUX_in),
    .i1(Pc_Jump), 
    .sel(jump_in), 
    .out(pc_dash) 
); 

// --- Shift Logic for Jump Target ---
wire [27:0] shift_out;
shift_left_2 shift_left_2_inst(
    .in(INSTR[25:0]), 
    .out(shift_out)
);

// --- Program Counter Register ---
pc pc_unit(
    .reset(reset),
    .clk(clk),
    .pc_in(stall ? pc_output : pc_dash), // Stall freezes the PC
    .pc_out(pc_output) 
); 

// --- Data Memory: Internal storage for instructions LW/SW ---
data_MEM data_memory (
    .clk(clk),
    .reset(reset),
    .WE(Mem_Write_IN & write_data_mem_in), // Write only if in internal address range
    .A(address[6:0]>>2),
    .WD(RD_2_IN),
    .RD(RD_IN)
);

// --- Combinational Assignments for MIPS Logic ---
assign Pc_Jump = {PC_PLUS_4[31:28], shift_out};

// Logic to differentiate between internal Data Memory and External I/O
assign write_data_mem_in = ((INSTR[31:26] == 6'b101_011) & (address < 32'd128)); 
assign temp_write = ready & enable & !write & done;
assign stall = transfer && !done; // Stall PC if waiting for an external transfer

// Transfer logic for addresses between 128 and 1024 (External Memory Map)
assign transfer = (((INSTR[31:26] == 6'b100_011) || (INSTR[31:26] == 6'b101_011)) 
                   & !done & (address > 32'd127 && address < 32'd1024));

assign write = (INSTR[31:26] == 6'b101_011) & (address > 32'd127 && address < 32'd1024);
assign address = { alu_out_in[31:2], 2'b00 }; // Ensure word alignment
assign W_DATA = write ? RD_2_IN : 32'b0;

// --- Registered Control Signals for Timing ---
always @ (negedge clk) begin
    temp_write_reg <= temp_write;
end

always @ (posedge clk) begin
    transfer_reg_in <= transfer;
end

endmodule