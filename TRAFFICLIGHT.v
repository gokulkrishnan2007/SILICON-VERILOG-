module traffic_light #(
    parameter GREEN_TIME  = 10,
    parameter YELLOW_TIME = 3,
    parameter ALLRED_TIME = 1      // all times in ticks, each >= 1
)(
    input  wire       clk,
    input  wire       rst,         // synchronous, active high
    input  wire       tick,        // one-clock pulse per time unit
    output reg  [2:0] ns_light,
    output reg  [2:0] ew_light
);
    localparam S_NS_G = 3'd0, S_NS_Y = 3'd1, S_AR1 = 3'd2,
               S_EW_G = 3'd3, S_EW_Y = 3'd4, S_AR2 = 3'd5;
    localparam RED = 3'b100, YEL = 3'b010, GRN = 3'b001;

    reg [2:0]  state, next_state;
    reg [31:0] count, limit;

    // Duration of the present state
    always @(*) begin
        case (state)
            S_NS_G, S_EW_G: limit = GREEN_TIME;
            S_NS_Y, S_EW_Y: limit = YELLOW_TIME;
            default:        limit = ALLRED_TIME;
        endcase
    end

    // Next-state logic
    always @(*) begin
        case (state)
            S_NS_G:  next_state = S_NS_Y;
            S_NS_Y:  next_state = S_AR1;
            S_AR1:   next_state = S_EW_G;
            S_EW_G:  next_state = S_EW_Y;
            S_EW_Y:  next_state = S_AR2;
            S_AR2:   next_state = S_NS_G;
            default: next_state = S_AR2;
        endcase
    end

    // State register and timer
    always @(posedge clk) begin
        if (rst) begin
            state <= S_AR2;        // start safe: all red
            count <= 0;
        end else if (tick) begin
            if (count >= limit - 1) begin
                state <= next_state;
                count <= 0;
            end else
                count <= count + 1;
        end
    end

    // Output logic (depends on state only)
    always @(*) begin
        ns_light = RED;
        ew_light = RED;
        case (state)
            S_NS_G: ns_light = GRN;
            S_NS_Y: ns_light = YEL;
            S_EW_G: ew_light = GRN;
            S_EW_Y: ew_light = YEL;
            default: ;
        endcase
    end
endmodule
