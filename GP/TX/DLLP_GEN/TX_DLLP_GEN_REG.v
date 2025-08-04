
module register_file (

    input CLK,                     // Clock signal
    input RST,                     // Asynchronous reset, active low
    input [1:0] first_add,         // Write address for first packet
    input [1:0] sec_add,           // Write address for second packet
    input [31:0] first_packet,     // Data for first packet (upper 32 bits)
    input [31:0] sec_packet,       // Data for second packet (upper 32 bits)
    input write_en,                // Write enable signal
    input read_en,                 // Read enable signal
    output reg [31:0] buffer_dllp_data, // Data output from reg1
    output reg buffer_dllp_valid,  // Valid output
    output reg reg1_full,          // Full flag for reg1
    output reg reg2_full,          // Full flag for reg2
    output reg reg3_full           // Full flag for reg3
	
);
 
    reg [32:0] reg1;               // Register 1 (33 bits)
    reg [32:0] reg2;               // Register 2 (33 bits)
    reg [32:0] reg3;               // Register 3 (33 bits)
 
    // Asynchronous reset
    always @(posedge CLK or negedge RST) begin
        if (!RST) begin
            reg1 <= 33'b0;         // Clear reg1
            reg2 <= 33'b0;         // Clear reg2
            reg3 <= 33'b0;         // Clear reg3
            reg1_full <= 0;        // Clear full flag for reg1
            reg2_full <= 0;        // Clear full flag for reg2
            reg3_full <= 0;        // Clear full flag for reg3
            buffer_dllp_valid <= 0; // Clear valid output
        end else begin
            // Shifting mechanism
            reg2 <= reg3;           // Move reg3 to reg2
            reg1 <= reg2;           // Move reg2 to reg1
            reg3 <= 33'b0;          // Clear reg3 after shifting
 
            // Write operation
            if (write_en) begin
                if (first_add == 2'b00) begin
                    reg1 <= {first_packet, 1'b1}; // Write to reg1
                    reg1_full <= 1;              // Set full flag for reg1
                end else if (first_add == 2'b01) begin
                    reg2 <= {first_packet, 1'b1}; // Write to reg2
                    reg2_full <= 1;              // Set full flag for reg2
                end else if (first_add == 2'b10) begin
                    reg3 <= {first_packet, 1'b1}; // Write to reg3
                    reg3_full <= 1;              // Set full flag for reg3
                end
 
                if (sec_add == 2'b00) begin
                    reg1 <= {sec_packet, 1'b1}; // Write to reg1
                    reg1_full <= 1;              // Set full flag for reg1
                end else if (sec_add == 2'b01) begin
                    reg2 <= {sec_packet, 1'b1}; // Write to reg2
                    reg2_full <= 1;              // Set full flag for reg2
                end else if (sec_add == 2'b10) begin
                    reg3 <= {sec_packet, 1'b1}; // Write to reg3
                    reg3_full <= 1;              // Set full flag for reg3
                end
            end
 
            // Read operation
            if (read_en) begin
                buffer_dllp_data <= reg1[32:1]; // Read data from reg1 (upper 32 bits)
                reg1_full <= 0;                  // Clear full flag for reg1 after read
                buffer_dllp_valid <= 1;          // Set valid output
            end else begin
                buffer_dllp_valid <= 0;          // Clear valid output if not reading
            end
        end
    end
endmodule
