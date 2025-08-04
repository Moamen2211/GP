 
 /******************************************************************************
 * File Name   : Control_Unite
 *
 * Description : This Module Control DLL
 *
 * Duration    : 15/6/2025
 *
 * Author      : Moamen_Ashraf & Hammam_Farraj   
 *
 *******************************************************************************/


module Control_Unite

(

 // INPUTS 
 input wire CLK,
 input wire RST,
 input wire Phy_Link_UP,
 input wire i_FC_inti1_flag,
 input wire i_FC_inti2_flag,

 // OUTPUTS  
 output reg fctrl_init1,
 output reg fctrl_init2,
 output reg Init1_flag,
 
 output reg EN_TL

);



// Gray encoded states
typedef enum bit [1:0] {
          UN_ACTIVE  = 2'b00,  // Gray Code 0
          FC_INIL_1  = 2'b01,  // Gray Code 1
          FC_INIL_2  = 2'b11,  // Gray Code 3
          ACTIVE     = 2'b10   // Gray Code 2


} state_e ;

  state_e Current_state, Next_state ;

// State_Transition
always @ (posedge CLK , negedge RST)
	begin
		if (!RST)
			begin
			 Current_state <= UN_ACTIVE;
			end
		else
			begin
			 Current_state <= Next_state;
			end			 
	end

// Next_State_Logic
always @ (*)
	begin

	case (Current_state)
	
	UN_ACTIVE : begin
					if(Phy_Link_UP)
						begin
							Next_state = FC_INIL_1;
						end
					else if (i_FC_inti1_flag)	
						begin
							Next_state = FC_INIL_2;
						end
					else if (i_FC_inti2_flag)	
						begin
							Next_state = ACTIVE;
						end
					else 	
						begin
							Next_state = UN_ACTIVE;
						end
	
				end

	FC_INIL_1 : begin
					if(i_FC_inti1_flag)
						begin
							Next_state = FC_INIL_2;
						end
					else	
						begin
							Next_state = FC_INIL_1;
						end
				end

	FC_INIL_2 : begin
					if(i_FC_inti2_flag)
						begin
							Next_state = ACTIVE;
						end
					else	
						begin
							Next_state = FC_INIL_2;
						end
				end

	ACTIVE : begin
					if(!Phy_Link_UP)
						begin
							Next_state = UN_ACTIVE;
						end
					else	
						begin
							Next_state = ACTIVE;
						end
				end

	default : begin
				Next_state = UN_ACTIVE;
			  end
  endcase
 end


// Output_Logic
always @ (*)
	begin
	
		fctrl_init1  = 1'b0;
        fctrl_init2  = 1'b0;
        Init1_flag   = 1'b0;
	    EN_TL        = 1'b0;
		
	case (Current_state)	

	UN_ACTIVE : begin
					if(Phy_Link_UP)
						begin
							fctrl_init1  = 1'b1;
							Init1_flag   = 1'b1;				
						end
					else if (i_FC_inti2_flag)	
						begin
							fctrl_init2  = 1'b1;
							Init1_flag   = 1'b1;
							
						end
					else if (i_FC_inti1_flag)	
						begin
							EN_TL  = 1'b1;
						end
					else 	
						begin
						
							fctrl_init1  = 1'b0;
							fctrl_init2  = 1'b0;
							Init1_flag   = 1'b0;
							EN_TL        = 1'b0;	
							
						end
	
				end

	FC_INIL_1 : begin
					if(i_FC_inti1_flag)
						begin
							fctrl_init2  = 1'b1;
							Init1_flag   = 1'b1;
						end
					else	
						begin
							fctrl_init2  = 1'b0;
							Init1_flag   = 1'b0;
						end
				end

	FC_INIL_2 : begin
					if(i_FC_inti2_flag)
						begin
							EN_TL  = 1'b1;
						end
					else	
						begin
							EN_TL  = 1'b0;
						end
				end

	ACTIVE : begin
					if(!Phy_Link_UP)
						begin
							fctrl_init1  = 1'b0;
							fctrl_init2  = 1'b0;
							Init1_flag   = 1'b0;
							EN_TL        = 1'b0;	
						end
					else	
						begin
							EN_TL          = 1'b1;
						end
				end

	default : begin
				fctrl_init1  = 1'b0;
				fctrl_init2  = 1'b0;
				Init1_flag   = 1'b0;
				EN_TL        = 1'b0;
			  end
  endcase
 end	
	
	
		
endmodule	
		

