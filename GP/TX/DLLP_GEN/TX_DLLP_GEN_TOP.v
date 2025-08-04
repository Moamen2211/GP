module TOP_DESIGN_GEN 

/*---------- ------------
    inputs & outputs

---------  ------------*/
(

 input wire        CLK ,
 input wire        RST,
 input wire [31:0] PM_data,
 input wire [11:0] ACK_NAK_seq_num,
 input wire        flag_NAK ,
 input wire [1:0]  buffer_type_TX,
 input wire        ACK_DLLP_valid,
 input wire        PM_valid,
 input wire        flctrl_valid_TX,
 
 input wire        fctrl_init1, 
 input wire        fctrl_init2,
 input wire        Init1_flag,
 
 input wire [7:0]  flctrl_HDR_TX,
 input wire [11:0] flctrl_data_TX,

 
 
 output wire       dllp_valid,
 output wire [47:0]dllp 

);

/*---------- ------------
    internal signals

---------  ------------*/

 wire[1:0 ] fiRST_add;
 wire[31:0] fiRST_packet;
 wire[1:0 ] sec_add;
 wire[31:0] sec_packet;
 wire	    write_en;
 wire	    read_en;
 wire[31:0] buffer_dllp_data;
 wire	    buffer_dllp_valid;
 wire[31:0] crc_data_in;
 wire	    crc_in_valid;
 wire	    reg1_full;
 wire	    reg2_full;
 wire	    reg3_full;
 wire	    third_valid; 
 wire	    third_req;
 wire[31:0] sec_req ;       
 wire	    fiRST_valid;
 wire	    sec_valid;
 wire[31:0] fiRST_req;
 wire[31:0] PM_core;
 wire[31:0] ack_nak_core; 
 wire[31:0] fc_core; 
 wire	    fctrl_init2_f;    
 wire	    fctrl_init1_f;

/*--------------     -------------
                fsm
--------------     -------------*/

fsm fsm_u 
(

.fctrl_init1       (fctrl_init1),
.fctrl_init2       (fctrl_init2 ),
.Init1_flag        (Init1_flag ),
.first_req         (fiRST_req ),
.first_valid       (fiRST_valid ),
.sec_req           (sec_req),
.sec_valid         (sec_valid),
.buffer_dllp_data  (buffer_dllp_data),
.buffer_dllp_valid (buffer_dllp_valid),
.reg1_full         (reg1_full ),
.reg2_full         (reg2_full),
.reg3_full         (reg3_full),
.CLK   		       (CLK),
.RST               (RST),
.first_add         (fiRST_add),
.first_packet      (fiRST_packet ),
.sec_add           (sec_add ),
.sec_packet        (sec_packet),
.write_en          (write_en ),
.read_en           (read_en),
.crc_in_valid      (crc_in_valid),
.crc_data_in       (crc_data_in )

);
/*--------------     -------------
                crc
--------------     -------------*/
crc_comb crc_u

(
.crc_data_in  (crc_data_in),   
.crc_in_valid (crc_in_valid ),  
.dllp_valid   (dllp_valid ), 
.dllp          (dllp )

);
/*--------------     -------------
          frame_formatter
--------------     -------------*/

frame_formatter    frame_formatter_u
(
.fctrl_init1_f  (fctrl_init1_f ),       
.fctrl_init2_f  (fctrl_init2_f),       
.buffer_type_TX (buffer_type_TX), 
.flctrl_HDR_TX  (flctrl_HDR_TX ), 
.flctrl_data_TX (flctrl_data_TX ), 
.fc_core        (fc_core ) 
);

/*--------------     -------------
         ACK_formatter
--------------     -------------*/

formatter_ack formatter_ack_u
(
.flag_NAK        (flag_NAK),               
.ACK_NAK_seq_num (ACK_NAK_seq_num), 
.ack_nak_core    (ack_nak_core )
);
/*--------------     -------------
        priority_handler
--------------     -------------*/

priority_handler priority_handler_u
(
.flctrl_valid_TX (flctrl_valid_TX),      
.fc_core         ( fc_core),      
.ACK_DLLP_valid  (ACK_DLLP_valid),       
.ack_nak_core    (ack_nak_core),  
.PM_valid        (PM_valid),            
.PM_core         (PM_core),      
.first_valid     (fiRST_valid ), 
.first_req       (fiRST_req  ) ,       
.sec_req         (sec_req),       
.sec_valid       (sec_valid)
);

/*--------------     -------------
             fctrl_init
--------------     -------------*/
fctrl_init    fctrl_init_u
( 
.fctrl_init1  (fctrl_init1),    
.fctrl_init2  (fctrl_init2),    
.init1_flag   (Init1_flag),     
.fctrl_init1_f(fctrl_init1_f),  
.fctrl_init2_f(fctrl_init2_f)  
);
/*--------------     -------------
             register_file
--------------     -------------*/
register_file    register_file_u

(
.CLK(CLK),                
.RST(RST),              
.first_add(fiRST_add),         
.sec_add( sec_add),            
.first_packet(fiRST_packet),       
.sec_packet( sec_packet),         
.write_en( write_en),           
.read_en(read_en),
.buffer_dllp_data(buffer_dllp_data),           
.buffer_dllp_valid(buffer_dllp_valid), 
.reg1_full        (reg1_full),
.reg2_full        (reg2_full),
.reg3_full        (reg3_full)
);


/*--------------     -------------
             formatter
--------------     -------------*/
formatter   formatter_u


(
.PM_core(PM_core),
.PM_data(PM_data)

);
         
endmodule 
