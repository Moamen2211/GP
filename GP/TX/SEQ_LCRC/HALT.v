 
 /******************************************************************************
 * File Name   : HALT
 *
 * Description : This Module Covering all Cases HALT TL
 *
 * Duration    : 13/4/2025
 *
 * Author      : Moamen_Ashraf & Hammam_Farraj   
 *
 *******************************************************************************/

module HALT 
(

  input wire        CLK,
  input wire        RST,
  input wire        TLP_SOP,
  input wire        TLP_EOP,
  input wire [11:0] TL_Length_Pkt,
  input wire        Retry_Process_en,
  input wire        Purge_Process_en,
  input wire [9:0]  Space_Valid_Retry_Buffer,
  input wire [11:0] Last_Ack_Seq_Num,
  input wire        Low_Power_Mode,
  input wire        Throttel,
  input wire        Flag_halt,						// Halt_From_Seq_Module
  input wire [11:0] Seq_Counter,
  input wire [2:0]  Halt_From_Arbiter_Num_Cycles,      
  input wire        Block_TLP_From_Replay,
  output wire       Halt_TL

);

  wire   Valid_length;
  wire   halt_en;

  reg        Halt_Retry;
  reg        Un_Valid_Seq_Num;
  reg [2:0]  Current_Counter;
  reg [11:0] TL_Length_Pkt_Reg;
  reg [2:0]  Halt_From_Arbiter_Num_Cycles_Reg;
  reg        Retry_Purge_Halt;
  reg        Low_Power_Mode_Halt;
  reg        Flag_done;
  
  
  
  // Check_Length_PKT 
  assign Valid_length = (Space_Valid_Retry_Buffer[9:0] > ( TL_Length_Pkt_Reg[11:0] + 6 ));
  
  // Halt_From_Arbiter
  assign halt_en = ( Current_Counter < (Halt_From_Arbiter_Num_Cycles_Reg[2:0]));
  
  
  always @(posedge CLK , negedge RST)
	begin
		if (!RST)
			begin
				TL_Length_Pkt_Reg  				 <= 12'b0;
				Halt_From_Arbiter_Num_Cycles_Reg <= 3'b0;
			end
		else 
			begin
			   TL_Length_Pkt_Reg  				<= TL_Length_Pkt;
			   Halt_From_Arbiter_Num_Cycles_Reg <= Halt_From_Arbiter_Num_Cycles - 1;
			end
    end
  


// halt_many_Cycles_From_Arbiter
always @ (posedge CLK , negedge RST) 
    begin
        if (!RST) 
          begin
		  
            Current_Counter <= 3'b0;
            Flag_done 	    <= 1'b0;
			
          end 
        else 
          begin
		  
            if ( ( halt_en && TLP_EOP ) || ( halt_en && !TLP_EOP ) )
              begin
                Current_Counter <= Current_Counter[2:0] + 1;
                Flag_done       <= 1'b1; 	
              end 
            else 
              begin
        
                Flag_done <=1'b0;
				
              end
          end
    end



  // HALTING_Comb
  always @ (*)
	begin
		if (TLP_SOP && !Valid_length)
			begin
			 Halt_Retry = 1'b1;	
			end
			
		else if (TLP_SOP && Valid_length)
			begin
			 Halt_Retry = 1'b0;
			end
			
		else if ( (Seq_Counter[11:0] - Last_Ack_Seq_Num[11:0]) >= 'd2048 )
			begin
				if (TLP_EOP)
					begin
			          Un_Valid_Seq_Num = 1'b1;
			        end
				else
					begin
			          Un_Valid_Seq_Num = 1'b0;
			        end					
            end
  
		else if ( Retry_Process_en || Purge_Process_en )
			begin
				if (TLP_EOP)
					begin
			          Retry_Purge_Halt = 1'b1;
			        end
				else
					begin
			          Retry_Purge_Halt = 1'b0;
			        end 
            end					

		else if ( Low_Power_Mode )
			begin
				if (TLP_EOP)
					begin
			          Low_Power_Mode_Halt = 1'b1;
			        end
				else
					begin
			          Low_Power_Mode_Halt = 1'b0;
			        end

            end
    end

 // Flag_Halt_to_TL
 assign Halt_TL = (Block_TLP_From_Replay | Throttel | Halt_Retry | Retry_Purge_Halt | Un_Valid_Seq_Num | Low_Power_Mode_Halt | Flag_done | Flag_halt );


endmodule


