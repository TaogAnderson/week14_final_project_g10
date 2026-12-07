//StopWatch: Modulo-60 Counter
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state     //6-bits to represent the highest number 59
);

    //sum = state + 1 if en = 1 to add 1 to the current state every clock cycle, and if en = 0 it will not update state and just pass it into sum
    wire [5:0] sum;
    wire c0, c1, c2, c3, c4;

    full_adder fa0(.A(state[0]), .B(en), .Cin(1'b0), .Y(sum[0]), .Cout(c0));
    full_adder fa1(.A(state[1]), .B(1'b0), .Cin(c0),   .Y(sum[1]), .Cout(c1));
    full_adder fa2(.A(state[2]), .B(1'b0), .Cin(c1),   .Y(sum[2]), .Cout(c2));
    full_adder fa3(.A(state[3]), .B(1'b0), .Cin(c2),   .Y(sum[3]), .Cout(c3));
    full_adder fa4(.A(state[4]), .B(1'b0), .Cin(c3),   .Y(sum[4]), .Cout(c4));
    full_adder fa5(.A(state[5]), .B(1'b0), .Cin(c4),   .Y(sum[5]), .Cout());

    //cmp_reset = 1 when state == 59 (binary 111011) so that it will reset from 111011 to 000000 when reaching 59
    wire cmp_reset;
    assign cmp_reset = state[0] & state[1] & ~state[2] & state[3] & state[4] & state[5];

    //next_state is the sum of this state + 1 unless it reaches 59 which makes cmp_reset true, which makes the conditional statement true, making next_state 0 and resetting Dffs
    wire [5:0] next_state;
    assign next_state = (en & cmp_reset) ? 6'b000000 : sum;


    //Store data - rst is asynchronous
    dff cnt0(
        .clk(clk),
        .rst(rst),
        .D(next_state[0]),
        .Q(state[0])
    );

    dff cnt1(
        .clk(clk),
        .rst(rst),
        .D(next_state[1]),
        .Q(state[1])
    );

    dff cnt2(
        .clk(clk),
        .rst(rst),
        .D(next_state[2]),
        .Q(state[2])
    );

    dff cnt3(
        .clk(clk),
        .rst(rst),
        .D(next_state[3]),
        .Q(state[3])
    );

    dff cnt4(
        .clk(clk),
        .rst(rst),
        .D(next_state[4]),
        .Q(state[4])
    );

    dff cnt5(
        .clk(clk),
        .rst(rst),
        .D(next_state[5]),
        .Q(state[5])
    );
endmodule
