function flcond;
  input [4:0] data;
  input [2:0] cond;
  case(cond)
    0: flcond=data[0];
    1: flcond=!data[0];
    2: flcond=data[3];
    3: flcond=data[3] & !data[0];
    4: flcond=data[2] | data[0];
    5: flcond=data[2];
    6: flcond=!data[1];
    7: flcond=1;
    
  endcase
endfunction
