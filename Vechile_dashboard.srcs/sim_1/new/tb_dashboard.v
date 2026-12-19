`timescale 1ns /1ps
module tb_dashboard;

//Inputs

reg clk;
reg reset; 
reg tick;
reg accelerate;
reg brake;

//Outputs

wire [7:0] speed;
wire [15:0] rpm;
wire [7:0] fuel;
wire [8:0] temperature;
wire low_fuel;
wire overheat;

//dashboard

dashboard DUT (
.clk(clk),
.reset(reset),
.tick(tick),
.accelerate(accelerate),
.brake(brake),
.speed(speed),
.rpm(rpm),
.fuel(fuel),
.temperature(temperature),
.low_fuel(low_fuel),
.overheat(overheat)
);

//clock generator
initial clk =0;
always #5 clk= ~clk;

//Test operations
initial begin
reset =1;
tick =0;
accelerate = 0;
brake = 0;

//Test 1 Reset
#10;
reset=0;

//Test 2 Acceleration
$display("Acceleration #2");
tick =1;
accelerate =1;
#100;

//Test 3 Constant Speed
$display("Constant speed #3");
accelerate =0;
#50;

//Test 4 Braking
$display("Braking #4");
brake =1;
#50;

//Test 5 tick off
$display("Tick Off #5");
brake =0;
accelerate =1;
tick =0;
#50;

//Test 6 low fuel warning
$display("Low Fuel #6");
tick=1;
accelerate =1;
#750;

//Test 7 Empty tank
$display("Empty tank #7");
#200;

//Test 8 Reset Dash
$display("Reset #8");
reset=1;
accelerate =0;
#10;
reset=0;
tick=0;
#20;
$finish;
end

//info
initial begin
$monitor("Time=%0t Speed=%0d RPM=%0d Fuel=%0d Temp=%0d LowFuel=%b Overheat=%b",$time, speed, rpm, fuel,temperature, low_fuel, overheat);
end
endmodule
