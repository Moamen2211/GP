 
 /******************************************************************************
 * File Name   : ACK_NAK_Handler
 *
 * Description : This Module Generate ACK_NAK_Flag && ACK_NAK_Seq
 *
 * Duration    : 3/6/2025
 *
 * Author      :   Moamen_Ashraf & Hammam_Farraj 
 *
 *******************************************************************************/


module ACK_NAK_Handler

(
  input wire 		CLK,
  input wire	    RST,
  input wire	    Throttel,
  input wire	    TLP_EOP,  
  input wire	    Matched,
  input wire	    Larger,
  input wire	    Smaller,
  input wire	    TLP_Checkd_Suc,
  input wire [11:0] NRS_CNT,
  
  output reg       TLP_True,
  output reg       ACK_NAK_Flag,
  output reg[11:0] ACK_NAK_Seq,
  output reg       Valid_ACK_NAK  // To DLLP_GEN
  
);

 reg 	   Timer_done;
 reg [1:0] ACK_NAK_Latency_CNT;

 // each 4 packets ---> Set Timer_done
always @ (posedge CLK , negedge RST)
	begin
		if(!RST)
			begin
				Timer_done = 1'b0;
			end
		else if (ACK_NAK_Latency_CNT == 2'b11)
			begin
				Timer_done = 1'b1;
			end
		else
			begin
				Timer_done = 1'b0;
			end
    end

// each Correct Packet increase ACK_NAK_Latency_CNT
always @ (posedge CLK , negedge RST)
	begin
		if(!RST)
			begin
				ACK_NAK_Latency_CNT	= 2'b0;
				ACK_NAK_Flag = 1'b0;
				ACK_NAK_Seq  = 12'b0;
				Valid_ACK_NAK = 1'b0;
			end
		else if (Matched && TLP_Checkd_Suc)
			begin
				ACK_NAK_Latency_CNT	= ACK_NAK_Latency_CNT + 1;
			end
		else
			begin
				ACK_NAK_Latency_CNT	= ACK_NAK_Latency_CNT;
			end
	end
	
// Handle NAK_Flag	
reg NAK_Flag;
		
always @ (*)
	begin
		if(!Throttel)
			begin
				if(Larger || !TLP_Checkd_Suc)
					begin
					    NAK_Flag = 1'b1; 
					end
				else if (Matched && TLP_Checkd_Suc)
					begin
						NAK_Flag = 1'b0;
					end
		        else
		        	begin
		        		NAK_Flag = 1'b0; 				
		        	end
			end
	    else
	    	begin
	    		NAK_Flag = 1'b0; 				
	    	end															
	end

	
// ACK_NAK_Flag & ACK_NAK_Seq output
always @ (*)
	begin
		if (!Throttel)
			begin
				if(NAK_Flag && TLP_EOP)
					begin
					    ACK_NAK_Flag  = 1'b1;
						Valid_ACK_NAK = 1'b1;
						ACK_NAK_Seq   =  NRS_CNT;
					end
					
				else if ((Matched || Smaller) && TLP_Checkd_Suc)
					begin
					  if(Timer_done)
						begin
						  ACK_NAK_Latency_CNT = 2'b0;      // Restart the Latency Counter
						  ACK_NAK_Flag 		  = 1'b0;
						  Valid_ACK_NAK       = 1'b1;
						  ACK_NAK_Seq  		  =  NRS_CNT;						  
						end						  
					  else
						begin
						  ACK_NAK_Flag  = 1'b0;
						  ACK_NAK_Seq   =  12'b0;
						  Valid_ACK_NAK = 1'b0;
						end	
					end	
		        else			
		          begin
		           ACK_NAK_Flag  = 1'b0;
		           ACK_NAK_Seq   =  12'b0;
				   Valid_ACK_NAK = 1'b0;
		          end	
			end					
		else			
		  begin
		   ACK_NAK_Flag  = 1'b0;
		   ACK_NAK_Seq   =  12'b0;
		   Valid_ACK_NAK = 1'b0;
		  end
	end
	
	
// Signal indicate TLP is True		
always @(*)
	begin
		TLP_True = 0;
		if(Matched && TLP_Checkd_Suc)
			begin
				TLP_True = 1;
			end
		else
			begin
				TLP_True = 0;
			end
	end
	
	
endmodule