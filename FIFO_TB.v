`timescale 1ns/1ps
module tb;
    reg clk = 0, rst = 1, wr = 0, rd = 0;
    reg [7:0] din = 0;
    wire [7:0] fq, sq;
    wire ff, fe, sf, se;
    integer i, errors = 0;

    fifo f (.clk(clk), .rst(rst), .wr(wr), .rd(rd), .din(din), .dout(fq), .full(ff), .empty(fe));
  
   initial begin
     clk = 0;
   end
    always #5 clk = ~clk;

    initial begin
      rst = 1;
      #10
      rst = 0;
      din = 23;
      wr = 1;
      #10
      din = 15;
      #10
      din = 14;
      #10
      din = 17;
      #10
      din = 10;
      #10
      din = 12;
      #10
      din = 8;
      #10
      din = 7;
      #10
      wr = 0;
      rd = 1;
      #50
      $finish;
      
        
    end
  initial begin
    $monitor("wr = %d,rd = %d,din = %d,dout = %d, full = %d, empty =%d",wr,rd,din,fq,ff,fe);
  end
endmodule
