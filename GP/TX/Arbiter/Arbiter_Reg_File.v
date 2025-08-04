
/*
******************************************************************************
 * File Name   : Arbiter_Reg_File
 *
 * Description : This Module STORE DDLP 
 *
 * Duration    : 4/4/2025 
 *
 * Author      : Moamen_Ashraf & Hammam_Farraj   
 *
 *******************************************************************************/






module Arbiter_Reg_File
(
    // Inputs
    input wire         CLK,
    input wire         RST,
    input wire         Arb_regfile_write_en,
    input wire         Arb_regfile_read_en,
    input wire  [47:0] Dllp,
    
    // Outputs
    output reg  [47:0] DLLP_Arb_regfile,
    output reg  [2:0]  Halt_From_Arbiter_Num_Cycles,
    output wire        Valid_Data_IN_Reg
);

    integer i;
    reg [47:0] Reg_File [7:0];
    reg [2:0] wr_ptr, rd_ptr, count;
    reg  full; // Flag to indicate when the FIFO is full
    
    wire Flag_num_halt_cycles;
     
    assign Flag_num_halt_cycles = (count >= 5);
    assign Valid_Data_IN_Reg = (count != 0);             // Valid data when count is non-zero
    
    // Halt logic
    always @(*) 
        begin
        if (Flag_num_halt_cycles)
            Halt_From_Arbiter_Num_Cycles = 3'd5;
        else
            Halt_From_Arbiter_Num_Cycles = 3'b0;
        end
    
    // Combinational read logic and write 
always @(*)
    begin
        if (Arb_regfile_read_en && count > 0)
		     begin
              DLLP_Arb_regfile = Reg_File[rd_ptr];
			  
			 end
		else 
		 DLLP_Arb_regfile = 0 ;
		
    end
    
    // Sequential state update logic
always @(posedge CLK or negedge RST) 
    begin
        if (!RST) 
          begin
            wr_ptr           <= 0;
            rd_ptr           <= 0;
            count            <= 0;
            full             <= 0; // Initialize full flag
            for (i = 0; i < 8; i = i + 1)
                Reg_File[i]  <= 48'b0;
          end
        else 
          begin
		  
		  if (Arb_regfile_write_en && !full)
            begin
            Reg_File[wr_ptr] <= Dllp; 
            wr_ptr <= wr_ptr + 1; // Combinational pointer update
            end
		   if (Arb_regfile_read_en && count > 0)  
		    begin
             rd_ptr <=   rd_ptr + 1;
			 end 
            // Update count and full flag based on read/write operations
           else if (Arb_regfile_write_en && !Arb_regfile_read_en && count < 8)
                begin
                  count <= count + 1;
                  if(count == 7) full <= 1; // Set full when reaching 8 entries
                end
            else if (Arb_regfile_read_en && !Arb_regfile_write_en && count > 0)
                begin
                 count <= count - 1;
                 if (count != 7) full <= 0; // Clear full when count not equal 8 entries
                end
            else if (Arb_regfile_write_en && Arb_regfile_read_en && count < 8 && count > 0)
			     begin
                  count <= count; // Simultaneous read and write, no net change
				 end
            else
                begin
                  count <= count;                  // hold count when no condition applies
                  if (count == 0) full <= 0; //  full is cleared if empty
                end
           end
    end
endmodule