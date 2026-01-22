module controller (
    input  logic [6:0] opcode,     
    input  logic [2:0] funct3,      
    input  logic [6:0] funct7,    

    // ALU control
    output logic [3:0] aluop,      
    output logic       rf_en,      
    output logic       sel_b,      

    // Memory control
    output logic       is_load,   
    output logic       mem_write, 
    output logic [2:0] load_type,  
    output logic       load_unsigned,
    output logic [2:0] store_type, 

    output logic       is_branch,  // Branch instruction flag
    output logic       is_jal,     // JAL (jump and link) flag
    output logic       is_jalr     // JALR (jump and link register) flag
);

    always_comb begin
        aluop         = 4'b0000;  // ADD operation
        rf_en         = 1'b0;     // No register write
        sel_b         = 1'b0;     // Select register (not immediate)

        is_load       = 1'b0;     
        mem_write     = 1'b0;     
        load_type     = 3'b000;  
        load_unsigned = 1'b0;     
        store_type    = 3'b000;  

        is_branch     = 1'b0;     
        is_jal        = 1'b0;     // Not JAL
        is_jalr       = 1'b0;     // Not JALR

        case (opcode)
            // R-type instructions: Register-Register operations
            7'b0110011: begin
                rf_en = 1'b1;  // Write result to register file
                sel_b = 1'b0;  // Use register (not immediate)
                case ({funct7, funct3})
                    {7'b0000000,3'b000}: aluop = 4'b0000; // ADD
                    {7'b0100000,3'b000}: aluop = 4'b0001; // SUB
                    {7'b0000000,3'b111}: aluop = 4'b0010; // AND
                    {7'b0000000,3'b110}: aluop = 4'b0011; // OR
                    {7'b0000000,3'b100}: aluop = 4'b0100; // XOR
                    {7'b0000000,3'b010}: aluop = 4'b0101; // SLT
                endcase
            end

            // I-type ALU instructions: Register-Immediate operations
            7'b0010011: begin
                rf_en = 1'b1;  // Write result to register file
                sel_b = 1'b1;  // Use immediate (not register)
                case (funct3)
                    3'b000: aluop = 4'b0000; // ADDI
                    3'b111: aluop = 4'b0010; // ANDI
                    3'b110: aluop = 4'b0011; // ORI
                    3'b100: aluop = 4'b0100; // XORI
                    3'b010: aluop = 4'b0101; // SLTI
                endcase
            end

            // Load instructions: Load from memory to register
            7'b0000011: begin
                rf_en         = 1'b1; 
                sel_b         = 1'b1;  
                is_load       = 1'b1;  
                aluop         = 4'b0000; 
                load_type     = funct3; 
                load_unsigned = funct3[2];
            end

            // Store instructions: Store register to memory
            7'b0100011: begin
                sel_b      = 1'b1;  // Use immediate for address calculation
                mem_write  = 1'b1;  // Enable memory write
                aluop      = 4'b0000; 
                store_type = funct3;
            end

            // Branch instructions: Conditional jumps
            7'b1100011: begin
                is_branch = 1'b1;  
                aluop     = 4'b0001; 
            end

            // JAL: Jump and Link (unconditional jump with return address)
            7'b1101111: begin
                is_jal = 1'b1;  // This is a JAL instruction
                rf_en  = 1'b1;  // Write PC+4 to rd (return address)
            end

            // JALR: Jump and Link Register 
            7'b1100111: begin
                is_jalr = 1'b1; // This is a JALR instruction
                rf_en   = 1'b1; // Write PC+4 to rd (return address)
                sel_b   = 1'b1; // Use immediate for offset
                aluop   = 4'b0000; // ADD for address calculation
            end
        endcase
    end
endmodule
