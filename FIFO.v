module fifo #(parameter WIDTH = 8, ADDR = 3)( 
    input  wire clk, rst, wr, rd,input  wire [WIDTH-1:0] din,
    output reg  [WIDTH-1:0] dout,  output wire full, empty);
  
    reg [WIDTH-1:0] mem [0:(1<<ADDR)-1];
    reg [ADDR:0]    wptr, rptr;          
    assign empty = (wptr == rptr);
    assign full  = (wptr == {~rptr[ADDR], rptr[ADDR-1:0]});

    always @(posedge clk) begin
        if (rst) begin
            wptr <= 0; rptr <= 0; dout <= 0;
        end else begin
            if (wr && !full) begin
                mem[wptr[ADDR-1:0]] <= din;
                wptr <= wptr + 1;
            end
            if (rd && !empty) begin
                dout <= mem[rptr[ADDR-1:0]];
                rptr <= rptr + 1;
            end
        end
    end
endmodule

