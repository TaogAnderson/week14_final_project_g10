module top 
(
    input clk,           // 100 MHz
    input btnC,          // reset
    input [15:0] sw,     // switches
    output [15:0] led,    //LEDs
    output [3:0] an,     //Outputs for 7-segment display
    output [6:0] seg     //Outputs for 7-segment display
);

/******** DO NOT MODIFY ********/
wire clk_1Hz;       //Generate Internal 1Hz Clock
wire btnC_1Hz;     //Stretch load signal

//If running simulation, output clock frequency is 100MHz, else 1Hz
`ifndef SYNTHESIS
    assign clk_1Hz = clk;
`else
    clk_div #(.INPUT_FREQ(100_000_000), .OUTPUT_FREQ(1)) clk_div_1Hz 
    (.iclk(clk) , .rst(btnC) , .oclk(clk_1Hz));
`endif

// Check stopwatch/timer frequency
initial begin
`ifndef SYNTHESIS
    $display("Stopwatch/Timer Frequency set to 100MHz");
`else
    $display("Stopwatch/Timer Frequency set to 1Hz");
`endif
end
/********************************/

/******** UPDATE THIS SECTION ********/
/******* INITIALIZE STOPWATCH AND TIMER MODULE ***********/
// Control signals
wire mode   = sw[0];        // 0 = stopwatch, 1= timer
wire run    = sw[1];        // 0 = pause (circuit holds it state), 1 = run (counter increments/decrements)
wire load   = sw[2];        // 1 = load value from load_value into timer counter, 0 = do nothing
wire [5:0] load_value = sw[15:10];      //Set Timer Value (Value to load in timer)
wire enable_stop = (~mode) & run;      //Enable stop when mode = 0, run = 1
wire enable_timer = mode & run;       //Enable timer when mode = 1, run = 1

//Wires the btnC signal to btnC_1Hz as the frequency divider does not seem to modify btnC_1Hz
//btnC_1Hz will be used as the reset signal for both timer and stopwatch
assign btnC_1Hz = btnC;

//Stopwatch Module Instance
//Use "clk_1Hz" as clock signal to stopwatch and timer modules
wire [5:0] stopstate;
stopwatch stop_inst(
    .clk(clk_1Hz),
    .rst(btnC_1Hz),
    .en(enable_stop),
    .state(stopstate)
);

assign led[8:3] = stopstate[5:0];

//Timer Module Instance
//Use "clk_1Hz" as clock signal to stopwatch and timer modules
wire [5:0] timerstate;
timer timer_inst(
    .clk(clk_1Hz),
    .rst(btnC_1Hz),
    .en(enable_timer),
    .load(load),
    .load_value(load_value),
    .state(timerstate)
);

assign led[15:10] = timerstate[5:0];

/******** UNCOMMENT & UPDATE THIS SECTION ********/
//wire "count" feeds in count value to seven segment display. This should be a 6-bit value
//This will decide if seven segment display shows stopwatch count or timer count
//When mode = 0, stopwatch state is passed to count which is passed to the seven segment display. when mode = 1, timerstate is passed instead.
wire count = (mode) ? timerstate : stopstate;
/********************************/

/******** DO NOT MODIFY ********/
//Seven Segment Display Interface - Don't modify
seven_segment_inf seven_segment_inf_inst (.clk(clk), .rst(btnC), .count(count) , .anode(an), .segs(seg));
/*******************************/

endmodule
