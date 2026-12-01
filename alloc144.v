function [11:0] perm12;
  input [11:0] inp;
  perm12={inp[0],inp[11],inp[1],inp[10],
          inp[2],inp[9],inp[3],inp[8],
          inp[4],inp[7],inp[5],inp[6]};
endfunction 
function [3:0] find12;
  input [11:0] inp;
  reg [11:0] val;
  val=perm12(inp);
  casex(val)
    12'bxxxxxxxxxxx1: find12=0;
    12'bxxxxxxxxxx10: find12=11;
    12'bxxxxxxxxx100: find12=1;
    12'bxxxxxxxx1000: find12=10;
    12'bxxxxxxx10000: find12=2;
    12'bxxxxxx100000: find12=9;
    12'bxxxxx1000000: find12=3;
    12'bxxxx10000000: find12=8;
    12'bxxx100000000: find12=4;
    12'bxx1000000000: find12=7;
    12'bx10000000000: find12=5;
    12'b100000000000: find12=6;
    12'b0: find12=4'bz;
  endcase
