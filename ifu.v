task vrfy_rate_cnt;
  input [11:0] loads;
  input [11:0] mulfpu;
  integer ldcnt;
  
  ldcnt+=cnt12(loads);
  if (ldcnt>6) ldcnt-=6;
  else ldcnt=0;
  if (ldcnt>1023) dostall<=1;
  ifu_error=cnt12(mulfpu)>8;
endtask

task ifu;
  input retIP;
  input retEn;
  reg ifu_stall;
  reg [65:0] IP;
endtask
