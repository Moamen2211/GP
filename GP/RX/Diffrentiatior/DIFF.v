/*
******************************************************************************
 * File Name   : Diff
 *
 * Description : This Module route Packets based on Type it 
 *
 * Duration    : 20/3/2025 
 *
 * Author      :  Moamen_Ashraf & Hammam_Farraj   
 *
 *******************************************************************************/

module Diff
 (
//// INPUTS 
    input wire              Throttel,                             
    input wire [511:0]      I_pkt,              
    input wire              I_pkt_type,            
    input wire              I_pkt_valid, 
    input wire              I_SOP,	
    input wire              I_EOP,       
    input wire [11:0]       I_pkt_Length ,    
    input wire [6:0]        I_pkt_Last_byte, 
	input wire              I_Flag_halt, 
////OUTPUTS 
    output reg [511:0]      O_Diff_TLP,                   
    output reg              O_Diff_TLP_valid ,                             
    output reg              O_Diff_TLP_SOP ,             
    output reg              O_Diff_TLP_EOP ,             
    output reg [11:0]       O_Diff_TLP_Length,          
    output reg [6:0]        O_Diff_TLP_Last_byte,
    output reg [47:0]       O_Diff_DLLP,                   
    output reg              O_Diff_DLLP_valid,
    output reg              O_Flag_halt         
);

always @(*)
 begin 
  O_Diff_TLP               =0;		
  O_Diff_TLP_valid         =0;                                                                      
  O_Diff_TLP_SOP           =0;                                                                 
  O_Diff_TLP_EOP           =0;                                                                      
  O_Diff_TLP_Length        =0;                                                                      
  O_Diff_TLP_Last_byte     =0; 
  O_Diff_DLLP              =0;     
  O_Diff_DLLP_valid        =0;
  O_Flag_halt              =0;                                          
      if(!Throttel)
        begin 
         if(I_pkt_type)      // output TO TLP_HANDLER 
           begin 
             O_Diff_TLP               =I_pkt;        			
             O_Diff_TLP_valid         =I_pkt_valid;                                                                          
             O_Diff_TLP_SOP           =I_SOP;                                                                           
             O_Diff_TLP_EOP           =I_EOP;                                                                                
             O_Diff_TLP_Length        =I_pkt_Length;                                                                         
             O_Diff_TLP_Last_byte     =I_pkt_Last_byte;	
             O_Flag_halt              =I_Flag_halt;			 
           end 
		     else                // output TO DLLP_HANDLER
		        begin
             O_Diff_DLLP              =I_pkt[47:0];        		
             O_Diff_DLLP_valid        =I_pkt_valid;	      
            end 
		     end 
      else
       begin
	      O_Diff_TLP              =0 ;         
          O_Diff_TLP_valid        =0 ;
          O_Diff_TLP_SOP          =0 ;
          O_Diff_TLP_EOP          =0 ;
          O_Diff_TLP_Length       =0 ;
          O_Diff_TLP_Last_byte    =0 ;
          O_Diff_DLLP             =0 ;
          O_Diff_DLLP_valid       =0 ;
		  O_Flag_halt             =0; 
       end
    end 
	
endmodule



