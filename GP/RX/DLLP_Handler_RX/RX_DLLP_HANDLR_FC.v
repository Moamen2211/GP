module FC (
    input  wire CLK,
    input  wire RST,             // Active-low reset
    input  wire FC_inti1_flag,
    input  wire FC_inti2_flag,
    
    output reg O_FC_inti1_flag,
    output reg O_FC_inti2_flag
);

always @(posedge CLK or negedge RST) begin
    if (!RST) begin
        O_FC_inti1_flag <= 0;
        O_FC_inti2_flag <= 0;
    end else begin
        if (FC_inti1_flag)
            O_FC_inti1_flag <= 1;

        if (FC_inti2_flag)
            O_FC_inti2_flag <= 1;
    end
end

endmodule


