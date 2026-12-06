task fpu;
  input [65:0] a;
  input [65:0] b;
  input [65:0] c;
  input noadd;
  input nomul;
  input negmul;
  input negadd;
  input [2:0] rmode;
  reg signed [108+55:0] prod[4:0];
  reg signed [54:0] as,bs;
  reg [54:0] au,bu;
  as=!nomul &!noadd ? {2'b11,a[53:0]} :
    'z;
  bs=!nomul &!noadd ? {2'b1,b[53:0]} :
    'z;
  au=!nomul ? {2'b1,a[53:0]} :
    'z;
  bu=!nomul ? {2'b1,b[53:0]} :
    'z;
  
  if ((expadd-expmul)>54) shf=0;
  else shf=expmul-expadd+55;
  aaddend[0]={1'b1,c[53:0],109'b0}>>shf;
  aaddend[1]=~aaddend[0];
  prod[0]=as*bs+rlow+aadend[0];
  prod[1]=as*bs+rnhi+aaddend[0];
  prod[2]=au*bu+rlow+aadend[0];
  prod[3]=au*bu+rnhi+aadend[0];
  prod[4]=(nomul?{1'b1,b[53:0],54'b0}+rnhi:
           'z)+aaddend[0];
  prod[5]=~(nomul?{1'b1,b[53:0],54'b0}+rnhi:
           'z)+aaddend[0];
  prod[6]=au*bu+rlow+aadend[1];
  prod[7]=au*bu+rnhi+aadend[1];
  prod[8]=(nomul?{1'b1,b[53:0],54'b0}+rnhi:
           'z)+aaddend[1];
endtask
