module dff (
    input      d,
    input      clk,
    input      rst,
    output reg q
);

    // Start at 0 in simulation so waveforms never show X
    initial begin
        q <= 1'b0;
    end

    // Asynchronous reset: clears q immediately when rst goes high
    always @(posedge clk, posedge rst) begin
        if (rst)
            q <= 1'b0;   // reset
        else
            q <= d;      // normal D flip-flop
    end

endmodule