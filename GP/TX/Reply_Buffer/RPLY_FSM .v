

module Retry_fsm (
    input  wire          clk,
    input  wire          rst,        
//************************INPUT DATA FROM SEQ&LCRC BLOCK***********************************//
    input  wire          TLP_valid,        // indicates a new TLP part is available
    input  wire [6  :0]  TLP_last_Byte ,   // indicates this is the last part of the TLP
    input  wire          SOP ,
    input  wire          EOP ,
    input  wire [11 :0]  Length_PKT ,    
    input  wire [511:0]  PKT_SEQ_LCRC ,   // TLP data 
    output reg  [9  :0]  How_Much_Empty_Retry ,
    output reg           Retry_Process_EN ,
    output reg           Purge_EN_TLP ,
    output reg           Blocking_link_retrain ,
    output reg           Block_TLP_From_Replay ,
//***********************************RAM***************************************************//
//*******************************DATA_TO_MOVED_TO_THE_ARBITER****************************//

    input wire [511:0]  Data_out ,
  //  input wire          sop_out,
  //  input wire          eop_out,
    input wire [11:0 ]  length_PKT_out,
    input wire [6:0  ]  last_byte_out,
//******************************DATA_TO_BE_STORED_TO_THE_RAM******************************//
    output reg [511:0]  Data_in  ,
   // output reg          sop_in   ,
 //   output reg          eop_in   ,
    output reg [11:0 ]  length_PKT_in ,
    output reg [6:0  ]  last_byte_in ,
    
    output reg [8:0  ]  read_address  ,
    output reg [8:0  ]  write_address  ,
    output reg          read_en  ,
    output reg          write_en  ,
//**********************************Arbiter_TX******************************************//
    output  reg         TLP_Retry_Buffer_Valid,   
    output  reg [6:0]   TLP_Retry_Buffer_Last_Byte ,     
    output  reg         TLP_Retry_Buffer_SOP ,
    output  reg         TLP_Retry_Buffer_EOP ,
    output  reg [11:0]  TLP_Retry_Buffer_Length_PKT ,
    output  reg [511:0] TLP_Retry_Buffer ,      
    output  reg         Req_to_Retry ,
    input   wire        TLP_Retry_Buffer_En , 
//********************************Searching***************************************************//
   // output reg         SOP_S ,
    output reg         store_add_valid ,
    output reg [8:0]   write_address_to_register ,
    input wire [8:0]   purge_address , 
 //**********************************ACK_NAK Type***************************************//
    input wire         purge_en ,
    input wire         Retransimation_Case ,
    input wire         ACK_NAK_Type ,
 //********************************Physical Layer**************************************//
     input wire        retrain_success_tx , 
//********************************replay_counter**************************************//
     input wire        link_retrain ,
 //****************************Replay_Timer*************************************************//
     output reg        Retransimte_State_Restart ,
     output reg        RAM_Empty_RST , 
     input wire        replay_timer_expired , 
   //****************************Power_Managment*************************************************//
    input wire [7:0]  ACK_NAK_Number,
    input wire Sequance_Num_vaild,
    output reg ACK_RST,
    output reg NAK_Increment ,
    output reg ACKED_Case

  
 );

 //***********************************current_state encoding********************************//

    localparam IDLE          = 3'b000;
    localparam STORE         = 3'b001;
    localparam ACK_Type      = 3'b010;
    localparam NAK_Type      = 3'b011;
    localparam RETRY         = 3'b100;
    localparam EXPIRE        = 3'b101;
 //*********************************************-*******************************************//

    reg [2:0] current_state ; 
    reg [2:0] next_state;


  // Synchronous state register update with asynchronous rst
  always @(posedge clk or negedge rst) begin
    if (!rst)
      current_state <= IDLE;
    else
      current_state <= next_state;
  end


//************************************Next state logic*********************************//
always @(*) begin
  next_state = current_state;  // default assignment

  case (current_state)
    IDLE: begin
      if (TLP_valid && !link_retrain && !Sequance_Num_vaild) begin
        next_state = STORE;
      end else if (ACK_NAK_Number == 8'h00 && Sequance_Num_vaild) begin
        next_state = ACK_Type;
      end else if (ACK_NAK_Number == 8'h01 && Sequance_Num_vaild) begin
        next_state = NAK_Type;
      end else if (replay_timer_expired || retrain_success_tx || ((ACK_NAK_Type == 1'b0) && Retransimation_Case)) begin
        next_state = RETRY;
      end else begin
        next_state = IDLE;
      end
    end

    STORE: begin
      if (EOP && !purge_en && !Retransimation_Case && !replay_timer_expired && !retrain_success_tx) begin
        next_state = IDLE;
        end else if (ACK_NAK_Number == 8'h00 && Sequance_Num_vaild) begin
        next_state = ACK_Type;
      end else if (ACK_NAK_Number == 8'h01 && Sequance_Num_vaild) begin
        next_state = NAK_Type;
      end else if (replay_timer_expired || retrain_success_tx || ((ACK_NAK_Type == 1'b0) && Retransimation_Case)) begin
        next_state = RETRY;
      end else if (TLP_valid && !link_retrain && !purge_en && !replay_timer_expired) begin
        next_state = STORE;
      end else begin
        next_state = STORE;
      end
    end

    ACK_Type: begin
      if (!replay_timer_expired && !retrain_success_tx && !((ACK_NAK_Type == 1'b0) || Retransimation_Case) && !purge_en) begin
        next_state = IDLE;
      end else if (replay_timer_expired || retrain_success_tx || ((ACK_NAK_Type == 1'b0) && Retransimation_Case)) begin
        next_state = RETRY;
     end else if (ACK_NAK_Number == 8'h01 && Sequance_Num_vaild) begin
        next_state = NAK_Type;
      end else begin
        next_state = IDLE;
      end
    end

    NAK_Type: begin
      next_state = RETRY;
    end

    RETRY: begin
  if (ACK_NAK_Number == 8'h00 && Sequance_Num_vaild) begin
    next_state = ACK_Type;
  end else if (ACK_NAK_Number == 8'h01 && Sequance_Num_vaild) begin
    next_state = NAK_Type;
  end else if (replay_timer_expired && !link_retrain) begin
    next_state = RETRY;
  end else if (link_retrain) begin
    next_state = EXPIRE;
  end 
  
  else if (!Retransimation_Case && !TLP_valid && !Sequance_Num_vaild) begin
    next_state = IDLE;
  end
  else begin
    next_state = RETRY;
  end
end

    EXPIRE: begin
      next_state = IDLE;
    end

    default: next_state = IDLE;
  endcase
end






//**************************************OUT_Logic**********************************************************************************//
always @(*) begin

     //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
     Retry_Process_EN          = 1'b0 ;
     Purge_EN_TLP              = 1'b0 ;
     Blocking_link_retrain     = 1'b0 ;
     Block_TLP_From_Replay     = 1'b0 ;
     //***********************************RAM******************************************//
     read_en                   = 1'b0 ;
     write_en                  = 1'b0 ;
     //**********************************Arbiter_TX******************************************//
     TLP_Retry_Buffer_Valid    = 1'b0 ;                       
     Req_to_Retry              = 1'b0 ;
     //********************************Searching***************************************************//
     store_add_valid           = 1'b0 ;
     //****************************Replay_Timer*************************************************//
     Retransimte_State_Restart = 1'b0 ;
     RAM_Empty_RST             = 1'b0 ;
     ACK_RST = 1'b0;
     NAK_Increment = 1'b0;
     ACKED_Case=0;

  case (current_state)
    IDLE: begin
      if (TLP_valid && !link_retrain && !Sequance_Num_vaild) begin
        
     //***********************************RAM******************************************//
        write_en              = 1'b1 ;
     //********************************Searching***************************************************//
     store_add_valid       = 1'b1 ;
      end else if (ACK_NAK_Number == 8'h00 && Sequance_Num_vaild) begin
        ACK_RST = 1'b1;
  NAK_Increment = 1'b0;
  ACKED_Case=1;
  Purge_EN_TLP = 1'b1;
      end else if (ACK_NAK_Number == 8'h01 && Sequance_Num_vaild) begin
          Retry_Process_EN      = 1'b1 ;
     Purge_EN_TLP          = 1'b1 ;
     Block_TLP_From_Replay = 1'b1 ;
     ACK_RST = 1'b0;
     Req_to_Retry = 1'b1;
     NAK_Increment = 1'b1;
     Retransimte_State_Restart = 1'b1;
      end else if (replay_timer_expired || retrain_success_tx || ((ACK_NAK_Type == 1'b0) && Retransimation_Case)) begin
     Retry_Process_EN      = 1'b1 ;
     Block_TLP_From_Replay = 1'b1 ;
     //***********************************RAM******************************************//
     if (TLP_Retry_Buffer_En == 1'b1) begin 
     read_en               = 1'b1 ;
     end else 
     read_en               = 1'b0 ;
     //**********************************Arbiter_TX******************************************//                     
     Req_to_Retry           = 1'b1 ; 
      end else begin
     //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Retry_Process_EN      = 1'b0 ;
       Purge_EN_TLP          = 1'b0 ;
       Blocking_link_retrain = 1'b0 ;
       Block_TLP_From_Replay = 1'b0 ;
       //***********************************RAM******************************************//
       read_en               = 1'b0 ;
       write_en              = 1'b0 ;
       //**********************************Arbiter_TX******************************************//
       TLP_Retry_Buffer_Valid = 1'b0 ;                       
       Req_to_Retry           = 1'b0 ;
       //********************************Searching***************************************************//
       store_add_valid        = 1'b0 ;
       //****************************Replay_Timer*************************************************//
       Retransimte_State_Restart = 1'b0 ;
       RAM_Empty_RST             = 1'b0 ;
       if ( link_retrain ) begin 
       //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Block_TLP_From_Replay = 1'b1 ;
       end
       else 
       Block_TLP_From_Replay = 1'b0 ;
      end
    end

    STORE: begin
      if (EOP && !purge_en && !Retransimation_Case && !replay_timer_expired && !retrain_success_tx) begin
       //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Retry_Process_EN      = 1'b0 ;
       Purge_EN_TLP          = 1'b0 ;
       Blocking_link_retrain = 1'b0 ;
       Block_TLP_From_Replay = 1'b0 ;
       //***********************************RAM******************************************//
       read_en               = 1'b0 ;
       write_en              = 1'b0 ;
       //**********************************Arbiter_TX******************************************//
       TLP_Retry_Buffer_Valid = 1'b0 ;                       
       Req_to_Retry           = 1'b0 ;
       //********************************Searching***************************************************//
       store_add_valid        = 1'b0 ;
       //****************************Replay_Timer*************************************************//
       Retransimte_State_Restart = 1'b0 ;
       RAM_Empty_RST             = 1'b0 ;
       if ( link_retrain ) begin 
       //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Block_TLP_From_Replay = 1'b1 ;
       end
       else 
       Block_TLP_From_Replay = 1'b0 ;
        end else if (ACK_NAK_Number == 8'h00 && Sequance_Num_vaild) begin
        ACK_RST = 1'b1;
  NAK_Increment = 1'b0;
  ACKED_Case=1;
  Purge_EN_TLP = 1'b1;
      end else if (ACK_NAK_Number == 8'h01 && Sequance_Num_vaild) begin
       Retry_Process_EN      = 1'b1 ;
     Purge_EN_TLP          = 1'b1 ;
     Block_TLP_From_Replay = 1'b1 ;
     ACK_RST = 1'b0;
     Req_to_Retry = 1'b1;
     NAK_Increment = 1'b1;
     Retransimte_State_Restart = 1'b1;
      end else if (replay_timer_expired || retrain_success_tx || ((ACK_NAK_Type == 1'b0) && Retransimation_Case)) begin
      Retry_Process_EN      = 1'b1 ;
     Block_TLP_From_Replay = 1'b1 ;
     //***********************************RAM******************************************//
     if (TLP_Retry_Buffer_En == 1'b1) begin 
     read_en               = 1'b1 ;
     end else 
     read_en               = 1'b0 ;
     //**********************************Arbiter_TX******************************************//                     
     Req_to_Retry           = 1'b1 ; 
      end else if (TLP_valid && !link_retrain && !purge_en && !replay_timer_expired) begin
           //***********************************RAM******************************************//
        write_en              = 1'b1 ;
     //********************************Searching***************************************************//
     store_add_valid       = 1'b1 ;
      end else begin
           //***********************************RAM******************************************//
        write_en              = 1'b1 ;
     //********************************Searching***************************************************//
     store_add_valid       = 1'b1 ;
      end
    end

    ACK_Type: begin
      if (!replay_timer_expired && !retrain_success_tx && !((ACK_NAK_Type == 1'b0) || Retransimation_Case) && !purge_en) begin
       //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Retry_Process_EN      = 1'b0 ;
       Purge_EN_TLP          = 1'b0 ;
       Blocking_link_retrain = 1'b0 ;
       Block_TLP_From_Replay = 1'b0 ;
       //***********************************RAM******************************************//
       read_en               = 1'b0 ;
       write_en              = 1'b0 ;
       //**********************************Arbiter_TX******************************************//
       TLP_Retry_Buffer_Valid = 1'b0 ;                       
       Req_to_Retry           = 1'b0 ;
       //********************************Searching***************************************************//
       store_add_valid        = 1'b0 ;
       //****************************Replay_Timer*************************************************//
       Retransimte_State_Restart = 1'b0 ;
       RAM_Empty_RST             = 1'b0 ;
       if ( link_retrain ) begin 
       //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Block_TLP_From_Replay = 1'b1 ;
       end
       else 
       Block_TLP_From_Replay = 1'b0 ;
      end else if (replay_timer_expired || retrain_success_tx || ((ACK_NAK_Type == 1'b0) && Retransimation_Case)) begin
     //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
     Retry_Process_EN      = 1'b1 ;
     Block_TLP_From_Replay = 1'b1 ;
     //***********************************RAM******************************************//
     if (TLP_Retry_Buffer_En == 1'b1) begin 
     read_en               = 1'b1 ;
     end else 
     read_en               = 1'b0 ;
     //**********************************Arbiter_TX******************************************//                     
     Req_to_Retry           = 1'b1 ; 
     end else if (ACK_NAK_Number == 8'h01 && Sequance_Num_vaild) begin
     //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
     Retry_Process_EN      = 1'b1 ;
     Purge_EN_TLP          = 1'b1 ;
     Block_TLP_From_Replay = 1'b1 ;
     ACK_RST = 1'b0;
     Req_to_Retry = 1'b1;
     NAK_Increment = 1'b1;
     Retransimte_State_Restart = 1'b1;
      end else begin
       //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Retry_Process_EN      = 1'b0 ;
       Purge_EN_TLP          = 1'b0 ;
       Blocking_link_retrain = 1'b0 ;
       Block_TLP_From_Replay = 1'b0 ;
       //***********************************RAM******************************************//
       read_en               = 1'b0 ;
       write_en              = 1'b0 ;
       //**********************************Arbiter_TX******************************************//
       TLP_Retry_Buffer_Valid = 1'b0 ;                       
       Req_to_Retry           = 1'b0 ;
       //********************************Searching***************************************************//
       store_add_valid        = 1'b0 ;
       //****************************Replay_Timer*************************************************//
       Retransimte_State_Restart = 1'b0 ;
       RAM_Empty_RST             = 1'b0 ;
       if ( link_retrain ) begin 
       //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Block_TLP_From_Replay = 1'b1 ;
       end
       else 
       Block_TLP_From_Replay = 1'b0 ;
      end
    end

    NAK_Type: begin
     //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
     Retry_Process_EN      = 1'b1 ;
     Block_TLP_From_Replay = 1'b1 ;
     //***********************************RAM******************************************//
     if (TLP_Retry_Buffer_En == 1'b1) begin 
     read_en               = 1'b1 ;
     end else 
     read_en               = 1'b0 ;
     //**********************************Arbiter_TX******************************************//                     
     Req_to_Retry           = 1'b1 ; 
    end

    RETRY: begin
  if (ACK_NAK_Number == 8'h00 && Sequance_Num_vaild) begin
    
  ACK_RST = 1'b1;
  NAK_Increment = 1'b0;
  ACKED_Case=1;
  Purge_EN_TLP = 1'b1;
  end else if (ACK_NAK_Number == 8'h01 && Sequance_Num_vaild) begin
       Retry_Process_EN      = 1'b1 ;
     Purge_EN_TLP          = 1'b1 ;
     Block_TLP_From_Replay = 1'b1 ;
     ACK_RST = 1'b0;
     Req_to_Retry = 1'b1;
     NAK_Increment = 1'b1;
     Retransimte_State_Restart = 1'b1;
  end else if (replay_timer_expired && !link_retrain) begin
   //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
     Retry_Process_EN      = 1'b1 ;
     Block_TLP_From_Replay = 1'b1 ;
     //***********************************RAM******************************************//
     if (TLP_Retry_Buffer_En == 1'b1) begin 
     read_en               = 1'b1 ;
     end else 
     read_en               = 1'b0 ;
     //**********************************Arbiter_TX******************************************//                     
     Req_to_Retry           = 1'b1 ; 
  end else if (link_retrain) begin
       //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
     Blocking_link_retrain = 1'b1 ;
  end 
  
  else if (!Retransimation_Case && !TLP_valid && !Sequance_Num_vaild) begin
   //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Retry_Process_EN      = 1'b0 ;
       Purge_EN_TLP          = 1'b0 ;
       Blocking_link_retrain = 1'b0 ;
       Block_TLP_From_Replay = 1'b0 ;
       //***********************************RAM******************************************//
       read_en               = 1'b0 ;
       write_en              = 1'b0 ;
       //**********************************Arbiter_TX******************************************//
       TLP_Retry_Buffer_Valid = 1'b0 ;                       
       Req_to_Retry           = 1'b0 ;
       //********************************Searching***************************************************//
       store_add_valid        = 1'b0 ;
       //****************************Replay_Timer*************************************************//
       Retransimte_State_Restart = 1'b0 ;
       RAM_Empty_RST             = 1'b0 ;
       if ( link_retrain ) begin 
       //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Block_TLP_From_Replay = 1'b1 ;
       end
       else 
       Block_TLP_From_Replay = 1'b0 ;
  end
  else begin
   //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
     Retry_Process_EN      = 1'b1 ;
     Block_TLP_From_Replay = 1'b1 ;
     //***********************************RAM******************************************//
     if (TLP_Retry_Buffer_En == 1'b1) begin 
     read_en               = 1'b1 ;
     end else 
     read_en               = 1'b0 ;
     //**********************************Arbiter_TX******************************************//                     
     Req_to_Retry           = 1'b1 ; 
  end
end

    EXPIRE: begin
     //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Retry_Process_EN      = 1'b0 ;
       Purge_EN_TLP          = 1'b0 ;
       Blocking_link_retrain = 1'b0 ;
       Block_TLP_From_Replay = 1'b0 ;
       //***********************************RAM******************************************//
       read_en               = 1'b0 ;
       write_en              = 1'b0 ;
       //**********************************Arbiter_TX******************************************//
       TLP_Retry_Buffer_Valid = 1'b0 ;                       
       Req_to_Retry           = 1'b0 ;
       //********************************Searching***************************************************//
       store_add_valid        = 1'b0 ;
       //****************************Replay_Timer*************************************************//
       Retransimte_State_Restart = 1'b0 ;
       RAM_Empty_RST             = 1'b0 ;
       if ( link_retrain ) begin 
       //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Block_TLP_From_Replay = 1'b1 ;
       end
       else 
       Block_TLP_From_Replay = 1'b0 ;
    end

    default: begin 
             //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Retry_Process_EN      = 1'b0 ;
       Purge_EN_TLP          = 1'b0 ;
       Blocking_link_retrain = 1'b0 ;
       Block_TLP_From_Replay = 1'b0 ;
       //***********************************RAM******************************************//
       read_en               = 1'b0 ;
       write_en              = 1'b0 ;
       //**********************************Arbiter_TX******************************************//
       TLP_Retry_Buffer_Valid = 1'b0 ;                       
       Req_to_Retry           = 1'b0 ;
       //********************************Searching***************************************************//
       store_add_valid        = 1'b0 ;
       //****************************Replay_Timer*************************************************//
       Retransimte_State_Restart = 1'b0 ;
       RAM_Empty_RST             = 1'b0 ;
       if ( link_retrain ) begin 
       //************************INPUT DATA FROM SEQ&LCRC BLOCK*******************************//
       Block_TLP_From_Replay = 1'b1 ;
       end
       else 
       Block_TLP_From_Replay = 1'b0 ;
         end 
  endcase
end
//*********************************************************************************************************************************//

//*************moving write_address_to_first_free_space_in_the_RAM**********************//
always @(posedge clk or negedge rst) begin
    if (!rst)begin
      write_address <= 9'b0;
      write_address_to_register <= 9'b0;
    end else
      // When a new TLP is accepted (TLP_valid), increment the pointer.
      if (current_state == STORE && TLP_valid )
        write_address <= write_address + 1 ;
        else 
        write_address <= write_address ;
      if (SOP) 
        write_address_to_register <= write_address ;
        else 
        write_address_to_register <= write_address_to_register ;
  end

//*************moving Read_address_to_first_occuped_space_in_the_RAM**********************//
always @(posedge clk or negedge rst) begin
    if (!rst)
      read_address <= 9'b0;
    else if (purge_en)
      read_address <= purge_address ;
    else if (current_state == RETRY && read_en == 1'b1)
      read_address <= read_address + 1 ;
    else 
      read_address <= read_address ;
  end
//******************************How_Much_Empty_Retry*************************************//
always @(posedge clk or negedge rst) begin
    if (!rst) begin 
      How_Much_Empty_Retry <= 10'd512;
    end else begin  
    if (write_address > read_address ) begin  
      How_Much_Empty_Retry <= 512 - (write_address - read_address ) ;
     end else begin  
       How_Much_Empty_Retry <=  read_address - write_address  ;
     end 
   end 
  end  
//************************************retry_operation**************************************//
always @(*) begin 
    if ( Req_to_Retry && TLP_Retry_Buffer_En ) begin 
      TLP_Retry_Buffer_Last_Byte  = last_byte_out ;
      TLP_Retry_Buffer_SOP        = SOP ; 
      TLP_Retry_Buffer_EOP        = EOP ;
      TLP_Retry_Buffer_Length_PKT = length_PKT_out ;
      TLP_Retry_Buffer            = Data_out ;
    end
    else begin 
      TLP_Retry_Buffer_Last_Byte  = 0 ;
      TLP_Retry_Buffer_SOP        = 0 ;
      TLP_Retry_Buffer_EOP        = 0 ;
      TLP_Retry_Buffer_Length_PKT = 0 ;
      TLP_Retry_Buffer            = 0 ;
    end
   end  
//********************************store_operation******************************************//
always @ (*) begin
    if ( TLP_valid && !link_retrain && !Sequance_Num_vaild ) begin
    Data_in       = PKT_SEQ_LCRC  ;
    last_byte_in  = TLP_last_Byte ;
  //  sop_in        = SOP       ;
 //   eop_in        = EOP       ;
    length_PKT_in = Length_PKT    ;
    end 
    else begin 
      Data_in       = 0 ;
      last_byte_in  = 0 ;
    //  sop_in        = 0 ;
     // eop_in        = 0 ;
      length_PKT_in = 0 ;
    end
end
endmodule

