
module formatter_ack(
    input flag_NAK,               // 1-bit input flag for NAK or ACK
    input [11:0] ACK_NAK_seq_num, // 16-bit sequence number
    output [31:0] ack_nak_core  // 32-bit formatted frame output
);
    // Combinational logic to format the frame based on inputs
    assign ack_nak_core = { 
        (flag_NAK ? 8'h10 : 8'h00), // Byte 0: NAK or ACK
        8'h00,4'b0000,                     // Byte 1: Reserved
        ACK_NAK_seq_num           // Bytes 2 & 3: Sequence number
    };
endmodule

