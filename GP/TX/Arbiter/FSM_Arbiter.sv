/*
******************************************************************************
 * File Name   : FSM_Arbiter
 *
 * Description : This Module generate condition signals and next state 
 *
 * Duration    : 20/3/2025 
 *
 * Author      : Moamen_Ashraf & Hammam_Farraj     
 *
 *******************************************************************************/

module FSM_Arbiter
(

 input wire        CLK,
 input wire        RST,
 input wire        Throttel,
 input wire        TLP_Valid_LCRC,
 input wire        TLP_EOP_LCRC,
 input wire        TLP_Retry_buffer_Valid,
 input wire        Dllp_Valid,
 input wire        Req_to_retry,
 input wire        Valid_Data_IN_Reg,


 output reg       TLP_retry_buffer_en,
 output reg 	  Arb_regfile_write_en,
 output reg	      Arb_regfile_read_en,
 output reg [1:0] Arb_selection,
 output reg       packet_type,
 output reg	      DLLP_SOP,
 output reg	      DLLP_EOP
 
);

// Gray encoded states
typedef enum bit [2:0] {
          IDLE  		 = 3'b000,  // Gray Code 0
          SEND_TLP       = 3'b001,  // Gray Code 1
          SEND_DLLP      = 3'b011,  // Gray Code 3
          SEND_TLP_Retry = 3'b010,  // Gray Code 2
          Throttel_State = 3'b110   // Gray Code 6

} state_e ;

  state_e Current_state, Next_state ;

// State_Transition
always @ (posedge CLK , negedge RST)
	begin
		if (!RST)
			begin
			 Current_state <= IDLE;
			end
		else
			begin
			 Current_state <= Next_state;
			end			 
	end


// Next_State_Logic
always @ (*)
	begin

	case (Current_state)
	IDLE : begin
	        if (Throttel)
				begin
					Next_state = Throttel_State;
				end	
	       else if (TLP_Valid_LCRC && Dllp_Valid)       // Send_TLP
				begin
					Next_state = SEND_TLP;
				end
			else if (TLP_Valid_LCRC)				   // Send_TLP
				begin
					Next_state = SEND_TLP;
				end
			else if (Dllp_Valid && Valid_Data_IN_Reg) // Send_From_Register
				begin
					Next_state = SEND_DLLP;
				end					
			else if (Valid_Data_IN_Reg) 			   // Send_From_Register
				begin
					Next_state = SEND_DLLP;
				end							
			else if (Dllp_Valid)       				  // Send_From_DLLP_Gen
				begin
					Next_state = SEND_DLLP;
				end			
			else if (Dllp_Valid && TLP_Retry_buffer_Valid)  // Send_From_DLLP_Gen
				begin
					Next_state = SEND_DLLP;
				end
			else if (TLP_Retry_buffer_Valid)				// Send_From_Retry
				begin
					Next_state = SEND_TLP_Retry;
				end
			else 
				begin
					Next_state = IDLE;
				end			
			
		 end
			

	SEND_TLP : begin
	        if (Throttel)
				begin
					Next_state = Throttel_State;
				end	
			else if (TLP_Valid_LCRC)	
            	begin
            		Next_state = SEND_TLP;
            	end
			else if (TLP_Valid_LCRC && Dllp_Valid)	   // Send_TLP
				begin
					Next_state = SEND_TLP;
				end
			else if (Dllp_Valid && Valid_Data_IN_Reg) // Send_From_Register
				begin
					Next_state = SEND_DLLP;
				end
			else if (Dllp_Valid)                     // Send_From_Register
				begin
					Next_state = SEND_DLLP;
				end
			else if (TLP_Retry_buffer_Valid)		// Send_From_Retry
				begin
					Next_state = SEND_TLP_Retry;
				end	
			else
				begin
					Next_state = SEND_TLP;
				end			
			
		 end

	SEND_DLLP : begin
	        if (Throttel)
				begin
					Next_state = Throttel_State;
				end	
			else if (TLP_Valid_LCRC && Dllp_Valid)	   // Send_TLP
				begin
					Next_state = SEND_TLP;
				end				
			else if (TLP_Valid_LCRC)	
            	begin
            		Next_state = SEND_TLP;
            	end
			else if (Dllp_Valid && Valid_Data_IN_Reg) // Send_From_Register
				begin
					Next_state = SEND_DLLP;
				end
			else if (Dllp_Valid)                     // Send_From_Register
				begin
					Next_state = SEND_DLLP;
				end
			else if (TLP_Retry_buffer_Valid)		// Send_From_Retry
				begin
					Next_state = SEND_TLP_Retry;
				end	
			else
				begin
					Next_state = SEND_DLLP;
				end			
			
		 end				

	SEND_TLP_Retry : begin
	        if (Throttel)
				begin
					Next_state = Throttel_State;
				end	
			else if (TLP_Valid_LCRC)	               // Send_TLP
            	begin
            		Next_state = SEND_TLP;
            	end				
			else if (Dllp_Valid && Valid_Data_IN_Reg) // Send_From_Register
				begin
					Next_state = SEND_DLLP;
				end				
			else if (Dllp_Valid)	   				
				begin
					Next_state = SEND_DLLP;
				end				
			else if (TLP_Retry_buffer_Valid)		// Send_From_Retry
				begin
					Next_state = SEND_TLP_Retry;
				end	
			else
				begin
					Next_state = SEND_TLP_Retry;
				end			
			
		 end

	Throttel_State : begin
	        if (Throttel)
				begin
					Next_state = Throttel_State;
				end	
	       else if (TLP_Valid_LCRC && Dllp_Valid)       // Send_TLP
				begin
					Next_state = SEND_TLP;
				end
			else if (TLP_Valid_LCRC)				   // Send_TLP
				begin
					Next_state = SEND_TLP;
				end
			else if (Dllp_Valid && Valid_Data_IN_Reg) // Send_From_Register
				begin
					Next_state = SEND_DLLP;
				end				
			else if (Valid_Data_IN_Reg) 			   // Send_From_Register
				begin
					Next_state = SEND_DLLP;
				end							
			else if (Dllp_Valid)       				  // Send_From_DLLP_Gen
				begin
					Next_state = SEND_DLLP;
				end				
			else if (Dllp_Valid && TLP_Retry_buffer_Valid)  // Send_From_DLLP_Gen
				begin
					Next_state = SEND_DLLP;
				end
			else if (TLP_Retry_buffer_Valid)				// Send_From_Retry
				begin
					Next_state = SEND_TLP_Retry;
				end
			else 
				begin
					Next_state = Throttel_State;
				end			
			
		 end
    default : begin
				Next_state = IDLE;
			  end	
  endcase
 end		

// Output_Logic
always @ (*)
   begin 
             TLP_retry_buffer_en  = 1'b0;
              Arb_regfile_write_en = 1'b0;
              Arb_regfile_read_en  = 1'b0;
              Arb_selection        = 2'b00;
              packet_type          = 1'b0;
              DLLP_SOP             = 1'b0;
              DLLP_EOP             = 1'b0;	
	
	case (Current_state)
	
	IDLE : 
	 begin
	     if (Throttel)
	        begin
		      TLP_retry_buffer_en  = 1'b0;
              Arb_regfile_write_en = 1'b0;
              Arb_regfile_read_en  = 1'b0;
              Arb_selection        = 2'b00;
              packet_type          = 1'b0;
              DLLP_SOP             = 1'b0;
              DLLP_EOP             = 1'b0;		
		   end
		else if (TLP_Valid_LCRC && Dllp_Valid) 
	            begin
				  Arb_regfile_write_en = 1'b1;
				  Arb_selection        = 2'b00;
				  packet_type          = 1'b1;
				end
        else if (TLP_Valid_LCRC)
		      begin
		        Arb_selection        = 2'b00;
		        packet_type          = 1'b1;
		      end 
	    else if (Dllp_Valid && Valid_Data_IN_Reg)
		       begin
				  Arb_regfile_write_en     = 1'b1;
				  Arb_regfile_read_en      = 1'b1;
				  Arb_selection            = 2'b10;
				  packet_type              = 1'b0;   // packet_type DLLP
				  DLLP_SOP                 = 1'b1;
                  DLLP_EOP                 = 1'b1;				  
				end
		else if (Valid_Data_IN_Reg) 
              begin
		        Arb_regfile_read_en      = 1'b1;
		        Arb_selection            = 2'b10;
			    packet_type              = 1'b0;      // packet_type DLLP
			    DLLP_SOP                 = 1'b1;
                DLLP_EOP                 = 1'b1;
             end
        else if (Dllp_Valid) 
            begin
			   Arb_selection          = 2'b11;
			   packet_type            = 1'b0;    // packet_type TLP
		    end
		else if (Dllp_Valid && TLP_Retry_buffer_Valid)
             begin 		
               Arb_selection          = 2'b11;
			   packet_type            = 1'b0;
		     end
		else if (TLP_Retry_buffer_Valid)
                begin
				  Arb_selection        = 2'b01;
				  packet_type          = 1'b1;
				end	
		else 
		  begin
		      TLP_retry_buffer_en  = 1'b0;
              Arb_regfile_write_en = 1'b0;
              Arb_regfile_read_en  = 1'b0;
              Arb_selection        = 2'b00;
              packet_type          = 1'b0;
              DLLP_SOP             = 1'b0;
              DLLP_EOP             = 1'b0;		
		   end
		
   end	 
   
	SEND_TLP : begin	
			   if (TLP_Valid_LCRC)	
				begin
					if(Dllp_Valid)
						begin
					     Arb_regfile_write_en   = 1'b1;
						 Arb_selection          = 2'b00;
						 packet_type            = 1'b1;    // packet_type TLP
						end
					else 
						begin
					     Arb_regfile_write_en   = 1'b0;
						 Arb_selection          = 2'b00;
						 packet_type            = 1'b1;
						end						
				end
			else if (Valid_Data_IN_Reg && Dllp_Valid) // Send_From_Register
				begin
				  Arb_regfile_write_en     = 1'b1;
				  Arb_regfile_read_en      = 1'b1;
				  Arb_selection            = 2'b10;
				  packet_type              = 1'b0;   // packet_type DLLP
				  DLLP_SOP                 = 1'b1;
                  DLLP_EOP                 = 1'b1;				  
				end
			else if (Dllp_Valid) // Send_From_Register
				begin
				  Arb_selection        = 2'b11;
				  packet_type          = 1'b0;
				  DLLP_SOP             = 1'b1;
                  DLLP_EOP             = 1'b1;				  
				end				
				
			else if (TLP_Retry_buffer_Valid)		// Send_From_Retry
				begin
				  Arb_selection        = 2'b01;
				  packet_type          = 1'b1;
				end	
			else
				begin
				  Arb_selection        = 2'b00;
				  packet_type          = 1'b1;
				end			
			
		 end

	SEND_DLLP : begin	
			 if (TLP_Valid_LCRC && Dllp_Valid)	   // Send_TLP
				begin
				  Arb_regfile_write_en = 1'b1;
				  Arb_selection        = 2'b00;
				  packet_type          = 1'b1;
				end				
			else if (TLP_Valid_LCRC)	
            	begin
				      Arb_selection    = 2'b00;
				      packet_type      = 1'b1;
            	end
			else if (Dllp_Valid && Valid_Data_IN_Reg) // Send_From_Register
				begin
				  Arb_regfile_write_en = 1'b1;
				  Arb_regfile_read_en  = 1'b1;
				  Arb_selection        = 2'b10;
				  packet_type          = 1'b0;
				  DLLP_SOP             = 1'b1;
                  DLLP_EOP             = 1'b1;
				end
			else if (Dllp_Valid)                     // Send_From_DLLP_Gen
				begin
				  Arb_selection        = 2'b11;
				  packet_type          = 1'b0;
				  DLLP_SOP             = 1'b1;
                  DLLP_EOP             = 1'b1;				  
				end
			else if (TLP_Retry_buffer_Valid)		// Send_From_Retry
				begin
				  Arb_selection        = 2'b01;
				  packet_type          = 1'b1;
				end	
			else
				begin
				  Arb_selection        = 2'b11;
				  packet_type          = 1'b0;
				end			
			
		 end				

	SEND_TLP_Retry : begin
		    if (TLP_Valid_LCRC)	
            	begin
				  Arb_selection        = 2'b00;
				  packet_type          = 1'b1;
            	end	
			else if (Dllp_Valid && Valid_Data_IN_Reg) // Send_From_Register
				begin
				  Arb_regfile_write_en = 1'b1;
				  Arb_regfile_read_en  = 1'b1;
				  Arb_selection        = 2'b10;
				  packet_type          = 1'b0;
				  DLLP_SOP             = 1'b1;
                  DLLP_EOP             = 1'b1;				  
				end				
			else if (Dllp_Valid)	   				 // Send_DLLP_Gen
				begin
				  Arb_selection        = 2'b11;
				  packet_type          = 1'b0;
				  DLLP_SOP             = 1'b1;
                  DLLP_EOP             = 1'b1;				  
				end				
			else if (TLP_Retry_buffer_Valid)		// Send_From_Retry
				begin
				  Arb_selection        = 2'b01;
				  packet_type          = 1'b1;
				end	
			else
				begin
				  Arb_selection        = 2'b01;
				  packet_type          = 1'b1;
				end			
			
		 end

	Throttel_State :  begin
	              if (Throttel)
	         begin
		      TLP_retry_buffer_en  = 1'b0;
              Arb_regfile_write_en = 1'b0;
              Arb_regfile_read_en  = 1'b0;
              Arb_selection        = 2'b00;
              packet_type          = 1'b0;
              DLLP_SOP             = 1'b0;
              DLLP_EOP             = 1'b0;		
		   end
		else if (TLP_Valid_LCRC && Dllp_Valid) 
	            begin
				  Arb_regfile_write_en = 1'b1;
				  Arb_selection        = 2'b00;
				  packet_type          = 1'b1;
				end
        else if (TLP_Valid_LCRC)
		      begin
		        Arb_selection        = 2'b00;
		        packet_type          = 1'b1;
		      end 
	    else if (Dllp_Valid && Valid_Data_IN_Reg)
		       begin
				  Arb_regfile_write_en     = 1'b1;
				  Arb_regfile_read_en      = 1'b1;
				  Arb_selection            = 2'b10;
				  packet_type              = 1'b0;   // packet_type DLLP
				  DLLP_SOP                 = 1'b1;
                  DLLP_EOP                 = 1'b1;				  
				end
		else if (Valid_Data_IN_Reg) 
              begin
		        Arb_regfile_read_en      = 1'b1;
		        Arb_selection            = 2'b10;
			    packet_type              = 1'b0;      // packet_type DLLP
			    DLLP_SOP                 = 1'b1;
                DLLP_EOP                 = 1'b1;
             end
        else if (Dllp_Valid) 
            begin
			   Arb_selection          = 2'b11;
			   packet_type            = 1'b0;    // packet_type dllp
		    end
		else if (Dllp_Valid && TLP_Retry_buffer_Valid)
             begin 		
               Arb_selection          = 2'b11;
			   packet_type            = 1'b0;
		     end
		else if (TLP_Retry_buffer_Valid)
                begin
				  Arb_selection        = 2'b01;
				  packet_type          = 1'b1;
				end	
		else 
		  begin
		      TLP_retry_buffer_en  = 1'b0;
              Arb_regfile_write_en = 1'b0;
              Arb_regfile_read_en  = 1'b0;
              Arb_selection        = 2'b00;
              packet_type          = 1'b0;
              DLLP_SOP             = 1'b0;
              DLLP_EOP             = 1'b0;		
		   end
		end 
		
    default : begin
		         TLP_retry_buffer_en  = 1'b0;
                 Arb_regfile_write_en = 1'b0;
                 Arb_regfile_read_en  = 1'b0;
                 Arb_selection        = 2'b00;
                 packet_type          = 1'b0;
                 DLLP_SOP             = 1'b0;
                 DLLP_EOP             = 1'b0;
			  end	
  endcase
 end

// Valid_Retry_Process
always @ (*)
	begin
	  if(Req_to_retry && TLP_EOP_LCRC)
		begin
		   TLP_retry_buffer_en  = 1'b1;
		end
	 else
		begin
		  TLP_retry_buffer_en  = 1'b0;
		end
	end			

endmodule

