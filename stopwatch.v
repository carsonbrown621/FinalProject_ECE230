//StopWatch: Modulo-60 Counter
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state     //6-bits to represent the highest number 59
);
    localparam [5:0] MAX_COUNT = 6'd59;
    
    wire [5:0] inc; //state + en
    wire [5:0] next_state; //value going into D inputs
    
// NEXT STATE LOGIC (COMBINATIONAL)
    assign inc = state + {5'b00000, en}; //Add 1 bit enable to 6 bit state
    assign next_state = (inc == MAX_COUNT + 6'd1) ? 6'd0 : inc; //checks if inc == 60 (Y->0, N-> i++)

//State Register (6 DFF)
    genvar i;
    generate
        for (i = 0; i < 6; i = i + 1) begin : sw_ff
            dff ff (
                .d  (next_state[i]),
                .clk(clk),
                .rst(rst),
                .q  (state[i])
            );
        end
    endgenerate
endmodule