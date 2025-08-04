module TOP_DESIGN_REPLY_BUFFER 

/*-------  ---------
    inputs&outputs
---------  ---------*/


(
    // Inputs
 input wire        CLK,
 input wire        RST , 
 input wire [511:0]PKT_SEQ_LCRC,
 input wire         TLP_Valid,
 input wire [11:0]  Length_PKT,
 input wire         SOP,
 input wire         EOP,
 input wire[6:0]    TLP_Last_Byte,
 input wire         retrain_success_tx,
 input wire         Sequance_Num_vaild,
 input wire [11:0]  Sequance_Number,
 input wire         TLP_Retry_Buffer_En,
 input wire[7:0]    ACK_NAK_Number,
 

    // Outputs
 output wire [511:0]  TLP_Retry_Buffer,
 output wire TLP_Retry_Buffer_Valid,
 output wire  [11:0] TLP_Retry_Buffer_Length_PKT,
 output wire TLP_Retry_Buffer_SOP,
 output wire TLP_Retry_Buffer_EOP,
 output wire [6:0]   TLP_Retry_Buffer_Last_Byte,
 output wire Req_to_Retry,
 output wire [9  :0] How_Much_Empty_Retry,
 output wire Retry_Process_EN,
 output wire Purge_EN_tlp,
 output wire Block_TLP_From_Replay,
 output wire Blocking_link_retrain,
 output wire [11:0]ACKED_Sequence_Number,
 output wire link_retrain
);



wire [511:0] Data_In;
//wire sop_in;
//wire eop_in;
wire [11:0]  length_PKT;
wire [6:0]   last_byte;
wire [511:0] Data_Out;
//wire sop_out;
//wire eop_out;
wire [11:0]  length_PKT_out;
wire [6:0]   last_byte_out;
wire [8:0]   Write_Address;
wire [8:0]   Read_Address;
wire  Read_En ;
wire  Write_En;
//wire  SOP_S;              
wire   [8:0 ] write_address_to_register;      
wire  [11:0] Sequance_Num; 
wire  purge_en;
wire  store_add_valid;   
wire  [8:0 ] purge_address ;
wire  [7:0] ack_nak_num;
wire  Retransmit_State_Restart;
wire  RAM_Empty_RST;
wire  Timer_RST_Phy;
wire  ACKED_Case;
wire  Retransmission_Case;
wire  ACK_NAK_Type;
wire [11:0] Sequance_Number_Out;
wire      ACK_RST;
wire      NAK_RST;
wire      NAK_Increment;
wire      Increment_Expire;
wire      replay_timer_expired;
wire [2:0] fsm_state;


Replay_Counter Replay_Counter_u
(
.CLK(CLK),              
.RST(RST) ,
.ACK_RST(ACK_RST),     
.NAK_Increment(NAK_Increment), 
.Increment_Expire(Increment_Expire),// Increment condition signal
.link_retrain(link_retrain),     // Asserted when counter == 4
.Timer_RST_Phy(Timer_RST_Phy)
);

Replay_Timer  Replay_Timer_u

(
.CLK(CLK),
.RST(RST),
.RAM_Empty_RST(RAM_Empty_RST),
.NAK_RST(NAK_RST),
. ACK_RST(ACK_RST),
.Timer_RST_Phy(Timer_RST_Phy),
.Retransmit_State_Restart(Retransmit_State_Restart),
.replay_timer_expired(replay_timer_expired),
.Increment_Expire(Increment_Expire)

);

Retry_fsm   Retry_fsm_u

( 
.clk(CLK),
.rst(RST),        

.TLP_valid(TLP_Valid),
.TLP_Retry_Buffer_Valid(TLP_Retry_Buffer_Valid)  ,      
.TLP_last_Byte(TLP_Last_Byte) ,   
.SOP(SOP) ,
.EOP(EOP) ,
.Length_PKT(Length_PKT) ,    
.PKT_SEQ_LCRC(PKT_SEQ_LCRC) ,   
.How_Much_Empty_Retry(How_Much_Empty_Retry) ,
.Retry_Process_EN(Retry_Process_EN) ,
.Purge_EN_TLP(Purge_EN_tlp) ,
.Blocking_link_retrain (Blocking_link_retrain),
.Block_TLP_From_Replay(Block_TLP_From_Replay) ,

.Data_out(Data_Out) ,
//.sop_out(sop_out),
//.eop_out(eop_out),
.length_PKT_out(length_PKT_out),
.last_byte_out(last_byte_out),
.Data_in(Data_In)  ,

//.sop_in(sop_in)   ,
//.eop_in (eop_in)  ,
.length_PKT_in(length_PKT) ,
.last_byte_in(last_byte) ,
.read_address(Read_Address)  ,
.write_address(Write_Address)  ,
.read_en(Read_En)  ,
.write_en  (Write_En),   
.TLP_Retry_Buffer_Last_Byte(TLP_Retry_Buffer_Last_Byte) ,     
.TLP_Retry_Buffer_SOP(TLP_Retry_Buffer_SOP) ,
.TLP_Retry_Buffer_EOP(TLP_Retry_Buffer_EOP) ,
.TLP_Retry_Buffer_Length_PKT(TLP_Retry_Buffer_Length_PKT) ,
.TLP_Retry_Buffer(TLP_Retry_Buffer) ,      
.Req_to_Retry (Req_to_Retry),
.TLP_Retry_Buffer_En(TLP_Retry_Buffer_En) , 
//.SOP_S(SOP_S) ,
.store_add_valid(store_add_valid) ,
.write_address_to_register (write_address_to_register),
.purge_address(purge_address) , 
.purge_en(purge_en) ,
.Retransimation_Case(Retransmission_Case) ,
.ACK_NAK_Type(ACK_NAK_Type) ,
.retrain_success_tx(retrain_success_tx) , 
.link_retrain(link_retrain) ,
.Retransimte_State_Restart(Retransmit_State_Restart) ,
.RAM_Empty_RST(RAM_Empty_RST) , 
.replay_timer_expired(replay_timer_expired) , 
.ACK_NAK_Number(ACK_NAK_Number),
.Sequance_Num_vaild(Sequance_Num_vaild),
.NAK_Increment(NAK_Increment),
.ACK_RST(ACK_RST) ,
.ACKED_Case(ACKED_Case)

);


searching searching_u 

(
.CLK(CLK),
.RST(RST),                // Active-high synchronous RST
.SOP_S(SOP_S),               // Start of Packet signal triggers a write operation
.write_address_to_register(write_address_to_register),    // 9-bit value to be written into the register file    
.Sequance_Num(Sequance_Number),      // 12-bit input for purge operation
.purge_en(purge_en),
.store_add_valid(store_add_valid),     // Trigger signal to start purge (clear) operation
.purge_address(purge_address) 

);
SequanceNumber  SequanceNumber_u
(
.CLK(CLK),                      // Clock signal
.RST(RST),                      // Asynchronous active-low reset
.Sequance_Number(Sequance_Number),          // New Sequence Number value
.Sequance_Number_valid(Sequance_Num_vaild),    // Indicates when a new value is available
. ACKED_Case(ACKED_Case),               // When high, outputs the stored Sequence Number to ACKED_Sequance_Number
.ACKED_Sequance_Number(ACKED_Sequence_Number),    
.Sequance_Number_Out(Sequance_Number_Out)

);

pkt_ram  pkt_ram_u
(
.CLK(CLK),
.RST(RST),

   // Write side inputs
.Data_In(Data_In),
.sop_in(sop_in),
.eop_in(eop_in),
.length_PKT(Length_PKT),
.last_byte(last_byte),

   // Read side outputs
.Data_Out(Data_Out),
. sop_out(sop_out),
. eop_out(eop_out),
. length_PKT_out(length_PKT_out),
 . last_byte_out(last_byte_out),
 .Write_Address(Write_Address),
. Read_Address(Read_Address),
.  Read_En(Read_En) ,
.  Write_En(Write_En)

);


endmodule