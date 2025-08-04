
module searching
(
  
    input             CLK,
    input             RST,                // Active-high synchronous RST

    input             SOP_S,               // Start of Packet signal triggers a write operation
    input      [8:0 ] write_address_to_register,    // 9-bit value to be written into the register file    
    input      [11:0] Sequance_Num,      // 12-bit input for purge operation
    input             purge_en,
    input             store_add_valid,     // Trigger signal to start purge (clear) operation
    output reg [8:0 ] purge_address  // Output of the register value found at the purge address

);

    
    // Register file: 2048 registers, each 9 bits wide.
    reg [8:0] regfile [0:2047]; 

    // Write pointer (11 bits are enough to index 0 to 2047)
    reg [10:0] write_ptr; 
    
    // -------------------------------------------------------------------
    // Write Operation (Triggered by SOP_S)
    // -------------------------------------------------------------------
    // When SOP_S is asserted, we write the incoming 9-bit value from
    // write_address_to_register into the register at the current write_ptr. Then, 
    // write_en is raised for one cycle and the pointer is incremented (wrapping
    // to 0 when reaching the end).
    integer i;
    always @(posedge CLK or negedge RST ) begin
        if (!RST) begin
            write_ptr <= 11'd0;
            for ( i = 0 ; i <= 2047 ; i = i + 1)  
            regfile[i] <= 9'b0; 
         end else begin
            if (SOP_S) begin
                regfile[write_ptr] <= write_address_to_register;
                if (write_ptr == 2047) // Wrap around to 0 when reaching the end of the register file
                    write_ptr <= 11'd0;
                else
                    write_ptr <= write_ptr + 1; 
            end 
        end
    end


    // -------------------------------------------------------------------
    // Purge Operation
    // -------------------------------------------------------------------
        always @(posedge CLK or negedge RST ) begin
        if (!RST) begin
            purge_address<= 9'b0;
        end else begin
            // Start the purge process purge_en is asserted.
            if (purge_en) begin
    // it will be the value of read_address to point to the Start of the next packet 
              //  purge_address<= regfile[Sequance_Num[10:0] + 1 ];
                   purge_address <= regfile[(Sequance_Num[10:0] + 1) % 2048]; // Use modulo for wrap-around 
            end 
        end
    end

endmodule
