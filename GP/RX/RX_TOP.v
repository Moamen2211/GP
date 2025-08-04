/*
******************************************************************************
 * File Name   : RX_TOP
 *
 * Description : RX_TOP 
 *
 * Duration    : 20/5/2025 
 *
 * Author      :  Moamen_Ashraf & Hammam_Farraj   
 *
 *******************************************************************************/

module RX_TOP

/*-------   -----------

     INPUTS&OUTPUTS 

--------    ----------*/
(
//INPUTS 
input wire              CLK,
input wire              RST,
input wire              Throttel,                              
input wire [511:0]      I_pkt,              
input wire              I_pkt_type,            
input wire              I_pkt_valid, 
input wire              I_SOP,	
input wire              I_EOP,       
input wire [11:0]       I_pkt_Length ,    
input wire [6:0]        I_pkt_Last_byte,
input wire              I_Flag_halt,
  

//OUTPUTS
output wire [511:0] O_TLP_Ckecked,
output wire [6:0]   O_TLP_Last_byte,
output wire         O_TLP_Valid,
output wire         O_SOP_RX,
output wire         O_EOP_RX,
output wire [11:0]  O_TLP_Length,
output wire         TLP_True,

output wire [11:0]  AckNak_seq_number,
output wire [11:0]  ACK_NAK_Seq,
output wire         ACK_Nak_flag,
output wire         ACK_Nak_valid_DLLP,
output wire         Valid_ACK_NAK,
output wire [7:0]   ack_nak_type,
output wire [31:0]  PM_data,
output wire         PM_en,
output wire [7:0]   O_RX_FC_Hdr,
output wire [11:0]  O_RX_FC_data,
output wire [1:0]   O_RX_FC_type,



output wire         O_FC_inti1_flag,
output wire         O_FC_inti2_flag,
output wire         O_Update_flag

);

/*-------   -----------

     internal signals

--------    ----------*/
wire [511:0]      O_Diff_TLP;                 
wire              O_Diff_TLP_valid ;                             
wire              O_Diff_TLP_SOP ;            
wire              O_Diff_TLP_EOP ;            
wire [11:0]       O_Diff_TLP_Length;         
wire [6:0]        O_Diff_TLP_Last_byte;
wire [47:0]       O_Diff_DLLP;                  
wire              O_Diff_DLLP_valid ;
wire              Flag_halt;
wire              O_ACK_NAK_Flag;

/*-------   -----------

        Diff

--------    ----------*/

Diff    Diff_u 

(

.Throttel            (Throttel),                              
.I_pkt               (I_pkt),              
.I_pkt_type          (I_pkt_type),            
.I_pkt_valid         (I_pkt_valid), 
.I_SOP               (I_SOP),	
.I_EOP               (I_EOP),       
.I_pkt_Length        (I_pkt_Length) ,    
.I_pkt_Last_byte     (I_pkt_Last_byte),
.I_Flag_halt         (I_Flag_halt), 
.O_Diff_TLP          (O_Diff_TLP),                   
.O_Diff_TLP_valid    (O_Diff_TLP_valid) ,                             
.O_Diff_TLP_SOP      (O_Diff_TLP_SOP) ,             
.O_Diff_TLP_EOP      (O_Diff_TLP_EOP),             
.O_Diff_TLP_Length   (O_Diff_TLP_Length),          
.O_Diff_TLP_Last_byte(O_Diff_TLP_Last_byte),
.O_Diff_DLLP         (O_Diff_DLLP),                   
.O_Diff_DLLP_valid   (O_Diff_DLLP_valid),
.O_Flag_halt         (Flag_halt)

);

/*-------   -----------

      SEQ_LCRC_RX_TOP

--------    ----------*/

SEQ_LCRC_RX_TOP  SEQ_LCRC_RX_TOP_u


(

.CLK                (CLK),
.RST                (RST),
.TLP_i_RX           (O_Diff_TLP),              
.TLP_Valid_LCRC_i_RX(O_Diff_TLP_valid),
.TLP_SOP_i_RX       (O_Diff_TLP_SOP),
.TLP_EOP_i_RX       (O_Diff_TLP_EOP),
.TLP_Last_byte_i_RX (O_Diff_TLP_Last_byte),          
.TLP_Length_i_RX    (O_Diff_TLP_Length),
.Throttel           (Throttel),
.Flag_halt          (Flag_halt),
.O_TLP_Ckecked      (O_TLP_Ckecked),
.O_TLP_Last_byte    (O_TLP_Last_byte),
.O_TLP_Valid        (O_TLP_Valid),
.O_SOP_RX           (O_SOP_RX),
.O_EOP_RX           (O_EOP_RX),
.O_TLP_Length       (O_TLP_Length),
.ACK_NAK_Flag       (O_ACK_NAK_Flag),
.ACK_NAK_Seq        (ACK_NAK_Seq),
.Valid_ACK_NAK      (Valid_ACK_NAK),
.TLP_True           (TLP_True) 

);



/*-------   -----------

    TOP_DESIGN_RX_DLLP 

--------    ----------*/

TOP_DESIGN_RX_DLLP   TOP_DESIGN_RX_DLLP_u

(

.CLK              (CLK),
.RST              (RST),           
.dllp             (O_Diff_DLLP),
.dllp_valid       (O_Diff_DLLP_valid),
.AckNak_seq_number(AckNak_seq_number),
.ACK_Nak_flag     (ACK_Nak_valid_DLLP),
.ack_nak_type     (ack_nak_type),
.PM_data          (PM_data),
.PM_en            (PM_en),
.O_RX_FC_Hdr      (O_RX_FC_Hdr),
.O_RX_FC_data     (O_RX_FC_data),
.O_RX_FC_type     (O_RX_FC_type),
.O_FC_inti1_flag  (O_FC_inti1_flag),
.O_FC_inti2_flag  (O_FC_inti2_flag),
.O_Update_flag    (O_Update_flag)

);




endmodule 