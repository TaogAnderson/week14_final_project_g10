//Timer: down-counter with synchronous load, enable, and asynchronous reset.
//Counts down to 0 and stops there (no wrap-around) until loaded again.
//Priority: rst > load > en
module timer(
    input clk,
    input rst,              //Asynchronous reset to 0
    input en,               //1 = count down, 0 = pause (hold current state)
    input load,             //If load=1, load the counter with "load_value" (works even when paused)
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state      //6-bits to represent the highest number 59
);

    //dec = state - 1 (bit-toggle down-counter, see handout Appendix 2):
    //bit i toggles when all lower bits are 0
    wire [5:0] dec;

    assign dec[0] = ~state[0];
    assign dec[1] = state[1] ^ ~state[0];
    assign dec[2] = state[2] ^ (~state[0] & ~state[1]);
    assign dec[3] = state[3] ^ (~state[0] & ~state[1] & ~state[2]);
    assign dec[4] = state[4] ^ (~state[0] & ~state[1] & ~state[2] & ~state[3]);
    assign dec[5] = state[5] ^ (~state[0] & ~state[1] & ~state[2] & ~state[3] & ~state[4]);

    //is_zero = 1 when the countdown has finished
    wire is_zero;
    assign is_zero = ~(state[0] | state[1] | state[2] | state[3] | state[4] | state[5]);

    //next_state = state - 1, except at 0 where the timer stays at 0
    wire [5:0] next_state;
    assign next_state = is_zero ? state : dec;

    //D input of the flip-flops (nested muxes give the required priority):
    //  load = 1        -> load_value     (timer set, regardless of en)
    //  load = 0, en = 1 -> next_state    (counter runs)
    //  load = 0, en = 0 -> state         (counter pauses)
    wire [5:0] D;
    assign D = load ? load_value :
               en   ? next_state :
                      state;

    //Store data: every flip-flop uses the real clock; only rst (btnC) resets asynchronously
    dff cnt0(
        .clk(clk),
        .rst(rst),
        .D(D[0]),
        .Q(state[0])
    );

    dff cnt1(
        .clk(clk),
        .rst(rst),
        .D(D[1]),
        .Q(state[1])
    );

    dff cnt2(
        .clk(clk),
        .rst(rst),
        .D(D[2]),
        .Q(state[2])
    );

    dff cnt3(
        .clk(clk),
        .rst(rst),
        .D(D[3]),
        .Q(state[3])
    );

    dff cnt4(
        .clk(clk),
        .rst(rst),
        .D(D[4]),
        .Q(state[4])
    );

    dff cnt5(
        .clk(clk),
        .rst(rst),
        .D(D[5]),
        .Q(state[5])
    );
endmodule
