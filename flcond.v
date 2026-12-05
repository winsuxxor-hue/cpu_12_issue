function flcond;
  input [4:0] data;
  input [3:0] cond;
  case(cond)
    0: flcond=data[0];
    1: flcond=!data[0];
    2: flcond=data[3];
    3: flcond=data[3] & !data[0];
    4: flcond=!data[3];
    5: flcond=!(data[3] & !data[0]);
    6: flcond=data[4];
    7: flcond=!data[4];
    8: flcond=data[1];
    9: flcond=!data[1];
    10: flcond=!data[2];
    11: flcond=!data[2] & !data[0];
    12: flcond=data[2];
    13: flcond=!(!data[2] & !data[0]);
    14: flcond=^data[2:1];
    15: flcond=1;
    
  endcase
endfunction
