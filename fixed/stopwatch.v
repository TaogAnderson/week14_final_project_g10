//StopWatch: Modulo-60 up-counter (0 -> 59 -> 0) with enable and asynchronous reset
module stopwatch(
    input clk,
    input rst,             //Asynchronous reset to 0
    input en,              //1 = count, 0 = pause (hold current state)
    output [5:0] state     //6-bits to represent the highest number 59
);

    //sum = state + en
    //  en = 1 -> sum = state + 1 (counter runs)
    //  en = 0 -> sum = state + 0 (counter pauses / holds its state)
    wire [5:0] sum;
    wire c0, c1, c2, c3, c4;

    full_adder fa0(.A(state[0]), .B(en),   .Cin(1'b0), .Y(sum[0]), .Cout(c0));
    full_adder fa1(.A(state[1]), .B(1'b0), .Cin(c0),   .Y(sum[1]), .Cout(c1));
    full_adder fa2(.A(state[2]), .B(1'b0), .Cin(c1),   .Y(sum[2]), .Cout(c2));
    full_adder fa3(.A(state[3]), .B(1'b0), .Cin(c2),   .Y(sum[3]), .Cout(c3));
    full_adder fa4(.A(state[4]), .B(1'b0), .Cin(c3),   .Y(sum[4]), .Cout(c4));
    full_adder fa5(.A(state[5]), .B(1'b0), .Cin(c4),   .Y(sum[5]), .Cout());

    //at_59 = 1 when state == 59 (binary 111011)
    wire at_59;
    assign at_59 = state[0] & state[1] & ~state[2] & state[3] & state[4] & state[5];

    //Next state: if running and currently at 59, wrap to 0 on the next clock edge.
    //Otherwise use the adder output (state + 1 when running, state + 0 when paused).
    //The wrap is synchronous, so 59 is displayed for a full clock period.
    wire [5:0] next_count;
    assign next_count = (en & at_59) ? 6'd0 : sum;


    //Store data: every flip-flop uses the real clock; only rst (btnC) resets asynchronously
    dff cnt0(
        .clk(clk),
        .rst(rst),
        .D(next_count[0]),
        .Q(state[0])
    );

    dff cnt1(
        .clk(clk),
        .rst(rst),
        .D(next_count[1]),
        .Q(state[1])
    );

    dff cnt2(
        .clk(clk),
        .rst(rst),
        .D(next_count[2]),
        .Q(state[2])
    );

    dff cnt3(
        .clk(clk),
        .rst(rst),
        .D(next_count[3]),
        .Q(state[3])
    );

    dff cnt4(
        .clk(clk),
        .rst(rst),
        .D(next_count[4]),
        .Q(state[4])
    );

    dff cnt5(
        .clk(clk),
        .rst(rst),
        .D(next_count[5]),
        .Q(state[5])
    );

endmodule
