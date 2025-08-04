
/************************************************************************************************
- RAM specs: [64-byte width, 512-depth]
- Max packet size: [4KB]
- Input signals: Data_In[511:0], Write_En, sop, eop, length_PKT[11:0], last_byte[5:0]
- Output signals: Data_Out[511:0], sop_out, eop_out, length_PKT_out[11:0], last_byte_out[5:0]
- Control signals: Write_Address[8:0], Read_Address[8:0], Read_En, purge_address[8:0]
Include wraparound logic for address pointers and metadata storage/retrieval functionality.
*************************************************************************************************/
module pkt_ram (
    input             CLK,
    input             RST,

   // Write side inputs
    input      [511:0] Data_In,
    input              sop_in,
    input              eop_in,
    input      [11:0]  length_PKT,
    input      [6:0]   last_byte,

   // Read side outputs
    output reg [511:0] Data_Out,
    output reg         sop_out,
    output reg         eop_out,
    output reg [11:0]  length_PKT_out,
    output reg [6:0]   last_byte_out,
    input      [8:0]   Write_Address,
    input      [8:0]   Read_Address,
    input              Read_En ,
     input              Write_En
);

//******Memory and metadata storage****//
reg [511:0] ram            [0:511];
reg         sop_meta       [0:511];
reg         eop_meta       [0:511];
reg [11:0 ] length_meta    [0:511];
reg [6:0  ] last_byte_meta [0:511];

// Write logic
    integer i;
always @(posedge CLK or negedge RST ) begin
    if (!RST) begin
    for ( i = 0; i <= 511 ; i = i + 1 ) begin 
    ram[i]             <= 0;
    sop_meta[i]        <= 0;
    eop_meta[i]        <= 0;
    length_meta[i]     <= 0;
    last_byte_meta [i] <= 0;
    end 
    end
    else if (Write_En) begin
            // Store data and metadata
            last_byte_meta[Write_Address] <= last_byte;
            ram[Write_Address]            <= Data_In;
            sop_meta[Write_Address]       <= sop_in;
            eop_meta[Write_Address]       <= eop_in;  
            if (sop_in) begin   
            length_meta[Write_Address]    <= length_PKT;
            end
        end 
    end


// Read logic
always @(*) 
   begin
         Data_Out      = 0;
        sop_out        = 0;
        eop_out        = 0;
        length_PKT_out = 0;
        last_byte_out  = 0; 
	 if (Read_En) 
		begin
        // Read data and metadata
        Data_Out       = ram[Read_Address];
        sop_out        = sop_meta[Read_Address];
        eop_out        = eop_meta[Read_Address];
        length_PKT_out = length_meta[Read_Address];
        last_byte_out  = last_byte_meta[Read_Address];
       end

	 else 
		begin
        // Read data and metadata
        Data_Out        = 0;
        sop_out         = 0;
        eop_out         = 0;
        length_PKT_out  = 0;
        last_byte_out   = 0; 
       end	   
end  

endmodule
