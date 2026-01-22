module mux2 (
    input logic [31:0] in0,        // Input 0 (selected when sel=0)
    input logic [31:0] in1,        // Input 1 (selected when sel=1)
    input logic sel,               
    output logic [31:0] out        // Selected output
);

    always_comb 
    begin
        out = sel ? in1 : in0;  
    end
endmodule