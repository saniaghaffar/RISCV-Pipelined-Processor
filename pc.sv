module pc (
    input logic clk,
    input logic rst,
    input logic [31:0] pc_in,      // Next PC value (from PC logic)
    output logic [31:0] pc_out     // Current PC value
);
    // Synchronous register to hold the PC value
    always_ff @(posedge clk or posedge rst)
    begin
        if (rst)
        begin
            // Reset: start execution at address 0
            pc_out <= 0;
        end
        else
        begin
            // Normal operation: update to next PC
            pc_out <= pc_in;
        end
    end
endmodule


