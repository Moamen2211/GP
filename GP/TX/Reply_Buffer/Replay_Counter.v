//***********************************************************************************************//
//Main functions :
//Design Replay_Counter .
//it is a counter that counts from 1 to 4 only . 
//The counter will do RST if it receives the signal ACK_RST .
//After the 4 counters it will roll over . 
//The counter increases by one when a signal  Increment_Expire or NAK_Incremente is raised, 
//When the counter reaches the number 4, it raises a signal called link_retrain and Timer_RST_Phy 
//The value remains one on the cycle where Replay_Counter equal 4 .
//***********************************************************************************************//
module Replay_Counter (
    input  wire       CLK,              // Clock signal
    input wire        RST ,

    input  wire       ACK_RST,          // Reset signal
    input  wire       NAK_Increment,   // Increment condition signal
    input  wire       Increment_Expire,// Increment condition signal
    output reg        link_retrain,     // Asserted when counter == 4
    output reg        Timer_RST_Phy    // Asserted when counter == 4


   
);

    reg  [1:0] counter  ;        // 3-bit counter: valid counts 0 to 4

    always @(posedge CLK or negedge RST ) begin
    
        if (ACK_RST || !RST) begin
            counter        <= 0;
            link_retrain   <= 0;
            Timer_RST_Phy  <= 0;
        end 
          else begin
            // Update counter
            if (NAK_Increment || Increment_Expire) begin
                if (counter == 3) begin
                link_retrain   <= 1;
                Timer_RST_Phy  <= 1;
                counter <= 0;    // roll over if already at 4
                end 
                else begin
                counter <= counter + 1;
                link_retrain   <= 0;
                Timer_RST_Phy  <= 0;
                end
             end
           end 
    end


endmodule