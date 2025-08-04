module fsm (
    input  wire        fctrl_init1,
    input  wire        fctrl_init2, 
    input  wire        Init1_flag,
    input  wire [31:0] first_req,
    input  wire        first_valid,
    input  wire [31:0] sec_req,
    input  wire        sec_valid,
    input  wire [31:0] buffer_dllp_data,
    input  wire        buffer_dllp_valid,
    input  wire        reg1_full,
    input  wire        reg2_full,
    input  wire        reg3_full,
    input  wire        CLK, RST,
    output reg  [1:0]  first_add,
    output reg  [31:0] first_packet,
    output reg  [1:0]  sec_add,
    output reg  [31:0] sec_packet,
    output reg         write_en,
    output reg         read_en,
    output reg         crc_in_valid,
    output reg  [31:0] crc_data_in
);


parameter [2:0] IDLE1             = 3'b000,
                FCTRL1            = 3'b001,
                FCTRL2            = 3'b010,
                IDLE2             = 3'b011,
                DIRECT_HAND       = 3'b100,
                STORE_THEN_HANDLE = 3'b101;

reg [2:0] current_state, next_state;


always @(posedge CLK or negedge RST) begin
    if (!RST)
        current_state <= IDLE1;
    else
        current_state <= next_state;
end


always @(*) begin
    case (current_state)
        IDLE1:
            next_state = (Init1_flag) ? FCTRL1 : IDLE1;
        
        FCTRL1:
            next_state = (fctrl_init1) ? FCTRL2 : FCTRL1;
        
        FCTRL2:
            next_state = (fctrl_init2) ? IDLE2 : FCTRL2;
        
        IDLE2:
        begin
            //next_state = (first_valid&!sec_valid) ? DIRECT_HAND : IDLE2;
            if(first_valid)
            begin
                next_state=DIRECT_HAND;
            end
            else
            begin
               next_state=IDLE2;
            end
        end
        
        DIRECT_HAND:
        begin
            if(first_valid && !reg1_full && !reg2_full)
            begin
                next_state=DIRECT_HAND;
            end
            else if(first_valid&&reg1_full)
            begin
               next_state=STORE_THEN_HANDLE;
            end
             else if(first_valid&&reg2_full)
            begin
               next_state=STORE_THEN_HANDLE;
            end
            else if(!first_valid&&reg1_full)
            begin
               next_state=DIRECT_HAND;
            end
            else
            begin
               next_state=IDLE2;
            end
        end
        
        STORE_THEN_HANDLE:
        begin
            if (first_valid &&! reg1_full &&! reg2_full &&! reg3_full)
                next_state = DIRECT_HAND;
            else if (first_valid && reg1_full)
                next_state = STORE_THEN_HANDLE;
            else if (first_valid &&! reg1_full )
                next_state = STORE_THEN_HANDLE;
            else if (first_valid &&! reg2_full )
                next_state = STORE_THEN_HANDLE;
            else if (!first_valid && reg1_full)
                next_state = STORE_THEN_HANDLE;
            else if (!first_valid && !reg1_full && ! reg2_full)
                next_state = IDLE2;
            else 
                next_state = IDLE2; 
        end
        
        default:
            next_state = IDLE1;
    endcase
end


always @(*) begin
    
    first_add    = 2'b00;
    first_packet = 32'b0;
    sec_add      = 2'b00;
    sec_packet   = 32'b0;
    write_en     = 0;
    read_en      = 0;
    crc_in_valid = 0;
    crc_data_in  = 32'b0;
    
    case (current_state)
        IDLE1:begin
             if(Init1_flag)
               begin
                   crc_data_in=first_req;
			crc_in_valid=first_valid;
                 
                end
		
		end
		IDLE2: begin
           if(first_valid&&!sec_valid)
		    begin
		     crc_data_in  = first_req;
             crc_in_valid = first_valid;
		    end
		   else if (first_valid&&sec_valid)
		   begin
		    crc_data_in  = first_req;
            crc_in_valid = first_valid;
			first_add    = 2'b01;
            first_packet = sec_req;
		   end
           else
           begin
            crc_data_in  = 0;
            crc_in_valid = 0;
			first_add    = 2'b00;
            first_packet = 0;

           end
			
        end
        
        FCTRL1, FCTRL2: begin
            crc_data_in=first_req;
			crc_in_valid=first_valid;
        end
        
        DIRECT_HAND: begin
           if(first_valid&&sec_valid&&!reg1_full)
		   begin
            read_en = 0;
		        crc_data_in  = first_req;
            crc_in_valid = first_valid;
			      first_add    = 2'b01;
            first_packet = sec_req;
            sec_add      = 2'b00;
            sec_packet   = 0;
            write_en     = 1;
		   end
           else if (first_valid&&!sec_valid&&!reg1_full)
		   begin 
            read_en = 0;
            crc_data_in  = first_req;
            crc_in_valid = first_valid;
			first_add    = 2'b00;
            first_packet = 0;
            sec_add      = 2'b00;
            sec_packet   = 0;
		   end
		   else if (first_valid&&!sec_valid&&reg1_full)
		   begin 
            read_en = 1;
            crc_data_in  = buffer_dllp_data;
            crc_in_valid = buffer_dllp_valid;
		       	first_add    = 2'b10;
            first_packet = first_req;
            sec_add      = 2'b00;
            sec_packet   = 0;
            write_en     = 1;
		   end
            else if (first_valid&&sec_valid&&reg1_full)
		   begin 
            read_en = 1;
            crc_data_in  = buffer_dllp_data;
            crc_in_valid = buffer_dllp_valid;
			      first_add    = 2'b10;
            first_packet = first_req;
            sec_add      = 2'b11;
            sec_packet   = sec_req;
            write_en     = 1;
		   end
          
		   else
		    begin
             read_en = 0;
		         crc_data_in  = 0;
             crc_in_valid = 0;
			       first_add    = 2'b00;
             first_packet = 0;
             sec_add      = 2'b11;
             sec_packet   = sec_req;
		    end
            
        end
        
        STORE_THEN_HANDLE: begin
            read_en = 1;                          //shifting in register file happen after read_en or always happen
            crc_data_in  = buffer_dllp_data;
            crc_in_valid = buffer_dllp_valid;
            
            if (first_valid&!sec_valid) begin
                case ({reg3_full, reg2_full, reg1_full})
                    3'b000: first_add = 2'b01;
                    3'b001: first_add = 2'b10;
                    3'b011: first_add = 2'b11;
                    3'b101: first_add = 2'b10;
                    3'b010: first_add = 2'b11;
                    default: first_add = 2'b00;
                endcase
                first_packet = first_req;
                write_en     = 1;
            end
            
           else if (first_valid&&sec_valid) begin
                case ({reg3_full, reg2_full, reg1_full})
                    3'b000:
                    begin
                     first_add = 2'b01;
                     sec_add   = 2'b10;
                    end
                    3'b001:
                    begin
                     first_add = 2'b10;
                     sec_add   = 2'b11;
                    end
                    default: 
                    begin
                     first_add = 2'b00;
                     sec_add   = 2'b00;
                    end
                endcase
                first_packet = first_req;
                sec_packet   = sec_req;
                write_en     = 1;
            end
          else
            begin
             first_packet = first_req;
             sec_packet   = sec_req;
             write_en     = 1;
           end
            
        end
    endcase
end

endmodule
