//StopWatch: Modulo-60 Counter
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state     //6-bits to represent the highest number 59
);

    //sum = state + 1, adds 1 to the current state every clock cycle
    wire [5:0] sum;
    wire c0, c1, c2, c3, c4;

    full_adder fa0(.A(state[0]), .B(1'b1), .Cin(1'b0), .Y(sum[0]), .Cout(c0));
    full_adder fa1(.A(state[1]), .B(1'b0), .Cin(c0),   .Y(sum[1]), .Cout(c1));
    full_adder fa2(.A(state[2]), .B(1'b0), .Cin(c1),   .Y(sum[2]), .Cout(c2));
    full_adder fa3(.A(state[3]), .B(1'b0), .Cin(c2),   .Y(sum[3]), .Cout(c3));
    full_adder fa4(.A(state[4]), .B(1'b0), .Cin(c3),   .Y(sum[4]), .Cout(c4));
    full_adder fa5(.A(state[5]), .B(1'b0), .Cin(c4),   .Y(sum[5]), .Cout());

    //cmp_reset = 1 when state == 59 (binary 111011) so that it will reset to 6'b0 when reaching 59
    wire cmp_reset;

    assign cmp_reset = state[0] & state[1] & ~state[2] & state[3] & state[4] & state[5];

    //Next state is the sum of this state + 1 unless it is reset manually or by reaching 59 which makes cmp_reset true, resetting all dffs
    wire either_reset;
    
    assign either_reset = cmp_reset | rst;

    wire [5:0] next_count;
    assign next_count[0] = sum[0];
    assign next_count[1] = sum[1];
    assign next_count[2] = sum[2];
    assign next_count[3] = sum[3];
    assign next_count[4] = sum[4];
    assign next_count[5] = sum[5];


    //Store data
    dff cnt0(
        .clk(clk & en),
        .rst(either_reset),
        .D(next_count[0]),
        .Q(state[0])
    );

    dff cnt1(
        .clk(clk & en),
        .rst(either_reset),
        .D(next_count[1]),
        .Q(state[1])
    );

    dff cnt2(
        .clk(clk & en),
        .rst(either_reset),
        .D(next_count[2]),
        .Q(state[2])
    );

    dff cnt3(
        .clk(clk & en),
        .rst(either_reset),
        .D(next_count[3]),
        .Q(state[3])
    );

    dff cnt4(
        .clk(clk & en),
        .rst(either_reset),
        .D(next_count[4]),
        .Q(state[4])
    );

    dff cnt5(
        .clk(clk & en),
        .rst(either_reset),
        .D(next_count[5]),
        .Q(state[5])
    );
    
endmodule