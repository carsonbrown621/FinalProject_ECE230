//StopWatch: Modulo-60 Counter
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state      //6-bits to represent the highest number 59
);
    
    wire [5:0] b_in;        //second adder input: 00000 followed by en
    wire [6:0] carry;       //carry between full adders
    wire [5:0] inc;         // adder output (state + en)
    wire    at_59;          // 1 when state = 59 (111011)
    wire [5:0] next_state;  //value into D inputs
    

    assign b_in = {5'b00000, en};   //zero extend en to 6 bits
    assign carry[0] = 1'b0;         //no carry into first adder


    // Builds 6 full adders, one for each bit of the count
    // Computes inc = state + en
    // en = 1 -> adds 1
    // en = 0 -> adds 0        **Each adder's carry out feeds next adder's carry in**
    genvar i;
    generate
        for (i = 0; i < 6; i = i + 1) begin : sw_adder
            full_adder fa (
                .a  (state[i]),
                .b  (b_in[i]),
                .cin(carry[i]),
                .sum(inc[i]),
                .cout(carry[i+1])
            );
        end
    endgenerate
    
    // 59 = 1 1 1 0 1 1, so AND bits 5,4,3,1,0 with bit 2 inverse
    assign at_59 = state[5] & state[4] & state[3] & ~state[2] & state[1] & state[0];
    
    //Mux wrap around
    assign next_state = (en & at_59) ? 6'b000000 : inc;
    
    //State Register (6 DFF, one created for each bit)
    generate
        for (i = 0; i < 6; i = i + 1) begin : sw_ff
            dff ff(
                .d  (next_state[i]),
                .clk(clk),
                .rst(rst),
                .q  (state[i])
            );
        end
    endgenerate
endmodule