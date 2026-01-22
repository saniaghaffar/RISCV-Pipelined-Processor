module if_id_reg (
    input logic clk,
    input logic rst,
    input logic [31:0] pc_in,        // PC from fetch stage
    input logic [31:0] pc_plus_4_in, // PC+4 from fetch stage
    input logic [31:0] inst_in,      // Instruction from instruction memory
    output logic [31:0] pc_out,       // PC to decode stage
    output logic [31:0] pc_plus_4_out, // PC+4 to decode stage
    output logic [31:0] inst_out     
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_out        <= 32'b0;
            pc_plus_4_out <= 32'b0;
            inst_out      <= 32'b0;
        end else begin
            pc_out        <= pc_in;
            pc_plus_4_out <= pc_plus_4_in;
            inst_out      <= inst_in;
        end
    end
endmodule
