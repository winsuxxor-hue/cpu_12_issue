task alu;
  input [65:0] dataA_add;
  input [65:0] dataA_sub;
  input [65:0] dataA_logcmov;
  input [65:0] dataA_shf;
  input real dataA_real;
  input [65:0] dataB_add;
  input [65:0] dataB_sub;
  input [65:0] dataB_logcmov;
  input [65:0] dataB_shf;
  input real dataB_real;
  input [65:0] dataC;
  input [5:0] flgC;
  input true;
  input [4:0] opcode;
  input postinc;
  reg true2;
  reg [65:0] els;
  shortreal [1:0] da,db;
  case(flgC[5:4])
    0: els={1'b1,65'd0};
    1: els={1'b1,65'd1};
    3: els={1'b0,-65'd1};
    2: els=dataC;
  endcase
  true2=true;
  {da[phy[0]]}=dataA_uns[31:0];
  {db[phy[0]]}=dataB_uns[31:0];
  case(opcode[4:3])
    0: begin
      case(opcode[2:1])
        0: res={dataA_add[63],dataA_add
                [63:0]}+{dataB_add[63],
                         dataB_add[63:0]};
        1: begin
          res={dataA_add[63],dataA_add
                [63:0]}+{dataB_add[63],
                         dataB_add[63:0]}
                         +true;
          true2=0;
        end
        2: res=-{dataA_sub[63],dataA_sub
                 [63:0]}+{dataB_sub[63],
                         dataB_sub[63:0]};
        3:begin
          res=-{dataA_sub[63],dataA_sub
                [63:0]}+{dataB_sub[63],
                         dataB_sub[63:0]}
                         -!true;
          true2=0;
        end
      endcase
    end
    2: begin
      case(opcode[2:1])
        0: resl=~opcode[0] ? (passimm[0] 
                    
                              ? dataB_logcmov : passimm[1] ?
                              {dataB_logcmov[65:32],
                               dataA_logcmov[31:0]} :
                              |dataB_logcmov[63:32] &
                              |dataA_logcmov[31:0]);
                             
        1: resl=~opcode[0] ? dataA_ipx[loopstop[8:2]*4/(4*thinass+4*~lardass)] :
          dataA_ipx[phy[8:0]/(4*thinass+4*~lardass)-dataB_logcmov[4:0]*4/(4*thinass)];
        2: resl=opcode[0] | !pasimm[0] ?
          dataA_logcmov|dataB_logcmov :
        {2'b1,5'd8,dataA[12:5]+pasimm[17:9],
         dataA[12:5]+pasimm[7:0],dataA[42:5]+
         pasimm[22:9],5'd0};
        3: resl=dataA_logcmov&dataB_logcmov;
      endcase
    end
    1: case(opcode[2:1])
      3: resl=dataA_logcmov^dataB_logcmov;
      0: resshf=((dataA_shf&{{12{~passimm[7]}},52'hfffffffffffff}|{12'b1,52'b0})<<(passimm[7] ? 
                                                                                   dataB_shf[56:53]:dataB_shf[5:0]))|
      {{66{passimm[6]}}&dataB_shf};
      1: resshf=(dataA_shf>>>dataB_shf[5:0])|{{66{passimm[6]}}&dataB_shf};
      2: resshf=(dataA_shf>>dataB_shf[5:0])|{{66{passimm[6]}}&dataB_shf};
    endcase
    3: case(opcode[2:1])
      0: resm=dataA_sgn[31:0]*dataB_sgn[31:0];
      1: resm=dataA_uns[31:0]*dataB_uns[31:0];
      2: resm=dataA_sgn*dataB_sgn;
      3: begin
        if (passimm[0])
          resm=dataA_uns*dataB_uns>>64;
        else 
          resm=passimm[2] ? dataA_sgn/real'(1<<passimm[6:3])
          : passimm[4] ? passimm[3] ? dataA_ipx[loopstop/(4*thinass+4*~lardass)] : passimm[5] ? 
          dataA_ipx[phy[8:0]/(4*thinass+4*~lardass)-(passimm[12:6]&{{2{lardass}},{2{~thinass}},5'h1f})] :
        {
          /* pasimm[8:6]==(to zero,to nearest sans ulp,+1,-1,+.5,-.5, to nearest) */
          pasimm[1] ?
          dataA_real * dataB_real :
          passimm[3] ?
          dataA_real + dataB_real :
         dataA_real - dataB_real} :
        {32'b0,pasimm[1] ?
         da[phy[0]] * db[phy[0]] :
          passimm[3] ?
          da[phy[0]] + db[phy[0]] :
         da[phy[0]] - db[phy[0]]};
      end
    endcase
  endcase
  if ((opcode[4:3]==1 || opcode[4:3]==2 &&
       opcode[2:1]==3) && true2)
    res=resl;
  else if (opcode[4:3]==2)
    res=resshf;
  `ifdef static_logic
  else if (opcode[4:1]==31 && pasimm[4] & ~passimm[2])
    res=resm;
  `endif
  if (~true2) res=els;
  c32=dataA_sub[32]^dataB_sub[32]^res[32];
  sx32=dataA_sub[31]^dataB_sub[31]^c32;
  if (op[4:0]==4 && pasimm[1])
    resflg={1'b0,c32,s32,res[31],|res[31:0],
          ^res[7:0]};
  else resflg={bnd(dataA_logcmov,dataB_logcmov,
              res),res[65:63],|res[63:0],
          ^res[7:0]};
  if (~true2) resflg=flgC;
  
  resm2<=resm;
  resm3<=resm2;
  resmul={1'b0,resm3[63],resm3[63:0]};
  quench_stall|<=res!=res || resmul!=resmul;
  resaddr=postinc ? dataA_sub[42:0] : res[42:0];
endtask
  
