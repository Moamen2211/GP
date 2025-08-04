module Replay_Timer #(
    parameter CLK_FREQ = 100_000_000 )// Default clock frequency (100 MHz) 
(
    input wire CLK,
    input wire RST,

    input wire RAM_Empty_RST,
    input wire NAK_RST,
    input wire ACK_RST,
    input wire Timer_RST_Phy,
    input wire Retransmit_State_Restart,
    output reg replay_timer_expired,
    output reg Increment_Expire
);
    localparam COUNT_1_SEC = CLK_FREQ; // Cycles in 1 second
    reg [31:0] timer_count;
    reg timer_running;
    reg expired; // Flag to track expiration
    
    // Combined reset signal
    wire timer_reset = RAM_Empty_RST | NAK_RST | ACK_RST | Timer_RST_Phy;

    // Main timer logic
    always @(posedge CLK or negedge RST ) begin
        if (!RST || timer_reset) begin
            timer_count <= 0;
            timer_running <= 0;
            expired <= 0;
            replay_timer_expired <= 0;
            Increment_Expire <= 0;
        end else if (Retransmit_State_Restart) begin
            timer_count <= 0;
            timer_running <= 1;
            expired <= 0;
            replay_timer_expired <= 0;
            Increment_Expire <= 0;
        end else if (timer_running) begin
            if (timer_count < COUNT_1_SEC - 1) begin
                timer_count <= timer_count + 1;
            end else begin
                timer_running <= 0;
                expired <= 1; // Trigger expiration pulse
            end
        end
    end

    // Pulse generation for output signals
    always @(posedge CLK) begin
        if (expired) begin
            replay_timer_expired <= 1;
            Increment_Expire <= 1;
        end else begin
            replay_timer_expired <= 0;
            Increment_Expire <= 0;
        end
    end
endmodule