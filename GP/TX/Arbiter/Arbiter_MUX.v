/*
******************************************************************************
 * File Name   : Arbiter_MUX
 *
 * Description : This Module send output packet based on ARB_Selection
 *
 * Duration    : 1/3/2025 
 *
 * Author      : Moamen_Ashraf & Hammam_Farraj   
 *
 *******************************************************************************/

module Arbiter_MUX 
(

 // Packet From SEQ_LCRC
 input wire            CLK,
 input wire            RST,
 input wire [511:0]    TLP,
 input wire		       TLP_Valid_LCRC,	
 input wire [11:0]	   TLP_Length_Pkt,
 input wire		       TLP_SOP,         
 input wire	           Tlp_EOP_LCRC,
 input wire [6:0]	   TLP_Last_Byte, 
 
 // Packet From Retry_buffer
 input wire [511:0]     Tlp_retry_buffer,
 input wire 	        Tlp_retry_buffer_SOP,
 input wire	            Tlp_retry_buffer_EOP,       
 input wire	            Tlp_Retry_buffer_Valid,
 input wire [6:0]       Tlp_retry_buffer_Last_byte,
 input wire [11:0]      TLP_retry_buffer_Length, 
 
 // Packet From DLLP_Gen
 input wire [47:0]      DLLP,
 input wire	            Dllp_Valid,
   
 // From_FSM
 input wire 	        DLLP_SOP,
 input wire		        DLLP_EOP,       
 input wire      	    packet_type,
 input wire [1:0]	    Arb_selection,
 
 input wire			    Throttel,
 input wire [47:0]      DLLP_Arb_regfile,

 
 output reg [511:0]  O_TX_phy_pkt,
 output reg          O_TX_phy_pkt_valid,
 output reg          O_TX_phy_pkt_type,
 output reg          O_TX_SOP,
 output reg          O_TX_EOP,
 output reg [6:0]    O_TX_phy_pkt_Last_byte,
 output reg [11:0]   O_TX_phy_pkt_Length
 

);

 always @ (*)
	begin
	  if(!Throttel)
	   begin
		
		case (Arb_selection)
		2'b00 : begin							// Send_Packet From SEQ_LCRC
				            O_TX_phy_pkt           = TLP;
                    O_TX_phy_pkt_valid     = TLP_Valid_LCRC;
                    O_TX_phy_pkt_type      = packet_type;
                    O_TX_SOP			            = TLP_SOP;
                    O_TX_EOP 		            = Tlp_EOP_LCRC;
                    O_TX_phy_pkt_Last_byte = TLP_Last_Byte;
                    O_TX_phy_pkt_Length    = TLP_Length_Pkt;
				end

		2'b01 : begin					        // Send_Packet From Retry_buffer
				            O_TX_phy_pkt           = Tlp_retry_buffer;
                    O_TX_phy_pkt_valid     = Tlp_Retry_buffer_Valid;
                    O_TX_phy_pkt_type      = packet_type;
                    O_TX_SOP			            = Tlp_retry_buffer_SOP;
                    O_TX_EOP 			           = Tlp_retry_buffer_EOP;
                    O_TX_phy_pkt_Last_byte = Tlp_retry_buffer_Last_byte;
				            O_TX_phy_pkt_Length    = TLP_retry_buffer_Length;
				end	
               
		2'b10 : begin						    // Send_Packet From DLLP_Arb_regfile	
	              	   O_TX_phy_pkt           = {464'h0, DLLP_Arb_regfile};
                    O_TX_phy_pkt_valid     = 1'b1;
                    O_TX_phy_pkt_type      = packet_type;
				end	

		2'b11 : begin						    // Send_Packet From DLLP_Gen
				            O_TX_phy_pkt           = {464'h0, DLLP};
                    O_TX_phy_pkt_valid     = Dllp_Valid;
                    O_TX_phy_pkt_type      = packet_type;
				end	
		endcase
	  end
	  
	  else
		begin
	     	O_TX_phy_pkt           = 512'h0;
        O_TX_phy_pkt_valid     = 1'b0;
        O_TX_phy_pkt_type      = 1'b0;
        O_TX_SOP               = 1'b0;
        O_TX_EOP               = 1'b0;
        O_TX_phy_pkt_Last_byte = 7'h0;
        O_TX_phy_pkt_Length    = 12'h0;
		end	
   end

endmodule
