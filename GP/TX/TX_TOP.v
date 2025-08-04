

 /******************************************************************************
 * File Name   : TOP_TX
 *
 * Description : TOP_Designe
 *
 * Duration    : 17/5/2025
 *
 * Author      : Moamen_Ashaf & Hammam_Farraj 
 *
 *******************************************************************************/


module TOP_TX 


/*--------  ---------

    INPUTS&OUTPUTS

----------- ----------*/

(

//INPUTS

input wire          CLK ,
input wire          RST,
input wire [511:0]  i_TL_Packet,    
input wire          i_TL_Valid_Pkt, 
input wire          i_TL_SOP,      
input wire          i_TL_EOP,       
input wire [6:0 ]   i_TL_Last_Byte,
input wire [11:0 ]  i_TL_Length_Pkt,
input wire [31:0]   PM_data,
input wire [11:0]   ACK_NAK_seq_num,
input wire          flag_NAK ,
input wire [1:0]    buffer_type_TX,
input wire          ACK_DLLP_valid,
input wire          PM_valid,
input wire          flctrl_valid_TX,
input wire          fctrl_init1, 
input wire          fctrl_init2,
input wire [7:0]    flctrl_HDR_TX,
input wire [11:0]   flctrl_data_TX,
input wire          Init1_flag,

input wire          retrain_success_tx,
input wire          Throttel,
input wire          Low_Power_Mode,
input wire [11:0]   Sequance_Number,
input wire          Sequance_Num_vaild,
input wire [7:0]    ACK_NAK_Number,
 
//OUTPUTS 

output wire [511:0] O_TX_phy_pkt,
output wire         O_TX_phy_pkt_valid,
output wire         O_TX_phy_pkt_type,
output wire         O_TX_SOP,
output wire         O_TX_EOP,
output wire [6:0]   O_TX_phy_pkt_Last_byte,
output wire [11:0]  O_TX_phy_pkt_Length,
output wire         Halt_TL,
output wire         Link_retrain

);


/*--------  ---------

   INTERNAL SIGNALS

----------- ----------*/

wire                 dllp_valid;
wire [47:0]          dllp; 
wire [2:0]           Halt_From_Arbiter_Num_Cycles; //< input to seq from arb
wire [511:0]         O_TLP;                        //< input for arb & rply
wire		         O_TLP_Valid;                  //< input for arb & rply	
wire [11:0]          O_TLP_Length_Pkt;             //< input for arb & rply
wire		         O_TLP_SOP;                    //< input for arb & rply
wire		         O_TLP_EOP;                    //< input for arb & rply
wire [6:0]           O_TLP_Last_Byte;              //< input for arb & rply 
wire                 Retry_Process_en;             //< out from rply
wire                 Purge_Process_en;             //< out from rply
wire [9:0]           Space_Valid_Retry_Buffer;     //< out from rply
wire [11:0]          Last_Ack_Seq_Num;             //< out from rply
wire [511:0]         TLP_Retry_Buffer;
wire                 TLP_Retry_Buffer_Valid;
wire [11:0]          TLP_Retry_Buffer_Length_PKT;
wire                 TLP_Retry_Buffer_SOP;
wire                 TLP_Retry_Buffer_EOP;
wire [6:0]           TLP_Retry_Buffer_Last_Byte;
wire                 Req_to_Retry;
wire                 Block_TLP_From_Replay;
wire                 Blocking_link_retrain;
wire                 Tlp_retry_buffer_en;

/*--------  ---------

    SEQ_LCRC_TOP

----------- ----------*/

SEQ_LCRC_TOP SEQ_LCRC_TOP_u
(

.i_CLK                       (CLK),
.i_RST                       (RST),
.i_TL_Packet                 (i_TL_Packet),    
.i_TL_SOP                    (i_TL_SOP),
.i_TL_Valid_Pkt              (i_TL_Valid_Pkt),      
.i_TL_EOP                    (i_TL_EOP),       
.i_TL_Last_Byte              (i_TL_Last_Byte),
.i_TL_Length_Pkt             (i_TL_Length_Pkt),
.Throttel                    (Throttel),
.Retry_Process_en            (Retry_Process_en),
.Purge_Process_en            (Purge_Process_en),
.Space_Valid_Retry_Buffer    (Space_Valid_Retry_Buffer),
.Last_Ack_Seq_Num            (Last_Ack_Seq_Num),
.Low_Power_Mode              (Low_Power_Mode),						
.Halt_From_Arbiter_Num_Cycles(Halt_From_Arbiter_Num_Cycles),
.Halt_TL                     (Halt_TL),
.Block_TLP_From_Replay       (Block_TLP_From_Replay),
.O_TLP                       (O_TLP),
.O_TLP_Valid                 (O_TLP_Valid),	
.O_TLP_Length_Pkt            (O_TLP_Length_Pkt),
.O_TLP_SOP                   (O_TLP_SOP),
.O_TLP_EOP                   (O_TLP_EOP),
.O_TLP_Last_Byte             (O_TLP_Last_Byte)

);

/*--------  ---------

    TOP_DESIGN_GEN

----------- ----------*/

TOP_DESIGN_GEN  TOP_DESIGN_GEN_u


(

.CLK            (CLK) ,
.RST            (RST),
.PM_data        (PM_data),
.ACK_NAK_seq_num(ACK_NAK_seq_num),
.flag_NAK       (flag_NAK) ,
.buffer_type_TX (buffer_type_TX),
.ACK_DLLP_valid (ACK_DLLP_valid),
.PM_valid       (ACK_DLLP_valid),
.flctrl_valid_TX(flctrl_valid_TX),
.fctrl_init1    (fctrl_init1), 
.fctrl_init2    (fctrl_init2),
.flctrl_HDR_TX  (flctrl_HDR_TX),
.flctrl_data_TX (flctrl_data_TX),
.Init1_flag     (Init1_flag),
.dllp_valid     (dllp_valid),
.dllp           (dllp)

);

/*--------  ---------

    TOP_DESIGN_ARBITER

----------- ----------*/

TOP_DESIGN_ARBITER  TOP_DESIGN_ARBITER_u 

(

.CLK                         (CLK),
.RST                         (RST),
.Throttel                    (Throttel),
.Tlp                         (O_TLP),
.Tlp_valid_LCRC              (O_TLP_Valid),
.Tlp_SOP                     (O_TLP_SOP),
.Tlp_EOP_LCRC                (O_TLP_EOP),
.Tlp_Length_Pkt              (O_TLP_Length_Pkt),
.Tlp_Last_Byte               (O_TLP_Last_Byte),

.Req_to_retry                (Req_to_Retry),
.Tlp_Retry_buffer_Valid      (TLP_Retry_Buffer_Valid),
.Tlp_retry_buffer            (TLP_Retry_Buffer),
.Tlp_retry_buffer_SOP        (TLP_Retry_Buffer_SOP),
.Tlp_retry_buffer_EOP        (TLP_Retry_Buffer_EOP),
.Tlp_retry_buffer_Last_byte  (TLP_Retry_Buffer_Last_Byte),
.Tlp_retry_buffer_Length     (TLP_Retry_Buffer_Length_PKT),

.Dllp                        (dllp), 
.Dllp_Valid                  (dllp_valid),
.Tlp_retry_buffer_en         (Tlp_retry_buffer_en),
.O_TX_phy_pkt                (O_TX_phy_pkt),
.O_TX_phy_pkt_valid          (O_TX_phy_pkt_valid),
.O_TX_phy_pkt_type           (O_TX_phy_pkt_type),
.O_TX_SOP                    (O_TX_SOP),
.O_TX_EOP                    (O_TX_EOP),
.O_TX_phy_pkt_Last_byte      (O_TX_phy_pkt_Last_byte),
.O_TX_phy_pkt_Length         (O_TX_phy_pkt_Length),
.Halt_From_Arbiter_Num_Cycles(Halt_From_Arbiter_Num_Cycles)

);

/*--------  ---------

    TOP_DESIGN_ARBITER

----------- ----------*/

TOP_DESIGN_REPLY_BUFFER  TOP_DESIGN_REPLY_BUFFER_u

(

.CLK                         (CLK),
.RST                         (RST), 
.PKT_SEQ_LCRC                (O_TLP),
.TLP_Valid                   (O_TLP_Valid),
.Length_PKT                  (O_TLP_Length_Pkt),
.SOP                         (O_TLP_SOP),
.EOP                         (O_TLP_EOP),
.TLP_Last_Byte               (O_TLP_Last_Byte),

.link_retrain                (Link_retrain),

.retrain_success_tx          (retrain_success_tx),
.Sequance_Num_vaild          (Sequance_Num_vaild),
.Sequance_Number             (Sequance_Number),
.TLP_Retry_Buffer_En         (Tlp_retry_buffer_en),
.ACK_NAK_Number              (ACK_NAK_Number),

.TLP_Retry_Buffer            (TLP_Retry_Buffer),
.TLP_Retry_Buffer_Valid      (TLP_Retry_Buffer_Valid),
.TLP_Retry_Buffer_Length_PKT (TLP_Retry_Buffer_Length_PKT),
.TLP_Retry_Buffer_SOP        (TLP_Retry_Buffer_SOP),
.TLP_Retry_Buffer_EOP        (TLP_Retry_Buffer_EOP),
.TLP_Retry_Buffer_Last_Byte  (TLP_Retry_Buffer_Last_Byte),
.Req_to_Retry                (Req_to_Retry),

.How_Much_Empty_Retry        (Space_Valid_Retry_Buffer),
.Retry_Process_EN            (Retry_Process_en),
.Purge_EN_tlp                (Purge_Process_en),
.Block_TLP_From_Replay       (Block_TLP_From_Replay),
.Blocking_link_retrain       (Blocking_link_retrain),
.ACKED_Sequence_Number       (Last_Ack_Seq_Num)

);


endmodule 
