//Timer: Mod-60 downcounter with synchronous load
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state     //6-bits to represent the highest number 59
);
    
    //Holds next values for countdown to be passed to when enabled - holder = state - 1
    wire [5:0] holder;

    //Logic for down-counting
    assign holder[0] = ~state[0];
    assign holder[1] = state[1] ^ ~state[0];
    assign holder[2] = state[2] ^ (~state[0] & ~state[1]);
    assign holder[3] = state[3] ^ (~state[0] & ~state[1] & ~state[2]);
    assign holder[4] = state[4] ^ (~state[0] & ~state[1] & ~state[2] & ~state[3]);
    assign holder[5] = state[5] ^ (~state[0] & ~state[1] & ~state[2] & ~state[3] & ~state[4]);

    //Tells us when the timer reaches 0 and should be continuously passed its current state rather than toggling values
    wire reached_zero;
    assign reached_zero = ~state[0] & ~state[1] & ~state[2] & ~state[3] & ~state[4] & ~state[5];

    //Mux to pass the holder values which are state - 1 from holder if the state has yet to reach 0, or it's current state of 0 if it has
    wire [5:0] next_state;
    assign next_state = (reached_zero) ? state : holder;

    //Nested mux to decide whether to pass the load value, the next count value, or the current count value (which may be 0) depending on en and load's current state
    wire [5:0] D; //final wire to be passed into Dffs
    assign D = (load) ? load_value : (en) ? next_state : state; 
    // load = 1 -> D = load (timer is loading value)
    // load = 0, en = 1 -> D = next_state (timer is down-counting or staying at 0 if already 0)
    // load = 0, en = 0 -> D = state (timer is paused)

    
    //Store data - rst is asynchronous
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
