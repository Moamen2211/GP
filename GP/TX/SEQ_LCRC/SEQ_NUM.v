 
 /******************************************************************************
 * File Name   : SEQ_NUM
 *
 * Description : This Module Attached SEQ_NUM For each Comming Packet
 *
 * Duration    : 7/3/2025
 *
 * Author      : Moamen_Ashraf & Hammam_Farraj   
 *
 *******************************************************************************/

module SEQ_NUM
( 

   input wire         CLK,
   input wire		  RST,
   input wire [511:0] TLP_Packet,    
   input wire         TLP_Valid_Pkt,
   input wire         TLP_SOP,
   input wire         TLP_EOP,
   input wire [6:0]   TLP_Last_Byte,
   input wire         Throttel,
 
   output reg [511:0] Pkt_Seq, 
   output reg         Valid_Seq,
   output reg         O_EOP_Seq,   
   output reg [6:0]   Last_Byte,
   output reg [11:0]  Seq_Counter,
   output reg         Flag_halt
   
);

 wire store_TWO_Byte;
 

 reg [15:0] Reg_Seq; 
 

 assign store_TWO_Byte  = (Last_Byte > 7'd60);


// Counters-----> Seq_Counter 
always @(posedge CLK , negedge RST)
	begin
		if (!RST)
			begin
				Seq_Counter         <= 12'b0;
				Valid_Seq           <= 1'b0; 
				
			end
		else if (TLP_SOP && TLP_Valid_Pkt)
			begin
				Seq_Counter  <= Seq_Counter  + 1;	
				Valid_Seq    <= 1'b1;
			end
		else 
			begin
				Seq_Counter  <= Seq_Counter ;	
				Valid_Seq    <= 1'b0;
			end
	end

// store_TWO_Byte in Register	
always @ (*)
		begin
				Reg_Seq = 16'b0;		
		 if (TLP_Valid_Pkt && store_TWO_Byte)
			begin
                Reg_Seq [15:0] = TLP_Packet[15:0];				
			end
		 else
			begin
                Reg_Seq [15:0] = 16'b0;				
			end	

    end


// Cases_TLP_Last_Byte & handle -----> when Register two bytes & not Register & handle Halt_Clock_Cycle
reg  halt_CLK_cycle;
always @ (*)
	begin
	 if (!Throttel) 
		begin
			 halt_CLK_cycle = 1'b0; 
			  if (Flag_halt)
				begin
					Pkt_Seq    = Reg_Seq[15:0];
					Valid_Seq  = 1'b1;					
				end	
				
		case (TLP_Last_Byte)
						
		  7'd4 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[31:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [31:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end					 
				 end

		  7'd8 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[63:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [63:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end

		  7'd12 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[95:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [95:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end

		  7'd16 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[127:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [127:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end

		  7'd20 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[159:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [159:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end

		  7'd24 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[191:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [191:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end
				 
		  7'd28 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[223:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [223:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end				 
				 
		  7'd32 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[255:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [255:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end				 
				 
		  7'd36 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[287:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [287:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end				 
				 
		  7'd40 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[319:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [319:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end				 
				 
		  7'd44 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[351:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [351:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end				 
				 
		  7'd48 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[383:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [383:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end				 
				 
		  7'd52 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[415:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [415:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end				 
				 
		  7'd56 : begin
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[447:0]};
							Valid_Seq  = 1'b1;
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [447:0]};
							Valid_Seq  = 1'b1;
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end

		  7'd60 : begin
		  
						halt_CLK_cycle = 1'b1;
						
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[479:0]};
							Valid_Seq  = 1'b1;
				
						end
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [479:0]};
							Valid_Seq  = 1'b1;
							 
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
				 end

		  7'd64 : begin
		  
					 if (TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[511:16]};
							Valid_Seq  = 1'b1;
							halt_CLK_cycle = 1'b1;
						end
						
					 else if (TLP_SOP && TLP_Valid_Pkt && !TLP_EOP)
						begin
							Pkt_Seq = {{4'b0000,Seq_Counter[11:0]},TLP_Packet[511:16]};
							Valid_Seq  = 1'b1;
							  
						end						
					
					else if (!TLP_SOP && TLP_Valid_Pkt && !TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [511:16]};
							Valid_Seq  = 1'b1;
							  
						end	
						
					 else if (!TLP_SOP && TLP_Valid_Pkt && TLP_EOP)
						begin
							Pkt_Seq = {Reg_Seq[15:0],TLP_Packet [511:16]};
							Valid_Seq  = 1'b1;
							halt_CLK_cycle = 1'b1;  
						end
					 else 
						begin
							Pkt_Seq = 0;
							Valid_Seq  = 1'b0;
						end						
								
				 end
		 
			default :  begin 
						Pkt_Seq = 0 ;
						Valid_Seq  = 1'b0;						
					   end
		endcase
	end
	else 
		begin
			
			  Pkt_Seq          =  0;
			  Valid_Seq        = 1'b0;
			 
		end
		
		
 end

	
	// Halt_Clock_Cycle && flag_halt
	always @ (posedge CLK , negedge RST)
		begin
			if (!RST)
				begin 
				   Flag_halt <= 1'b0;
				end
		    else 
				begin
					Flag_halt <= ( TLP_EOP && halt_CLK_cycle ); 
				end	
			
		end	


// handle_change_last_byte_output
	
 wire   Case_last_byte_less_than_56, Case_last_byte_60, Case_last_byte_64;
 
 assign Case_last_byte_less_than_56  = (TLP_Last_Byte <= 7'd56);
 assign Case_last_byte_60            = (TLP_Last_Byte == 7'd60);
 assign Case_last_byte_64            = (TLP_Last_Byte == 7'd64);
  
always @ (*)
	begin
		 if (Flag_halt)
			begin
				if(Case_last_byte_60)
					begin
				     Last_Byte = 7'd0;
				     O_EOP_Seq = 1'b1;
			        end	
				else
					begin
				     Last_Byte = 7'd2;
				     O_EOP_Seq = 1'b1;
					 Valid_Seq = 1'b1;
			        end		
		    end	
		 else if (Case_last_byte_less_than_56 && TLP_Valid_Pkt)
			begin
				Last_Byte = TLP_Last_Byte + 2;
				O_EOP_Seq = 1'b1; 
				Valid_Seq = 1'b1;
			end
			
		else if (Case_last_byte_60 && TLP_Valid_Pkt)
			begin
				Last_Byte = 7'd62;
				O_EOP_Seq = 1'b0;
				Valid_Seq = 1'b1;
			end

		else if (Case_last_byte_64 && TLP_Valid_Pkt)
			begin
				Last_Byte = 7'd64;
				O_EOP_Seq = 1'b0;
				Valid_Seq = 1'b1;
			end
			
		else  
			begin
				Last_Byte = 7'd0;
				O_EOP_Seq = 1'b0;
				Valid_Seq = 1'b0;
			end	
			
	end
		
endmodule

