 
 /******************************************************************************
 * File Name: SEQ_NUM_RX
 *
 * Description: This Module Ckeck Comming SEQ From TX
 *
 * Duration : 1/6/2025
 *
 * Author: Moamen_Ashraf & Hammam_Farraj 
 *
 *******************************************************************************/


module SEQ_NUM_RX

(
  input wire	   	 CLK,
  input wire	   	 RST,
  input wire [511:0] TLP,             // TLP_i_RX direct
  input wire		 TLP_SOP,         // SOP From LCRC
  input wire		 TLP_EOP,  		
  input wire		 TLP_Valid_LCRC, 
  input wire		 Throttel,
  input wire [6:0]	 TLP_Last_Byte, 
  
  output reg 		 Matched,
  output reg		 Larger,
  output reg		 Smaller,
  output reg [11:0]	 NRS_CNT
   
);


always @ (posedge CLK , negedge RST)
	begin
		if(!RST)
			begin
				NRS_CNT <= 12'b0;
			end
		else if (TLP_SOP && TLP_Valid_LCRC)
			begin
				NRS_CNT <= NRS_CNT + 1;
			end
		else
			begin
				NRS_CNT <= NRS_CNT;
			end
	end
	
always @ (*)
	begin
	
	 Matched   = 1'b0;
	 Larger   = 1'b0;
	 Smaller  = 1'b0;
	 
  if (!Throttel)
   begin
	if(TLP_SOP && TLP_Valid_LCRC)
	  begin
	    case (TLP_Last_Byte)	

			7'd10 : begin
			
					if(TLP[79:64] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[79:64] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			7'd14 : begin 
			
					if(TLP[111:96] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[111:96] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			7'd18 : begin 
			
					if(TLP[143:128] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[143:128] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
			7'd22 : begin 
			
					if(TLP[175:160] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[175:160] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			7'd26 : begin 
			
					if(TLP[207:192] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[207:192] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			7'd30 : begin 
			
					if(TLP[239:224] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[239:224] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			7'd34 : begin 
			
					if(TLP[271:256] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[271:256] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			7'd38 : begin 
			
					if(TLP[303:288] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[303:288] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					

			7'd42 : begin 
			
					if(TLP[335:320] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[335:320] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			7'd46 : begin 
			
					if(TLP[367:352] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[367:352] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			7'd50 : begin 
			
					if(TLP[399:384] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[399:384] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			7'd54 : begin 
			
					if(TLP[431:416] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[431:416] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			7'd58 : begin 
			
					if(TLP[463:448] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[463:448] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			7'd62 : begin 
			
					if(TLP[511:496] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[511:496] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					

			7'd64 : begin 
			
					if(TLP[511:496] == NRS_CNT)
					  begin
						if(TLP_EOP)
						begin
						 Matched   = 1'b1;
						end	
						else
						begin
						 Matched   = 1'b0;
						end						
					  end
					else if ((TLP[511:496] < NRS_CNT))
					  begin
						if(TLP_EOP)
						begin
						 Smaller   = 1'b1;
						end	
						else
						begin
						 Smaller   = 1'b0;
						end						
					  end
					else
					  begin
						if(TLP_EOP)
						begin
						 Larger   = 1'b1;
						end	
						else
						begin
						 Larger   = 1'b0;
						end						
					  end
					end
					
			default : begin
				        Matched   = 1'b0;
	                    Larger   = 1'b0;
	                    Smaller  = 1'b0;				
					  end
	 endcase
    end
   end
  else
	begin
	  Matched  = 1'b0;
	  Larger   = 1'b0;
	  Smaller  = 1'b0;
	end
end
endmodule
