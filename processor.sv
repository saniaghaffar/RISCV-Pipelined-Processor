module processor (
    input logic clk,
    input logic rst
);

    // Signals for Fetch stage
    logic [31:0] pc_out, pc_next, pc_plus_4;
    logic [31:0] inst;  // Instruction from memory
    
    logic [31:0] pc_id, pc_plus_4_id, inst_id;  // From IF/ID register
    logic [31:0] imm_ex;  // Immediate value 
    
    logic branch_taken_ex, is_jal_ex, is_jalr_ex;
    logic [31:0] rdata1_ex;

    always_comb begin
        if (is_jalr_ex) begin
            pc_next = (rdata1_ex + imm_ex) & 32'hFFFFFFFE;
        end else if (is_jal_ex || branch_taken_ex) begin
            pc_next = pc_id + imm_ex;
        end else begin
            pc_next = pc_out + 32'd4;
        end
    end
    
    assign pc_plus_4 = pc_out + 32'd4;
    
    // Program Counter: updates on clock edge
    pc pc_inst(.clk(clk), .rst(rst), .pc_in(pc_next), .pc_out(pc_out));
    inst_mem imem_inst(.addr(pc_out), .data(inst));

    if_id_reg if_id_reg_inst(
        .clk(clk),
        .rst(rst),
        .pc_in(pc_out),         // Actual PC from fetch stage
        .pc_plus_4_in(pc_plus_4), // PC+4 for JAL/JALR return address
        .inst_in(inst),         
        .pc_out(pc_id),         // PC to decode stage
        .pc_plus_4_out(pc_plus_4_id), // PC+4 to decode stage
        .inst_out(inst_id)     
    );

    logic [6:0] opcode, funct7;
    logic [2:0] funct3;
    logic [4:0] rs1, rs2, rd;
    
    inst_dec idec_inst(
        .inst(inst_id),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd)
    );
    
    // Immediate generation
    imm_gen imm_gen_inst(.inst(inst_id), .imm_out(imm_ex));
    
    // Control unit
    logic [3:0] aluop;
    logic rf_en, sel_b;
    logic is_load, mem_write;
    logic [2:0] load_type, store_type;
    logic load_unsigned;
    logic is_branch, is_jal, is_jalr;
    
    controller ctrl_inst(
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .aluop(aluop),
        .rf_en(rf_en),
        .sel_b(sel_b),
        .is_load(is_load),
        .mem_write(mem_write),
        .load_type(load_type),
        .load_unsigned(load_unsigned),
        .store_type(store_type),
        .is_branch(is_branch),
        .is_jal(is_jal),
        .is_jalr(is_jalr)
    );
    
    // Register File: reads source registers
    logic [31:0] rdata1, rdata2;

    logic [31:0] rf_wdata;
    logic [4:0] rd_wb;
    logic rf_en_wb;
    
    reg_file rfile_inst(
        .clk(clk),
        .rf_en(rf_en_wb),           // Write enable from writeback stage
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd_wb),                 // Write address from writeback stage
        .wdata(rf_wdata),          
        .rdata1(rdata1),
        .rdata2(rdata2)
    );

    logic [31:0] alu_b, alu_res;
    logic zero;
    mux2 mux_alu_b(.in0(rdata2), .in1(imm_ex), .sel(sel_b), .out(alu_b));
    
    // Arithmetic Logic Unit: performs computation
    alu alu_inst(
        .opr_a(rdata1),
        .opr_b(alu_b),
        .aluop(aluop),
        .alu_res(alu_res),
        .zero(zero)
    );
    
    always_comb begin
        branch_taken_ex = 1'b0;
        if (is_branch) begin
            case(funct3)
                3'b000: branch_taken_ex = zero;           // BEQ
                3'b001: branch_taken_ex = ~zero;          // BNE
                3'b100: branch_taken_ex = alu_res[0];     // BLT
                3'b101: branch_taken_ex = ~alu_res[0];    // BGE
                3'b110: branch_taken_ex = alu_res[0];     // BLTU
                3'b111: branch_taken_ex = ~alu_res[0];    // BGEU
            endcase
        end
    end
    
    // Pass control signals and data for PC update
    assign is_jal_ex = is_jal;
    assign is_jalr_ex = is_jalr;
    assign rdata1_ex = rdata1;  // Register data for JALR

    logic [31:0] alu_result_mem, rdata2_mem, pc_mem, pc_plus_4_mem, ir_mem;
    logic [4:0] rd_mem;
    logic rf_en_mem, mem_write_mem, is_load_mem;
    logic is_jal_mem, is_jalr_mem;
    logic [2:0] load_type_mem, store_type_mem;
    logic load_unsigned_mem;
    
    ex_mem_reg ex_mem_reg_inst(
        .clk(clk),
        .rst(rst),
        .alu_result_in(alu_res),
        .rdata2_in(rdata2),
        .pc_in(pc_id),              // PC for tracking instruction in MEM stage
        .pc_plus_4_in(pc_plus_4_id), // PC+4 for JAL/JALR writeback
        .ir_in(inst_id),            // Instruction Register 
        .rd_in(rd),
        .rf_en_in(rf_en),
        .mem_write_in(mem_write),
        .is_load_in(is_load),
        .is_jal_in(is_jal),
        .is_jalr_in(is_jalr),
        .load_type_in(load_type),
        .load_unsigned_in(load_unsigned),
        .store_type_in(store_type),
        .alu_result_out(alu_result_mem),
        .rdata2_out(rdata2_mem),
        .pc_out(pc_mem),             // PC for tracking instruction in MEM stage
        .pc_plus_4_out(pc_plus_4_mem),
        .ir_out(ir_mem),             // Instruction Register (32-bit instruction)
        .rd_out(rd_mem),
        .rf_en_out(rf_en_mem),
        .mem_write_out(mem_write_mem),
        .is_load_out(is_load_mem),
        .is_jal_out(is_jal_mem),
        .is_jalr_out(is_jalr_mem),
        .load_type_out(load_type_mem),
        .load_unsigned_out(load_unsigned_mem),
        .store_type_out(store_type_mem)
    );

    logic [31:0] load_data;
    data_mem dmem_inst(
        .clk(clk),
        .addr(alu_result_mem),    
        .wdata(rdata2_mem),            
        .load_type(load_type_mem),
        .load_unsigned(load_unsigned_mem),
        .mem_write(mem_write_mem),
        .store_type(store_type_mem),
        .rdata(load_data)
    );

    always_ff @(posedge clk) begin
        rd_wb <= rd_mem;
        rf_en_wb <= rf_en_mem;
    end
    always_comb begin
        if (is_jal_mem || is_jalr_mem) begin
            rf_wdata = pc_plus_4_mem;
        end else if (is_load_mem) begin
            rf_wdata = load_data;
        end else begin
            rf_wdata = alu_result_mem;
        end
    end
endmodule
