

module formatter(
    input [31:0] PM_data,           // 3-bit input for PM_data
    output [31:0] PM_core   // 32-bit output for formatted frame
);
    // Combinational logic to format the frame
    assign PM_core = PM_data;
endmodule
