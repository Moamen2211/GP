module combinational_decoder(
    input [7:0] data_in,      // 8-bit input data
    input dllp_en,            // Enable signal for the decoder
    output reg ack_nak_flag,  // Flag for ACK/NAK
    output reg fc_init1_flag, // Flag for FC_INIT1
    output reg fc_init2_flag, // Flag for FC_INIT2
    output reg update_flag,    // Flag for UPDATE
    output reg pm_en          // Flag for PM_EN
);

    // Combinational logic to set flags based on data_in when dllp_en is asserted
    always @(*) begin
        // Default all flags to 0
        ack_nak_flag = 0;
        fc_init1_flag = 0;
        fc_init2_flag = 0;
        update_flag = 0;
        pm_en = 0;

        // Check if dllp_en is asserted
        if (dllp_en) begin
            // Set flags based on the value of data_in
            case (data_in)
                8'b00000000, 8'b00010000: ack_nak_flag = 1; // ACK/NAK conditions
                8'b01000000, 8'b01010000, 8'b01100000: fc_init1_flag = 1; // FC_INIT1 conditions
                8'b11010000, 8'b11000000, 8'b11100000: fc_init2_flag = 1; // FC_INIT2 conditions
                8'b10000000, 8'b10010000, 8'b10100000: update_flag = 1; // UPDATE conditions
                8'b00100000, 8'b00100001, 8'b00100011, 8'b00100100: pm_en = 1; // PM_EN conditions
            endcase
        end
    end
endmodule

