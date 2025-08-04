module crc_checker_comb (
    input  wire [47:0] dllp,         // {Data[31:0], CRC[47:32]}
    output reg  [31:0] checked_dllp, // Output data without CRC if valid
    output reg         dllp_valid,   // Valid signal
    output reg  [15:0] computed_crc  // Computed CRC value
);

    // Internal signals
    reg [31:0] data_in;
    reg [15:0] crc_in;
    reg [31:0] data_swapped;
    reg [15:0] crc_out;
    reg [15:0] crc_inv;

    integer i, j;

    always @(*) begin
        // Extract input CRC and data
        data_in = dllp[47:16];
        crc_in  = dllp[15:0];

        // Byte swapping for correct CRC calculation
        data_swapped = {data_in[7:0], data_in[15:8], data_in[23:16], data_in[31:24]};

        // --- CRC Polynomial (copied from crc_comb) ---
        crc_out[0]  = 1 ^ data_swapped[0] ^ data_swapped[2] ^ data_swapped[3] ^ data_swapped[5] ^ data_swapped[8] ^ data_swapped[10] ^ data_swapped[11] ^ data_swapped[16] ^ data_swapped[18] ^ data_swapped[19] ^ data_swapped[23] ^ data_swapped[27] ^ data_swapped[31];
        crc_out[1]  = data_swapped[0] ^ data_swapped[1] ^ data_swapped[3] ^ data_swapped[4] ^ data_swapped[5] ^ data_swapped[7] ^ data_swapped[8] ^ data_swapped[9] ^ data_swapped[11] ^ data_swapped[15] ^ data_swapped[16] ^ data_swapped[17] ^ data_swapped[19] ^ data_swapped[22] ^ data_swapped[23] ^ data_swapped[26] ^ data_swapped[27] ^ data_swapped[30] ^ data_swapped[31];
        crc_out[2]  = data_swapped[0] ^ data_swapped[2] ^ data_swapped[3] ^ data_swapped[4] ^ data_swapped[6] ^ data_swapped[7] ^ data_swapped[8] ^ data_swapped[10] ^ data_swapped[14] ^ data_swapped[15] ^ data_swapped[16] ^ data_swapped[18] ^ data_swapped[21] ^ data_swapped[22] ^ data_swapped[25] ^ data_swapped[26] ^ data_swapped[29] ^ data_swapped[30];
        crc_out[3]  = 1 ^ data_swapped[0] ^ data_swapped[1] ^ data_swapped[6] ^ data_swapped[7] ^ data_swapped[8] ^ data_swapped[9] ^ data_swapped[10] ^ data_swapped[11] ^ data_swapped[13] ^ data_swapped[14] ^ data_swapped[15] ^ data_swapped[16] ^ data_swapped[17] ^ data_swapped[18] ^ data_swapped[19] ^ data_swapped[20] ^ data_swapped[21] ^ data_swapped[23] ^ data_swapped[24] ^ data_swapped[25] ^ data_swapped[27] ^ data_swapped[28] ^ data_swapped[29] ^ data_swapped[31];
        crc_out[4]  = 1 ^ data_swapped[0] ^ data_swapped[5] ^ data_swapped[6] ^ data_swapped[7] ^ data_swapped[8] ^ data_swapped[9] ^ data_swapped[10] ^ data_swapped[12] ^ data_swapped[13] ^ data_swapped[14] ^ data_swapped[15] ^ data_swapped[16] ^ data_swapped[17] ^ data_swapped[18] ^ data_swapped[19] ^ data_swapped[20] ^ data_swapped[22] ^ data_swapped[23] ^ data_swapped[24] ^ data_swapped[26] ^ data_swapped[27] ^ data_swapped[28] ^ data_swapped[30];
        crc_out[5]  = 1 ^ data_swapped[4] ^ data_swapped[5] ^ data_swapped[6] ^ data_swapped[7] ^ data_swapped[8] ^ data_swapped[9] ^ data_swapped[11] ^ data_swapped[12] ^ data_swapped[13] ^ data_swapped[14] ^ data_swapped[15] ^ data_swapped[16] ^ data_swapped[17] ^ data_swapped[18] ^ data_swapped[19] ^ data_swapped[21] ^ data_swapped[22] ^ data_swapped[23] ^ data_swapped[25] ^ data_swapped[26] ^ data_swapped[27] ^ data_swapped[29];
        crc_out[6]  = data_swapped[3] ^ data_swapped[4] ^ data_swapped[5] ^ data_swapped[6] ^ data_swapped[7] ^ data_swapped[8] ^ data_swapped[10] ^ data_swapped[11] ^ data_swapped[12] ^ data_swapped[13] ^ data_swapped[14] ^ data_swapped[15] ^ data_swapped[16] ^ data_swapped[17] ^ data_swapped[18] ^ data_swapped[20] ^ data_swapped[21] ^ data_swapped[22] ^ data_swapped[24] ^ data_swapped[25] ^ data_swapped[26] ^ data_swapped[28];
        crc_out[7]  = 1 ^ data_swapped[2] ^ data_swapped[3] ^ data_swapped[4] ^ data_swapped[5] ^ data_swapped[6] ^ data_swapped[7] ^ data_swapped[9] ^ data_swapped[10] ^ data_swapped[11] ^ data_swapped[12] ^ data_swapped[13] ^ data_swapped[14] ^ data_swapped[15] ^ data_swapped[16] ^ data_swapped[17] ^ data_swapped[19] ^ data_swapped[20] ^ data_swapped[21] ^ data_swapped[23] ^ data_swapped[24] ^ data_swapped[25] ^ data_swapped[27];
        crc_out[8]  = data_swapped[1] ^ data_swapped[2] ^ data_swapped[3] ^ data_swapped[4] ^ data_swapped[5] ^ data_swapped[6] ^ data_swapped[8] ^ data_swapped[9] ^ data_swapped[10] ^ data_swapped[11] ^ data_swapped[12] ^ data_swapped[13] ^ data_swapped[14] ^ data_swapped[15] ^ data_swapped[16] ^ data_swapped[18] ^ data_swapped[19] ^ data_swapped[20] ^ data_swapped[22] ^ data_swapped[23] ^ data_swapped[24] ^ data_swapped[26];
        crc_out[9]  = 1 ^ data_swapped[0] ^ data_swapped[1] ^ data_swapped[2] ^ data_swapped[3] ^ data_swapped[4] ^ data_swapped[5] ^ data_swapped[7] ^ data_swapped[8] ^ data_swapped[9] ^ data_swapped[10] ^ data_swapped[11] ^ data_swapped[12] ^ data_swapped[13] ^ data_swapped[14] ^ data_swapped[15] ^ data_swapped[17] ^ data_swapped[18] ^ data_swapped[19] ^ data_swapped[21] ^ data_swapped[22] ^ data_swapped[23] ^ data_swapped[25];
        crc_out[10] = data_swapped[0] ^ data_swapped[1] ^ data_swapped[2] ^ data_swapped[3] ^ data_swapped[4] ^ data_swapped[6] ^ data_swapped[7] ^ data_swapped[8] ^ data_swapped[9] ^ data_swapped[10] ^ data_swapped[11] ^ data_swapped[12] ^ data_swapped[13] ^ data_swapped[14] ^ data_swapped[16] ^ data_swapped[17] ^ data_swapped[18] ^ data_swapped[20] ^ data_swapped[21] ^ data_swapped[22] ^ data_swapped[24];
        crc_out[11] = data_swapped[0] ^ data_swapped[1] ^ data_swapped[2] ^ data_swapped[3] ^ data_swapped[5] ^ data_swapped[6] ^ data_swapped[7] ^ data_swapped[8] ^ data_swapped[9] ^ data_swapped[10] ^ data_swapped[11] ^ data_swapped[12] ^ data_swapped[13] ^ data_swapped[15] ^ data_swapped[16] ^ data_swapped[17] ^ data_swapped[19] ^ data_swapped[20] ^ data_swapped[21] ^ data_swapped[23];
        crc_out[12] = 1 ^ data_swapped[1] ^ data_swapped[3] ^ data_swapped[4] ^ data_swapped[6] ^ data_swapped[7] ^ data_swapped[9] ^ data_swapped[12] ^ data_swapped[14] ^ data_swapped[15] ^ data_swapped[20] ^ data_swapped[22] ^ data_swapped[23] ^ data_swapped[27] ^ data_swapped[31];
        crc_out[13] = 1 ^ data_swapped[0] ^ data_swapped[2] ^ data_swapped[3] ^ data_swapped[5] ^ data_swapped[6] ^ data_swapped[8] ^ data_swapped[11] ^ data_swapped[13] ^ data_swapped[14] ^ data_swapped[19] ^ data_swapped[21] ^ data_swapped[22] ^ data_swapped[26] ^ data_swapped[30];
        crc_out[14] = data_swapped[1] ^ data_swapped[2] ^ data_swapped[4] ^ data_swapped[5] ^ data_swapped[7] ^ data_swapped[10] ^ data_swapped[12] ^ data_swapped[13] ^ data_swapped[18] ^ data_swapped[20] ^ data_swapped[21] ^ data_swapped[25] ^ data_swapped[29];
        crc_out[15] = data_swapped[0] ^ data_swapped[1] ^ data_swapped[3] ^ data_swapped[4] ^ data_swapped[6] ^ data_swapped[9] ^ data_swapped[11] ^ data_swapped[12] ^ data_swapped[17] ^ data_swapped[19] ^ data_swapped[20] ^ data_swapped[24] ^ data_swapped[28];

        // --- Bitwise inversion ---
        for (i = 0; i <= 8; i = i + 8) begin
            for (j = 0; j < 8; j = j + 1) begin
                crc_inv[i+j] = ~(crc_out[7-j+i]);
            end
        end

        // Save computed CRC
        computed_crc = crc_inv;

        // Check if CRC is valid
        if (crc_inv == crc_in) begin
            dllp_valid    = 1'b1;
            checked_dllp  = data_in;
        end else begin
            dllp_valid    = 1'b0;
            checked_dllp  = 32'b0;
        end
    end

endmodule


