
/*
******************************************************************************
 * File Name   : TOP_DESIGN_ARBITER 
 *
 * Duration    : 4/4/2025 
 *
 * Author      : Moamen_Ashaf & Hammam_Farraj     
 *
 *******************************************************************************/

module TOP_DESIGN_ARBITER 
/*-------  -------

    INPUTS&OUTPUTS

---------  -------*/
(
// INPUTS
input wire          CLK,
input wire          RST,
input wire          Throttel,
input wire [511:0]  Tlp,
input wire          Tlp_valid_LCRC,
input wire          Tlp_SOP,
input wire          Tlp_EOP_LCRC,
input wire [11:0]   Tlp_Length_Pkt,
input wire [6:0]    Tlp_Last_Byte,
input wire          Req_to_retry,
input wire          Tlp_Retry_buffer_Valid,
input wire [511:0]  Tlp_retry_buffer,
input wire          Tlp_retry_buffer_SOP,
input wire          Tlp_retry_buffer_EOP,
input wire [6:0]    Tlp_retry_buffer_Last_byte,
input wire [11:0]   Tlp_retry_buffer_Length,
input wire [47:0]   Dllp, 
input wire          Dllp_Valid,
//OUTPUTS
output wire         Tlp_retry_buffer_en,
output wire [511:0] O_TX_phy_pkt,
output wire         O_TX_phy_pkt_valid,
output wire         O_TX_phy_pkt_type,
output wire         O_TX_SOP,
output wire         O_TX_EOP,
output wire [6:0]   O_TX_phy_pkt_Last_byte,
output wire [11:0]  O_TX_phy_pkt_Length,
output wire [2:0]   Halt_From_Arbiter_Num_Cycles

);

/*-------  -------

  INTRNEL SIGNALS 

---------  -------*/


wire        Valid_Data_IN_Reg;
wire [47:0] DLLP_Arb_regfile;
wire        Arb_regfile_write_en;
wire        Arb_regfile_read_en;
wire [1:0]  Arb_selection;
wire        packet_type;
wire        DLLP_SOP;
wire        DLLP_EOP;

/*-------  -------

Arbiter_Reg_File 

---------  -------*/
Arbiter_Reg_File  Arbiter_Reg_File_u

(
.CLK(CLK),         
.RST(RST),
.Arb_regfile_write_en(Arb_regfile_write_en),
.Arb_regfile_read_en(Arb_regfile_read_en),
.Dllp(Dllp),
.DLLP_Arb_regfile(DLLP_Arb_regfile),
.Halt_From_Arbiter_Num_Cycles(Halt_From_Arbiter_Num_Cycles),
.Valid_Data_IN_Reg(Valid_Data_IN_Reg)
);

/*-------  -------

    FSM_Arbiter

---------  -------*/

FSM_Arbiter FSM_Arbiter_u

(

.CLK(CLK),
.RST(RST),
.TLP_Valid_LCRC(Tlp_valid_LCRC),
.TLP_EOP_LCRC(Tlp_EOP_LCRC),
.TLP_Retry_buffer_Valid(Tlp_Retry_buffer_Valid),
.Dllp_Valid(Dllp_Valid),
.Req_to_retry(Req_to_retry),
.Valid_Data_IN_Reg(Valid_Data_IN_Reg),
.Throttel(Throttel),
.TLP_retry_buffer_en(Tlp_retry_buffer_en),
.Arb_regfile_write_en(Arb_regfile_write_en),
.Arb_regfile_read_en(Arb_regfile_read_en),
.Arb_selection(Arb_selection),
.packet_type(packet_type),
.DLLP_SOP(DLLP_SOP),
.DLLP_EOP(DLLP_EOP)
 
);


/*-------  -------

   Arbiter_MUX 

---------  -------*/

Arbiter_MUX   Arbiter_MUX_u

(
.CLK(CLK),
.RST(RST),
.TLP(Tlp),
.TLP_Valid_LCRC(Tlp_valid_LCRC),	
.TLP_Length_Pkt(Tlp_Length_Pkt),
.TLP_SOP(Tlp_SOP),         
.Tlp_EOP_LCRC(Tlp_EOP_LCRC),
.TLP_Last_Byte(Tlp_Last_Byte), 
.Tlp_retry_buffer(Tlp_retry_buffer),
.Tlp_retry_buffer_SOP(Tlp_retry_buffer_SOP),
.Tlp_retry_buffer_EOP(Tlp_retry_buffer_EOP),       
.Tlp_Retry_buffer_Valid(Tlp_Retry_buffer_Valid),
.Tlp_retry_buffer_Last_byte(Tlp_retry_buffer_Last_byte),
.TLP_retry_buffer_Length(Tlp_retry_buffer_Length), 
.DLLP(Dllp),
.Dllp_Valid(Dllp_Valid),
.DLLP_SOP(DLLP_SOP),
.DLLP_EOP(DLLP_EOP),       
.packet_type(packet_type),
.Arb_selection(Arb_selection),
.DLLP_Arb_regfile(DLLP_Arb_regfile),
.Throttel(Throttel),
.O_TX_phy_pkt(O_TX_phy_pkt),
.O_TX_phy_pkt_valid(O_TX_phy_pkt_valid),
.O_TX_phy_pkt_type(O_TX_phy_pkt_type),
.O_TX_SOP(O_TX_SOP),
.O_TX_EOP(O_TX_EOP),
.O_TX_phy_pkt_Last_byte(O_TX_phy_pkt_Last_byte),
.O_TX_phy_pkt_Length(O_TX_phy_pkt_Length)
);

endmodule 





