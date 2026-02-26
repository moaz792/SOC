module Cu (
input wire [5:0] opcode,      // 6-bit Opcode field from the instruction
    output reg Mem_Write,         // High to enable writing to Data Memory
    output reg RegWrite,          // High to enable writing to Register File
    output reg ALU_SRC,           // Selects ALU second operand: 0 (Register), 1 (Immediate)
    output reg [1:0] ALUOp,       // Encoded signal to help ALU Control decide operation
    output reg Branch,            // High to enable Branch logic (for BEQ)
    output reg jump,              // High to enable Jump logic (for J)
    output reg reg_dst,           // Selects destination register: 0 (rt), 1 (rd)
    output reg MEM_to_reg         // Selects data to Register File: 0 (ALU), 1 (Memory)
);

localparam  R_type = 6'b000_000 , LW = 6'b100_011 ,
					SW = 6'b101_011 , BEQ = 6'b000_100 , 
					ADDI = 6'b001_000 , JUMP = 6'b000_010 ;

always @ (*) 
	begin
	// --- Default Values (Reset all signals to 0) ---
		 Mem_Write = 'd0 ;
		 RegWrite = 'd0 ;
		 ALU_SRC = 'd0 ;
		 ALUOp= 'd0 ; 
		 Branch = 'd0 ; 
		 jump = 'd0 ; 
		 reg_dst = 'd0 ; 
		 MEM_to_reg = 'd0 ;
		case(opcode)
		
			R_type : 
			// R-type: Uses 3 registers (rd = rs op rt)
				begin
					RegWrite = 'd1 ;
					reg_dst = 'd1 ; 
					ALUOp = 'd2 ;
				end
			
			LW :
			// Load Word: Loads data from memory to register
				begin
					RegWrite = 'd1 ;
					ALU_SRC = 'd1 ;
					MEM_to_reg = 'd1 ;
				end
						
			SW :
			// Store Word: Stores register data to memory
				begin
					ALU_SRC = 'd1 ;
					Mem_Write = 'd1 ;
				end
						
			BEQ :
			// Branch Equal: Checks if two registers are equal
				begin
					Branch = 'd1 ;
					ALUOp = 'd1 ;
				end
						
			ADDI :
			// Add Immediate: Adds register and sign-extended constant
				begin
					RegWrite = 'd1 ;
					ALU_SRC = 'd1 ;
				end
			// Jump: Unconditional jump to target address			
			JUMP :
				begin
					jump = 'd1 ;
				end
						
			default : 
				begin
						 Mem_Write = 'd0 ;
						 RegWrite = 'd0 ;
						 ALU_SRC = 'd0 ;
						 ALUOp= 'd3 ; 
						 Branch = 'd0 ; 
						 jump = 'd0 ; 
						 reg_dst = 'd0 ; 
						 MEM_to_reg = 'd0 ;
				end
			endcase
	end

endmodule


