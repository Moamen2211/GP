/******************************************************************************
 * File Name   : TOP_SYSTEM
 *
 * Description : This Module Integtate All Modules 
 *
 * Duration    : 25/3/2025
 *
 * Author      : Moamen_Ashraf & Hammam_Farraj   
 *
 *******************************************************************************/

module TOP_SYSTEM

(
 
 /********* IN From TL ********************/
 input wire          i_TOP_CLK ,
 input wire          i_TOP_RST,
 input wire [511:0]  i_TOP_TL_Packet,    
 input wire          i_TOP_TL_Valid_Pkt, 
 input wire          i_TOP_TL_SOP,      
 input wire          i_TOP_TL_EOP,       
 input wire [6:0 ]   i_TOP_TL_Last_Byte,
 input wire [11:0 ]  i_TOP_TL_Length_Pkt,


 input wire  [7:0]   i_TOP_flctrl_HDR_TX,  
 input wire  [11:0]  i_TOP_flctrl_data_TX ,
 input wire  [1:0]   i_TOP_buffer_type_TX ,
 input wire          i_TOP_flctrl_valid_TX,

 /********* IN From Phy ********************/ 
 input wire          i_TOP_retrain_success_tx,
 input wire          i_TOP_Throttel,
 input wire          i_TOP_Phy_Link_UP,

 
 /********* OUT From RX_TLP_handler ********************/
 output wire [511:0] O_TOP_TLP_Ckecked,
 output wire [6:0]   O_TOP_TLP_Last_byte,
 output wire         O_TOP_TLP_Valid,
 output wire         O_TOP_TLP_SOP_RX,
 output wire         O_TOP_TLP_EOP_RX,
 output wire [11:0]  O_TOP_TLP_Length,
 output wire         O_TOP_TLP_True,

 /********* OUT From RX_DLLP_handler ********************/
 output wire [7:0]   O_TOP_RX_FC_Hdr,
 output wire [11:0]  O_TOP_RX_FC_data,
 output wire [1:0]   O_TOP_RX_FC_type,
 output wire         O_TOP_FC_inti1_flag,
 output wire         O_TOP_FC_inti2_flag,
 output wire         O_TOP_Update_flag,
 
 /********* OUT From TX ********************/
 output wire         O_TOP_Halt_TL,  
 output wire         O_Link_retrain, 
 
 /********* OUT From Control_Unite ********************/ 
 output wire         O_TOP_EN_TL

);


/************************* Internal Signals *******************************/

 wire [511:0]  O_TX_phy_pkt;          
 wire          O_TX_phy_pkt_valid;    
 wire          O_TX_phy_pkt_type;     
 wire          O_TX_SOP;              
 wire          O_TX_EOP;             
 wire [6:0]    O_TX_phy_pkt_Last_byte;
 wire [11:0]   O_TX_phy_pkt_Length;   




 wire [31:0]   PM_data;
 wire [11:0]   AckNak_seq_number;
 wire [7:0]    Ack_nak_type;
 
 wire [11:0]   TLP_ACK_NAK_Seq; 
 wire          TLP_Valid_ACK_NAK;
 wire          TLP_ACK_Nak_flag; 
 wire          ACK_Nak_valid_DLLP;
 wire          PM_en;
 wire          O_RX_FC_inti1_flag; 
 wire          O_RX_FC_inti2_flag;
 wire          Fctrl_init1;
 wire          Fctrl_init2;
 wire          Init1_Flag;

 wire          Low_Power_Mode;
 wire           I_Flag_halt; 
 
/********************************************** TOP_TX **********************************/

TOP_TX TOP_TX_u

(

.CLK                   (i_TOP_CLK),
.RST                   (i_TOP_RST),
.i_TL_Packet           (i_TOP_TL_Packet   ),    
.i_TL_Valid_Pkt        (i_TOP_TL_Valid_Pkt), 
.i_TL_SOP              (i_TOP_TL_SOP      ),      
.i_TL_EOP              (i_TOP_TL_EOP      ),       
.i_TL_Last_Byte        (i_TOP_TL_Last_Byte),
.i_TL_Length_Pkt       (i_TOP_TL_Length_Pkt),

.PM_data               (PM_data),

.ACK_NAK_seq_num       (TLP_ACK_NAK_Seq  ),
.flag_NAK              (TLP_Valid_ACK_NAK),
.ACK_DLLP_valid        (TLP_ACK_Nak_flag ),

.flctrl_HDR_TX         (i_TOP_flctrl_HDR_TX  ),
.flctrl_data_TX        (i_TOP_flctrl_data_TX ),
.buffer_type_TX        (i_TOP_buffer_type_TX ),
.flctrl_valid_TX       (i_TOP_flctrl_valid_TX),


.PM_valid              (PM_en),

.fctrl_init1           (Fctrl_init1), 
.fctrl_init2           (Fctrl_init2),
.Init1_flag            (Init1_Flag),



.retrain_success_tx    (i_TOP_retrain_success_tx),
.Throttel              (i_TOP_Throttel),
.Low_Power_Mode        (Low_Power_Mode),

.Sequance_Number       (AckNak_seq_number),
.Sequance_Num_vaild    (ACK_Nak_valid_DLLP),
.ACK_NAK_Number        (Ack_nak_type),

.O_TX_phy_pkt          (O_TX_phy_pkt        ),
.O_TX_phy_pkt_valid    (O_TX_phy_pkt_valid  ),
.O_TX_phy_pkt_type     (O_TX_phy_pkt_type   ),
.O_TX_SOP              (O_TX_SOP            ),
.O_TX_EOP              (O_TX_EOP            ),
.O_TX_phy_pkt_Last_byte(O_TX_phy_pkt_Last_byte),
.O_TX_phy_pkt_Length   (O_TX_phy_pkt_Length ),

.Halt_TL               (O_TOP_Halt_TL),
.Link_retrain          (O_Link_retrain)

);


/********************************************** TOP_RX **********************************/

RX_TOP RX_TOP_u

(

.CLK              (i_TOP_CLK),
.RST              (i_TOP_RST),
.Throttel         (i_TOP_Throttel),                              
.I_pkt            (O_TX_phy_pkt          ),
.I_pkt_valid      (O_TX_phy_pkt_valid    ),               
.I_pkt_type       (O_TX_phy_pkt_type     ),            
.I_SOP            (O_TX_SOP              ),	
.I_EOP            (O_TX_EOP              ),
.I_pkt_Last_byte  (O_TX_phy_pkt_Last_byte),       
.I_pkt_Length     (O_TX_phy_pkt_Length   ),    

.I_Flag_halt      (I_Flag_halt),

.O_TLP_Ckecked    (O_TOP_TLP_Ckecked),
.O_TLP_Last_byte  (O_TOP_TLP_Last_byte),
.O_TLP_Valid      (O_TOP_TLP_Valid),
.O_SOP_RX         (O_TOP_TLP_SOP_RX),
.O_EOP_RX         (O_TOP_TLP_EOP_RX),
.O_TLP_Length     (O_TOP_TLP_Length),
.TLP_True         (O_TOP_TLP_True),

.PM_data          (PM_data),

.ACK_NAK_Seq      (TLP_ACK_NAK_Seq  ),
.Valid_ACK_NAK    (TLP_Valid_ACK_NAK),
.ACK_Nak_flag     (TLP_ACK_Nak_flag ),

.ack_nak_type     (Ack_nak_type),
.AckNak_seq_number(AckNak_seq_number),
.ACK_Nak_valid_DLLP(ACK_Nak_valid_DLLP),
.PM_en            (PM_en),
.O_RX_FC_Hdr      (O_TOP_RX_FC_Hdr),
.O_RX_FC_data     (O_TOP_RX_FC_data),
.O_RX_FC_type     (O_TOP_RX_FC_type),
.O_FC_inti1_flag  (O_RX_FC_inti1_flag),
.O_FC_inti2_flag  (O_RX_FC_inti2_flag),
.O_Update_flag    (O_TOP_Update_flag)

);

/********************************************** Control_Unite **********************************/

 Control_Unite Control_Unite_u

(

.CLK            (i_TOP_CLK),
.RST            (i_TOP_RST),
.Phy_Link_UP    (i_TOP_Phy_Link_UP),
.i_FC_inti1_flag(O_RX_FC_inti1_flag),
.i_FC_inti2_flag(O_RX_FC_inti2_flag),

.fctrl_init1    (Fctrl_init1),
.fctrl_init2    (Fctrl_init2),
.Init1_flag     (Init1_Flag),
.EN_TL          (O_TOP_EN_TL)          

);


endmodule







