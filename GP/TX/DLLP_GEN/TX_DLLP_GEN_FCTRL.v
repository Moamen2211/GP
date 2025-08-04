
// Module fctrl_init: Determines the values of fctrl_init1_f and fctrl_init2_f based on input conditions
module fctrl_init(
    input wire fctrl_init1,    // Input signal 1
    input wire fctrl_init2,    // Input signal 2
    input wire init1_flag,     // Flag to determine the control logic
    output reg fctrl_init1_f,  // Output signal 1 after control logic
    output reg fctrl_init2_f   // Output signal 2 after control logic
);

    // Always block to evaluate the output signals based on the input conditions
    always @(*) begin
        // Default values for outputs
        fctrl_init1_f = 0;
        fctrl_init2_f = 0;

        // Logic conditions to determine output values
        if (init1_flag == 1) begin
            if (fctrl_init1 == 0 && fctrl_init2 == 0) begin
                fctrl_init1_f = 1;  // Condition 1
                fctrl_init2_f = 0;
            end else if (fctrl_init1 == 1 && fctrl_init2 == 0) begin
                fctrl_init1_f = 0;  // Condition 2
                fctrl_init2_f = 1;
            end else if (fctrl_init1 == 1 && fctrl_init2 == 1) begin
                fctrl_init1_f = 0;  // Condition 3
                fctrl_init2_f = 0;
            end
        end
        // Condition 4 is handled by default values
    end
endmodule




