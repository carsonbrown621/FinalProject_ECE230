//Timer: Mod-60 downcounter with synchronous load
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state     //6-bits to represent the highest number 59
);

    wire [5:0] dec;
    wire at_zero;
    wire [5:0] run_or_hold;
    wire [5:0] next_state;
    
    //--Decrement bit toggle patterns--
    assign dec[0] = ~state[0];                      //LSB will toggle every count
    assign dec[1] = state[1] ^ ~state[0];           //toggles when bit 0 = 0
    assign dec[2] = state[2] ^ ~(|state[1:0]);      //toggles when bits 1:0 = 0
    assign dec[3] = state[3] ^ ~(|state[2:0]);      //toggles when bits 2:0 = 0
    assign dec[4] = state[4] ^ ~(|state[3:0]);      //toggles when bits 3:0 = 0
    assign dec[5] = state[5] ^ ~(|state[4:0]);      //toggles when bits 4:0 = 0

    assign at_zero = ~(|state);
    
    //InnerMux
    assign run_or_hold = (en && !at_zero) ? dec : state;
    
    //OuterMux
    assign next_state = load ? load_value : run_or_hold;
    
    //state register (6 DFFs)
    genvar i;
    generate
        for (i = 0; i < 6; i = i + 1) begin : tm_ff
            dff ff (
            .d  (next_state[i]),
            .clk(clk),
            .rst(rst),
            .q  (state[i])
         );
        end
     endgenerate
endmodule