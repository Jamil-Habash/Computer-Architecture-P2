//Forwarding module
module forwarding(R,Rd_Ex,Rd_Mem,Rd_WB,WE_Ex,WE_Mem,WE_WB,forward);
  input [3:0] R,Rd_Ex,Rd_Mem,Rd_WB;
  input WE_Ex,WE_Mem,WE_WB;
  output reg [1:0] forward;
  
  always @(*) begin
    if (WE_Ex && R == Rd_Ex)
      forward = 2'b01; //Forward from Execution 
    else if (WE_Mem && R == Rd_Mem)
      forward = 2'b10; //Forward from Memory
    else if (WE_WB && R == Rd_WB)
      forward = 2'b11; //Forward from WriteBack
    else
      forward = 2'b00; //No Forwarding
  end
endmodule

//Stall module
module stall(MemR_Ex,forward_A,forward_B,WBData,stall);
  input MemR_Ex;
  input [1:0] forward_A,forward_B,WBData;
  output reg stall;
  
  initial stall = 1'b0;
  always @(*) begin
    if (MemR_Ex && (forward_A == 1 || forward_B == 1))
      stall = 1; //Stall after load if data dependent
    else if(WBData==2 && (forward_A == 1 || forward_B == 1))
      stall = 1; //Stall for CLL instruction
    else
       stall = 0; //No Stall
  end
endmodule

//Kill module
module kill(opcode,ZF,NF,kill);
  input [5:0] opcode;
  input ZF,NF;
  output reg kill;
  
  initial kill = 1'b0;
  always @(*) begin
    if (opcode == 6'd10 && ZF) 
      kill = 1; //Kill if BZ is taken
    else if (opcode == 6'd11 && !NF && !ZF) 
      kill = 1; //Kill if BGZ is taken
    else if (opcode == 6'd12 && NF && !ZF) 
      kill = 1; //Kill if BLZ is taken
    else if (opcode == 6'd13 ||opcode == 6'd14 || opcode == 6'd15) 
      kill = 1; //Kill if JR or J or CLL
    else
      kill = 0; //No kill
    end
endmodule