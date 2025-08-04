module frame_formatter(
    input fctrl_init1_f,       // 1-bit input to set FC Type to 01
    input fctrl_init2_f,       // 1-bit input to set FC Type to 11
    input [1:0] buffer_type_TX, // 2-bit input for Buffer Type
    input [7:0] flctrl_HDR_TX,  // 8-bit input for HeaderFC
    input [11:0] flctrl_data_TX, // 12-bit input for DataFC
    output [31:0] fc_core // 32-bit output for the formatted frame
);
    // Combinational logic to determine FC Type based on control signals
    wire [1:0] fc_type;
    
    assign fc_type = (fctrl_init1_f) ? 2'b01 :
                     (fctrl_init2_f) ? 2'b11 :
                     2'b10; // Default to 10 if both are 0
 
    // Construct the formatted frame
    assign fc_core = {fc_type, buffer_type_TX, 6'b000000, flctrl_HDR_TX, 2'b00, flctrl_data_TX};
endmodule


