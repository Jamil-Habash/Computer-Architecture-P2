//Immediate extender module
module imm_extender (ext,imm_in,imm_out);
  	input [13:0] imm_in;
    input ext;
  	output reg [31:0] imm_out;

    always @(*) begin
      if (!ext) 
        imm_out = {18'b0, imm_in}; //Zero extension 
        else
          imm_out = {{18{imm_in[13]}}, imm_in}; //sign extension
    end

endmodule

//Instruction splitter module
module Split(
  input [31:0] Inst,
  output reg [5:0] OPCode,
  output reg [3:0] Rd, Rs, Rt,
  output reg [13:0] Imm
);
  always @(*) begin
    OPCode = Inst[31:26]; //Opcode 6-bit
    Rd     = Inst[25:22]; //Rd(Destination register) 4-bit
    Rs     = Inst[21:18]; //Rs(First source register) 4-bit
    Rt     = Inst[17:14]; //Rt(Second source register) 4-bit
    Imm    = Inst[13:0]; //Immediate 14-bit
  end
endmodule

//Comparator module for branch
module Comparator32Bit (src,zeroF,negF);
  input [31:0]src;
  output reg zeroF,negF;
  always @(*)begin
    if (src == 0)begin
      zeroF=1;negF=0; //Rs = 0
    end
    else if ($signed(src) < 0)begin
      zeroF=0;negF=1; // Rs < 0 ==> Rs is negative
    end
    else begin
      zeroF=0;negF=0; //Rs > 0 ==> Rs is positive
    end
  end
endmodule

