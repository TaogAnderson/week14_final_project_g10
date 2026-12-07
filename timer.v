//Timer: Mod-60 downcounter with synchronous load
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state     //6-bits to represent the highest number 59
);
    
    //Holds next values for countdown to be passed to 
    wire [5:0] holder;

    assign holder[0] = ~state[0];
    assign holder[1] = state[1] ^ ~state[0];
    assign holder[2] = state[2] ^ (~state[0] & ~state[1]);
    assign holder[3] = state[3] ^ (~state[0] & ~state[1] & ~state[2]);
    assign holder[4] = state[4] ^ (~state[0] & ~state[1] & ~state[2] & ~state[3]);
    assign holder[5] = state[5] ^ (~state[0] & ~state[1] & ~state[2] & ~state[3] & ~state[4]);

    //0 value to be continuously passed into next_state when the timer reaches 0, which goes into Dffs
    wire reached_zero;

    assign reached_zero = ~state[0] & ~state[1] & ~state[2] & ~state[3] & ~state[4] & ~state[5];

    //Mux to pass the holder values which are state - 1 from holder if the state has yet to reach 0, or it's current state of 0 if it has
    wire [5:0] next_state;
    
    wire next_state = (reached_zero) ? state : holder;

    //Nested mux logic to decide whether to pass the load value, the next count value, the current count value, or zero, depending on en and load's current state
    wire [5:0] D; //final wire to be passed into Dffs
    assign D = (load) ? load_value : (en) ? next_state : state; //Could be a better way to put it as state is potentially held in next_state but must be there as state is the next state when the timer reaches 0 and en=1
    
    
    //Store data
    dff cnt0(
        .clk(clk & en),
        .rst(rst),
        .D(D[0]),
        .Q(state[0])
    );

    dff cnt1(
        .clk(clk & en),
        .rst(rst),
        .D(D[1]),
        .Q(state[1])
    );

    dff cnt2(
        .clk(clk & en),
        .rst(rst),
        .D(D[2]),
        .Q(state[2])
    );

    dff cnt3(
        .clk(clk & en),
        .rst(rst),
        .D(D[3]),
        .Q(state[3])
    );

    dff cnt4(
        .clk(clk & en),
        .rst(rst),
        .D(D[4]),
        .Q(state[4])
    );

    dff cnt5(
        .clk(clk & en),
        .rst(rst),
        .D(D[5]),
        .Q(state[5])
    );
endmodule
