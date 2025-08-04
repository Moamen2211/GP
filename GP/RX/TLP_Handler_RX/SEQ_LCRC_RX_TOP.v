 
 /******************************************************************************
 * File Name: SEQ_LCRC_RX_TOP
 *
 * Description: TOP Module 
 *
 * Duration : 5/6/2025
 *
 * Author:  Moamen_Ashraf & Hammam_Farraj   
 *
 *******************************************************************************/


module SEQ_LCRC_RX_TOP 

/*--------   ----------

    INPUTS&OUTPUTS 

-----------    --------*/
(
//INPUTS 
input wire         CLK,
input wire         RST,
input wire [511:0] TLP_i_RX,              
input wire         TLP_Valid_LCRC_i_RX,
input wire	       TLP_SOP_i_RX,
input wire         TLP_EOP_i_RX,
input wire [6:0]   TLP_Last_byte_i_RX,          
input wire [11:0]  TLP_Length_i_RX,
input wire	       Throttel,
input wire         Flag_halt,

//OUTPUTS 
output wire [511:0] O_TLP_Ckecked,
output wire [6:0]   O_TLP_Last_byte,
output wire         O_TLP_Valid,
output wire         O_SOP_RX,
output wire         O_EOP_RX,
output wire [11:0]  O_TLP_Length,
output wire         ACK_NAK_Flag,
output wire [11:0]  ACK_NAK_Seq,
output wire         Valid_ACK_NAK, 
output wire         TLP_True

);
/*--------   ----------

    INTERNAL SIGNALS 

-----------    --------*/

wire        Matched;
wire        Larger;
wire        Smaller;
wire [11:0] NRS_CNT;


/*--------   ----------

     ACK_NAK_Handler

-----------    --------*/
  
ACK_NAK_Handler  ACK_NAK_Handler_DUT

(

.CLK           (CLK),
.RST           (RST),
.Throttel      (Throttel),
.TLP_EOP       (TLP_EOP_i_RX),  
.Matched       (Matched),
.Larger        (Larger),
.Smaller       (Smaller),
.TLP_Checkd_Suc(TLP_Checkd_Suc),
.NRS_CNT       (NRS_CNT),
.ACK_NAK_Flag  (ACK_NAK_Flag),
.ACK_NAK_Seq   (ACK_NAK_Seq),
.Valid_ACK_NAK (Valid_ACK_NAK),
.TLP_True      (TLP_True) 

);


/*--------   ----------

      SEQ_NUM_RX

-----------    --------*/

SEQ_NUM_RX  SEQ_NUM_RX_DUT

(

.CLK           (CLK),
.RST           (RST),
.TLP           (TLP_i_RX),             
.TLP_SOP       (TLP_SOP_i_RX),         
.TLP_EOP       (TLP_EOP_i_RX),  		
.TLP_Valid_LCRC(TLP_Valid_LCRC_i_RX), 
.Throttel      (Throttel),
.TLP_Last_Byte (TLP_Last_byte_i_RX), 
.Matched       (Matched),
.Larger        (Larger),
.Smaller       (Smaller),
.NRS_CNT       (NRS_CNT)

);

/*--------   ----------

      LCRC_RX

-----------    --------*/

LCRC_RX   LCRC_RX_DUT


(

.CLK                (CLK),
.RST                (RST),
.TLP_i_RX           (TLP_i_RX),            
.TLP_Valid_LCRC_i_RX(TLP_Valid_LCRC_i_RX),
.TLP_SOP_i_RX       (TLP_SOP_i_RX),
.TLP_EOP_i_RX       (TLP_EOP_i_RX),
.TLP_Last_byte_i_RX (TLP_Last_byte_i_RX),         
.TLP_Length_i_RX    (TLP_Length_i_RX),
.Throttel           (Throttel),
.Flag_halt          (Flag_halt),
.O_TLP_Ckecked      (O_TLP_Ckecked),
.O_TLP_Last_byte    (O_TLP_Last_byte),
.O_TLP_Valid        (O_TLP_Valid),
.O_SOP_RX           (O_SOP_RX),
.O_EOP_RX           (O_EOP_RX),
.O_TLP_Length       (O_TLP_Length),
.TLP_Checkd_Suc     (TLP_Checkd_Suc)

);

endmodule 



