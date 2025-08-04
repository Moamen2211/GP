
module TOP_DESIGN_RX_DLLP 

/*-------   --------
 IINPUTS & OUTPUTS 
---------   --------*/
(
    // INPUTS 
    input  wire         CLK,
    input  wire         RST,            
    input  wire [47:0]  dllp,
    input  wire         dllp_valid,

    // OUTPUTS
    output wire [11:0]  AckNak_seq_number,
    output wire         ACK_Nak_flag,
    output wire [7:0]   ack_nak_type,
    output wire [31:0]  PM_data,
    output wire         PM_en,
    output wire  [7:0]  O_RX_FC_Hdr,
    output wire [11:0]  O_RX_FC_data,
    output wire  [1:0]  O_RX_FC_type,
    output wire         O_FC_inti1_flag,
    output wire         O_FC_inti2_flag,
    output wire         O_Update_flag
);

/*-------   --------
 INTERNAL SIGNALS
---------   --------*/
wire        dllp_en;
wire [31:0] chk_dllp;
wire [15:0] computed_crc;
wire        FC_init1_flag;
wire        FC_init2_flag;
wire        Update_flag;

/*-------   --------
 CRC Checker
---------   --------*/
crc_checker_comb crc_checker_comb_u (
    .dllp(dllp),        
    .checked_dllp(chk_dllp), 
    .dllp_valid(dllp_en),   
    .computed_crc(computed_crc)
);

/*-------   --------
 Decoder
---------   --------*/
combinational_decoder combinational_decoder_u (
    .data_in(chk_dllp[31:24]),     
    .dllp_en(dllp_en),            
    .ack_nak_flag(ACK_Nak_flag),  
    .fc_init1_flag(FC_init1_flag),
    .fc_init2_flag(FC_init2_flag), 
    .update_flag(Update_flag),  
    .pm_en(PM_en) 
);

/*-------   --------
 FC Unit
---------   --------*/
FC FC_u (
    .CLK(CLK),
    .RST(RST),
    .FC_inti1_flag(FC_init1_flag),
    .FC_inti2_flag(FC_init2_flag),
    .O_FC_inti1_flag(O_FC_inti1_flag),
    .O_FC_inti2_flag(O_FC_inti2_flag)
);

/*-------   --------
 Outputs logic
---------   --------*/
assign AckNak_seq_number = (ACK_Nak_flag) ? chk_dllp[11:0] : 12'd0;
assign ack_nak_type      = (ACK_Nak_flag) ? chk_dllp[31:24] : 8'd0;
assign PM_data           = (PM_en)        ? chk_dllp        : 32'd0;

assign O_RX_FC_type      = chk_dllp[1:0];
assign O_RX_FC_Hdr       = chk_dllp[7:0];
assign O_RX_FC_data      = chk_dllp[11:0];
assign O_Update_flag     = Update_flag;

endmodule

