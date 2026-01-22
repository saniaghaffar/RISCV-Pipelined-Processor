module alu (
    input logic[31:0] opr_a,       // Operand A (from register file)
    input logic[31:0] opr_b,       // Operand B (from register or immediate)
    input logic[3:0] aluop,        // ALU operation code (from controller)
    output logic[31:0] alu_res,    // ALU result
    output logic zero              // Zero flag (1 if result is zero)
);

always_comb 
begin
    case(aluop)
        4'b0000: alu_res = opr_a + opr_b;                    // ADD/ADDI
        4'b0001: alu_res = opr_a - opr_b;                    // SUB (for branches)
        4'b0010: alu_res = opr_a << opr_b[4:0];              // SLL (shift left logical)
        4'b0011: alu_res = ($signed(opr_a) < $signed(opr_b)) ? 32'd1 : 32'd0; // SLT (signed less than)
        4'b0100: alu_res = (opr_a < opr_b) ? 32'd1 : 32'd0;  // SLTU (unsigned less than)
        4'b0101: alu_res = opr_a ^ opr_b;                    // XOR/XORI
        4'b0110: alu_res = opr_a >> opr_b[4:0];              // SRL (shift right logical)
        4'b0111: alu_res = $signed(opr_a) >>> opr_b[4:0];    // SRA (shift right arithmetic)
        4'b1000: alu_res = opr_a | opr_b;                    // OR/ORI
        4'b1001: alu_res = opr_a & opr_b;                    // AND/ANDI
        4'b1010: alu_res = opr_a * opr_b;                    // MUL (if supported)
        default:  alu_res = 32'b0;                           // Default: zero
    endcase
    zero = (alu_res == 32'b0);
end
initial begin
    // $monitor("Time: %0t | OPR_A: %h | OPR_B: %h | ALUOP: %b | ALU_RES: %h", $time, opr_a, opr_b, aluop, alu_res);
end

endmodule