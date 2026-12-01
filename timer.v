//Timer: Mod-60 downcounter with synchronous load
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state     //6-bits to represent the highest number 59
);
    
    //D values for countdown 
    wire [5:0] D;

    assign D[0] = (load) ? load_value[0]: ~state[0];
    assign D[1] = (load) ? load_value[1]: state[1] ^ ~state[0];
    assign D[2] = (load) ? load_value[2]: state[2] ^ (~state[0] & ~state[1]);
    assign D[3] = (load) ? load_value[3]: state[3] ^ (~state[0] & ~state[1] & ~state[2]);
    assign D[4] = (load) ? load_value[4]: state[4] ^ (~state[0] & ~state[1] & ~state[2] & ~state[3]);
    assign D[5] = (load) ? load_value[5]: state[5] ^ (~state[0] & ~state[1] & ~state[2] & ~state[3] & ~state[4]);
    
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