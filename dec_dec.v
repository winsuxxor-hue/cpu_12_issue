//load count restricted to 6; if more, pause the instruction queue and insert less
//also up to 2 indirect branches or one indirect and two conditional/unconditional or four conditional/unconditional
//or pause instruction queue in which case misprediction would have a very heavy penalty on the subsequent extra branches

task dec_dec;
input [42:0] instr;
input en;
input syscall_thunk;
input [3:0] storecount;
reg [1:0] cls;
reg [3:0][5:0] rehhs;
//reg flipped;
reg [3:0] cond;
reg [2:0] flg;
reg [4:0] opc;
reg [8:0] opmem;
reg [1:0] cls_lsu;
reg [3:0][11:0] ra;
reg [3:0][6:0] rax;
reg [8:0] ruse;
reg domm;
reg signed [22:0] imm18;
reg signed [17:0] imm17;
integer f,a;
begin
  opmem=128;
  cls=instr[42:41];
  rehhs[2:0]=instr[17:0];
  //flipped=instr[12];
  cond=cls==0 ? 4'hf : 
  instr[21:18];
  {dom,flg}=instr[25:22];
  opc=instr[40:36];
  memcmov=0;
  cls_lsu=instr[39:38];
  immff=0;
  imm=0;
  if (cls_lsu==1 && cls==1) begin
    if (instr[35]) begin
      case(instr[34:33])
        0: begin
          imm=instr[32:0];
          if (syscall_thunk) imm={CORE[6],~CORE[6],5'h23,8'h0,8'hff,CORE[6:0],36'b0};
          rehhs[0]=15;
          ruse=8;
          opc=15;
        end
        1,2: begin
          imm=IP+instr[32:0]*4;
          if (instr[33]) begin
            rehhs[0]=4;
            if (imm[5:2]==15) begin
              thunk=instr[5:0];
              imm=43'h7f000000000+instr[32:6]*4;
            end
          end
          ruse=8*instr[33];
        end
        3: begin
          imm=IP+instr[32:6]*4;
          cond=instr[3:0];
          flg=instr[5:4];
          ruse=32;
        end
      endcase
    end else begin
      case(instr[34:33])
        0: begin
          if (rehhs[2][0]) begin
            immff=1;
            imm=instr[32:23]*4+IP*rehhs[2][1];
            alret=rehhs[2][3:2];
          end else begin
            immff=0;
            imm=instr[32:23];
            alret=rehhs[2][3:2];
            opc=2+rehhs[2][1];
          end
        end
        1: begin
          imm=IP+instr[29:15]*4;
          if (instr[32]) rehhs[0]=4;
          ruse=8*instr[32];
          opc=9;
          popstk=instr[31];
          swpstk=instr[30];
          cond=15;
          if (|instr[31:30] && imm[5:2]==15) begin
            thunk=0;
          end
        end
        2: if (!rehhs[2][0]) begin
            immff=0;
            imm=instr[32:23];
            alret=rehhs[2][3:2];
            opc=8+rehhs[2][1];
          end
          else begin
            opc=12;
            imm=[32:10];
            cond=15;
            ruse=43;
          end
        3: begin
          imm={instr[32:1],{32{instr[0]}}};
          rehhs[0]=14;
          ruse=8;
          opc=15;
        end
      endcase
    end
  end else if (cls==0) begin
    imm18={cond,flg,rehhs[1],instr[35:26]};
    has_alu=opc[0];
   // flipped=0;
    if (has_alu && vecinit) imm=imm18*((phy/(4*thinass+4*~lardass))&{6'b111111,!(opc[2:1]==2 && imm18[2])});
    else if (has_alu && vecmode) imm=imm18*(512/(4*thinass+4*~lardass));
    else imm=imm18;
    postinc=has_alu && ~vecmode;
    opmem={1'b0,has_alu,postinc,1'b1,opc};
    ruse=74;
    opc=1;
    if (cls_lsu==2 && !instr[40] && instr
        [37]) begin
        opc=8;
        ruse=78;
        opmem[3:2]=1;
    end
  end else if (cls==1) begin
    imm17={rehhs[0],instr[35:26]};
    has_alu=opc[4];
   // flipped=0;
    if (has_alu && vecinit) imm=imm17*((phy/(4*thinass+4*~lardass))&{6'b111111,!(opc[2:1]==2 && imm18[2])});
    else if (has_alu && vecmode) imm=imm17*(512/(4*thinass+4*~lardass));
    else imm=imm17;
    postinc=has_alu && ~vecmode;
    ruse=54;
    opmem={1'b1,has_alu,postinc,1'b1, opc};
  end else if (cls==2 && !instr[35]) begin
    imm={rehhs[2],instr[34:26]};
    opc[0]=0;
    ruse=47+64*&opc[4:3];
  end else if (cls==3 || instr[35]) begin
    imm={rehhs[2],instr[35:26]};
    if (opc[0]]) begin
      imm={rehhs[1],imm[14:0]}<<12;
      rehhs[1]=rehhs[0];
    end
    if (cls!=3) begin
      imm={17'h7fff,rehhs[1],rehhs[2],instr[34:26],12'b0};
      rehhs[1]=rehhs[0];
      if (!instr[39:38])
        imm={rehhs[2],instr[34:23],18'b0};
    end
    opc=opc|1;
    ruse=43+64*&opc[4:3];
  end 
  
  for(a==0;a<4;a=a+1) begin
    rax[a]=rttr[{dom,rehhs[a]}];
    if (rax[a]==0) rax[a]==thunk;
    //ra[a]=rttr2[{rehhs[a]}];
    for(f=0;f<12;f=f+1) if (rax[a]==
                          rtx[phy][f] &&
                            wrt[phy][f] &&
                            f<huel[fu])
      ra[a]=alloc[f];
    eng_ra[fu][a]=ra[a];
  end
  if (en)
  eng_free[alloc[fu][7:4]][alloc[fu][3:0]]
    <=ruse;
  if (en && ruse[3]) begin
    rttr[{dom,rehhs[0]}]<=alloc[fu];
  end
  if (en)
    foo[f][alloc[7:4]][alloc[3:0]]<=0;
  if (en)
    eng_opc[f][alloc[7:4]][alloc[3:0]]<= 
    opc;
  if (en)
    eng_opmem[f][alloc[7:4]][alloc[3:0]]<=
    opmem;
  if (en)
    eng_alret[f][alloc[7:4]][alloc[3:0]]<=
    alret;
  if (en)
    eng_imm[f][alloc[7:4]][alloc[3:0]]<=
    syscall_thunk && (cls_lsu==1 && cls==1) &&
    instr[34:32]==4 ? imm : {2'b0,imm[63:0]};
  if (en)
    eng_cond[f][alloc[7:4]][allo[3:0]]<=
    cond[3:0];
  if (en) ldiins+<=1;
  if (vecmode) begin
    if (en) stiins+<=(storecount+1)>>1;
    if (hascloop && en) stiins<=ldiins+1;
  end else
    stiins+<=1;
  
end
endtask
