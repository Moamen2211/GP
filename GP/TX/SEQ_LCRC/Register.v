 
 /******************************************************************************
 * File Name   : Register
 *
 * Description : This Module Store incomming Packet in case Throttel
 *
 * Duration    : 12/4/2025
 *
 * Author      : Moamen_Ashraf & Hammam_Farraj   
 *
 *******************************************************************************/
 
module Register (

input wire         i_CLK,
input wire         i_RST,
input wire [511:0] i_TL_Packet,
input wire         i_TL_Valid_Pkt,
input wire         i_TL_SOP,
input wire         i_TL_EOP,
input wire  [11:0] i_TL_Length_Pkt,
input wire  [6:0 ] i_TL_Last_Byte,
input wire         Throttel,

output reg [511:0] O_TLP_Packet,          
output reg         O_TLP_Valid_Pkt,
output reg         O_TLP_SOP,
output reg         O_TLP_EOP,
output reg  [11:0] O_TLP_Length_Pkt,
output reg  [6:0 ] O_TLP_Last_Byte

);

reg [511:0] Register_PKT;

// Write_IN_Register
always @(posedge i_CLK , negedge i_RST)
	begin
		if (!i_RST)
			begin
				Register_PKT     <= 512'b0;
				O_TLP_Valid_Pkt  <= 1'b0;
				O_TLP_SOP        <= 1'b0;
				O_TLP_EOP        <= 1'b0;				
				O_TLP_Length_Pkt <= 12'b0;
				O_TLP_Last_Byte  <= 7'b0;

			end
		else if (i_TL_Valid_Pkt)
			begin
				if (!Throttel)
					begin
				      Register_PKT     <= i_TL_Packet;				  
					end
				else
					begin
				      Register_PKT     <= i_TL_Packet;
					end					  
				
			end
	end

// Read_From_Register
always @ (*)
	begin
		if (i_TL_Valid_Pkt && !Throttel)
			begin
				O_TLP_Packet     = Register_PKT;
				O_TLP_Valid_Pkt  = i_TL_Valid_Pkt;
				O_TLP_Length_Pkt = i_TL_Length_Pkt;
				O_TLP_Last_Byte  = i_TL_Last_Byte;
				O_TLP_SOP        = i_TL_SOP;
				O_TLP_EOP        = i_TL_EOP;				
			end
		else
			begin
				O_TLP_Packet     = 512'b0;
				O_TLP_Valid_Pkt  = 1'b0;
				O_TLP_Length_Pkt = 12'b0;
				O_TLP_Last_Byte  = 7'b0;
				O_TLP_SOP        = 1'b0;
				O_TLP_EOP        = 1'b0;				
			end			
	end

endmodule




