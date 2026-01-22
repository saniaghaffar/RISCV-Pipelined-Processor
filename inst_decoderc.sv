module inst_dec (
    input logic [31:0] inst,       // 32-bit instruction word
    output logic [6:0] opcode,     
    output logic [4:0] rd,         // Destination register (bits 11:7) 
    output logic [2:0] funct3,     // Function field 3 (bits 14:12) 
    output logic [6:0] funct7,     // Function field 7 (bits 31:25) 
    output logic [4:0] rs1,        // Source register 1 (bits 19:15)
    output logic [4:0] rs2         // Source register 2 (bits 24:20) 
);
    assign opcode = inst[6:0];
    assign funct3 = inst[14:12];
    assign funct7 = inst[31:25];

    assign rs1    = inst[19:15];  // Source register 1
    assign rs2    = inst[24:20];  // Source register 2
    assign rd     = inst[11:7];   // Destination register
   
   //printing valus for debug
    // initial begin
    // //wait for a small delay to allow signals to stabilize
    // #1;
    // $display("Data at inst: %b", inst);
    // $display("Data at opcode: %b", opcode);
    // $display("Data at rd: %b", rd);
    // $display("Data at funct3: %b", funct3);
    // $display("Data at funct7: %b", funct7);
    // $display("Data at rs1: %b", rs1);
    // $display("Data at rs2: %b", rs2);
    // end

endmodule