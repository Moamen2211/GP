
module priority_handler(
    input wire flctrl_valid_TX,       // Global validity signal
    input wire [31:0] fc_core,        // Flow control request signal
    input wire ACK_DLLP_valid,        // Validity flag for ACK/NAK requests
    input wire [31:0] ack_nak_core,   // ACK/NAK request signal
    input wire PM_valid,              // Validity flag for PM requests
    input wire [31:0] PM_core,        // Power Management request signal
    output reg [31:0] first_req,      // Highest priority request
    output reg first_valid,           // Indicates if first_req is valid
    output reg [31:0] sec_req,        // Second priority request
    output reg sec_valid              // Indicates if sec_req is valid

);

    always @(*) begin
        // Initialize outputs to invalid
        first_req = 32'b0;
        first_valid = 1'b0;
        sec_req = 32'b0;
        sec_valid = 1'b0;
       // third_req = 32'b0;
       // third_valid = 1'b0;

        // Check for active requests based on validity signals
        case ({ACK_DLLP_valid, flctrl_valid_TX, PM_valid})
            3'b000: begin 
                first_req = 0;
                sec_req = 0;
                first_valid = 1'b0;
                sec_valid = 1'b0;
               
            end

            /*3'b111: begin
                first_req = ack_nak_core;
                sec_req = fc_core;
                third_req = PM_core;
                first_valid = 1'b1;
                sec_valid = 1'b1;
                third_valid = 1'b1;
            end*/

            3'b100: begin
                first_req = ack_nak_core;
                sec_req = 32'b0;
               
                first_valid = 1'b1;
                sec_valid = 1'b0;
               
            end

            3'b010: begin
                first_req = fc_core;
                sec_req = 32'b0;
                
                first_valid = 1'b1;
                sec_valid = 1'b0;
                
            end

            3'b001: begin 
                first_req = PM_core;
                sec_req = 32'b0;
                
                first_valid = 1'b1;
                sec_valid = 1'b0;
               
            end

            3'b110: begin
                first_req = ack_nak_core;
                sec_req = fc_core;
               
                first_valid = 1'b1;
                sec_valid = 1'b1;
               
            end

            3'b101: begin     
                first_req = ack_nak_core;
                sec_req = PM_core;
                
                first_valid = 1'b1;
                sec_valid = 1'b1;
                
            end

            3'b011: begin  
                first_req = fc_core;
                sec_req = PM_core;
                first_valid = 1'b1;
                sec_valid = 1'b1;
                
            end

            default: begin
                first_req = 32'b0;
                sec_req = 32'b0;
                first_valid = 1'b0;
                sec_valid = 1'b0;
                
            end
        endcase
    end
endmodule
