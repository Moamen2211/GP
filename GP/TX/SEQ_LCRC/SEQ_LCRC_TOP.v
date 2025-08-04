 
 /******************************************************************************
 * File Name   : SEQ_LCRC_TOP
 *
 * Description : TOP Module 
 *
 * Duration    : 15/4/2025
 *
 * Author      : Moamen_Ashraf & Hammam_Farraj   
 *
 *******************************************************************************/

module SEQ_LCRC_TOP 

/*--------   ----------

     
     INPUTS_OUTPUTS

---------  ------------*/

//INPUTS 
(
input wire          i_CLK,
input wire          i_RST,
input wire [511:0]  i_TL_Packet,    
input wire          i_TL_Valid_Pkt, 
input wire          i_TL_SOP,      
input wire          i_TL_EOP,       
input wire  [6:0 ]  i_TL_Last_Byte,
input wire  [11:0 ] i_TL_Length_Pkt,

input wire         Throttel,
input wire         Retry_Process_en,
input wire         Purge_Process_en,
input wire [9:0]   Space_Valid_Retry_Buffer,
input wire [11:0]  Last_Ack_Seq_Num,
input wire         Low_Power_Mode,						
input wire [2:0]   Halt_From_Arbiter_Num_Cycles,
input wire         Block_TLP_From_Replay,

//OUTPUTS
output wire        Halt_TL,
output wire[511:0] O_TLP,
output wire		   O_TLP_Valid,	
output wire[11:0]  O_TLP_Length_Pkt,
output wire		   O_TLP_SOP,
output wire		   O_TLP_EOP,
output wire[6:0]   O_TLP_Last_Byte 

);

/*--------   ----------

     
     INTERNAL SIGNALS 

---------  ------------*/
wire [511:0] TLP_Packet;   
wire         TLP_Valid_Pkt;     
wire         TLP_EOP;      
wire [6:0]   TLP_Last_Byte;
wire [11:0]  TLP_Length_Pkt;
		  
wire [511:0] Pkt_Seq;
wire         Valid_Seq;
wire [6:0]   Last_Byte;             
wire         O_EOP_Seq;
wire [11:0]  Seq_Counter; 
wire         Flag_halt;
          



/*--------   ----------

     
         Register

---------  ------------*/

Register   Register_u


(
.i_CLK           (i_CLK),
.i_RST           (i_RST),
.i_TL_Packet     (i_TL_Packet),
.i_TL_Valid_Pkt  (i_TL_Valid_Pkt),
.i_TL_SOP        (i_TL_SOP),
.i_TL_EOP        (i_TL_EOP),
.i_TL_Length_Pkt (i_TL_Length_Pkt),
.i_TL_Last_Byte  (i_TL_Last_Byte),
.Throttel       (Throttel),
.O_TLP_Packet    (TLP_Packet),          
.O_TLP_Valid_Pkt (TLP_Valid_Pkt),
.O_TLP_SOP       (TLP_SOP),
.O_TLP_EOP       (TLP_EOP),
.O_TLP_Length_Pkt(TLP_Length_Pkt),
.O_TLP_Last_Byte (TLP_Last_Byte)

);




/*--------   ----------

     
         SEQ_NUM

---------  ------------*/


SEQ_NUM    SEQ_NUM_u


(

.CLK           (i_CLK),
.RST           (i_RST),
.TLP_Packet    (TLP_Packet),    
.TLP_Valid_Pkt (TLP_Valid_Pkt),
.TLP_SOP       (i_TL_SOP),
.TLP_EOP       (TLP_EOP),
.TLP_Last_Byte (TLP_Last_Byte),
.Throttel     (Throttel),
.Pkt_Seq       (Pkt_Seq), 
.Valid_Seq     (Valid_Seq),
.O_EOP_Seq     (O_EOP_Seq),   
.Last_Byte     (Last_Byte),
.Seq_Counter   (Seq_Counter),
.Flag_halt     (Flag_halt)

);


/*--------   ----------

     
         LCRC_32

---------  ------------*/

LCRC_32   LCRC_32_u


(

.CLK             (i_CLK),
.RST             (i_RST),
.Pkt_Seq         (Pkt_Seq),
.Valid_Seq       (Valid_Seq),
.Last_Byte       (Last_Byte),               
.TLP_Length_Pkt  (i_TL_Length_Pkt),
.TLP_SOP         (i_TL_SOP),                
.O_EOP_Seq       (O_EOP_Seq),
.Throttel        (Throttel),
.Flag_halt       (Flag_halt), 
.TLP_Valid_Pkt   (i_TL_Valid_Pkt),                   
.O_TLP           (O_TLP),
.O_TLP_Valid     (O_TLP_Valid), 
.O_TLP_Length_Pkt(O_TLP_Length_Pkt),
.O_TLP_SOP       (O_TLP_SOP),         
.O_TLP_EOP       (O_TLP_EOP),
.O_TLP_Last_Byte (O_TLP_Last_Byte)

);


/*--------   ----------

     
         HALT

---------  ------------*/

HALT   HALT_u

(
.CLK                         (i_CLK),
.RST                         (i_RST),
.TLP_SOP                     (i_TL_SOP),
.TLP_EOP                     (TLP_EOP),
.TL_Length_Pkt               (i_TL_Length_Pkt),
.Retry_Process_en            (Retry_Process_en),
.Purge_Process_en            (Purge_Process_en),
.Space_Valid_Retry_Buffer    (Space_Valid_Retry_Buffer),
.Last_Ack_Seq_Num            (Last_Ack_Seq_Num),
.Low_Power_Mode              (Low_Power_Mode),
.Throttel                    (Throttel),
.Flag_halt                   (Flag_halt),						
.Seq_Counter                 (Seq_Counter),
.Halt_From_Arbiter_Num_Cycles(Halt_From_Arbiter_Num_Cycles), 
.Block_TLP_From_Replay       (Block_TLP_From_Replay),     
.Halt_TL                     (Halt_TL)

);


 
endmodule 
