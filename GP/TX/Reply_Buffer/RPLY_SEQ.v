
module SequanceNumber (
    input  wire         CLK,                      // Clock signal
    input  wire         RST,                      // Asynchronous active-low RST

    input  wire [11:0]  Sequance_Number,          // New Sequence Number value
    input  wire         Sequance_Number_valid,    // Indicates when a new value is available
    input  wire         ACKED_Case,               // When high, outputs the stored Sequence Number to ACKED_Sequance_Number

    output reg  [11:0]  ACKED_Sequance_Number,    // Captured Sequence Number when ACKED_Case is asserted
    output wire [11:0]  Sequance_Number_Out       // Continuous output of the stored Sequence Number
);

    // Internal register to store the Sequence Number
    reg [11:0] sequance_reg;

    // Update the internal register when a new Sequence Number arrives
    always @(posedge CLK or negedge RST) begin
        if (!RST)
            sequance_reg <= 12'd0;
        else if (Sequance_Number_valid)
            sequance_reg <= Sequance_Number;
    end

    // Continuous assignment: always output the current stored Sequence Number
    assign Sequance_Number_Out = sequance_reg;

    // Capture ACKed Sequence Number when ACKED_Case is asserted
    always @(posedge CLK or negedge RST) begin
        if (!RST)
            ACKED_Sequance_Number <= 12'd0;
        else if (ACKED_Case)
            ACKED_Sequance_Number <= sequance_reg;
    end

endmodule
