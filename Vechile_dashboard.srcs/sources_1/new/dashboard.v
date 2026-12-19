`timescale 1ns/ 1ps

module dashboard(

//inputs

input clk,
input reset,
input tick, //determines when info is updated
input accelerate,
input brake,
input [2:0] gear,

//outputs

output reg [7:0] speed,
output reg [15:0] rpm,
output reg [7:0] fuel,
output reg [8:0] temperature,
output low_fuel,
output overheat,





output redline
);

//Vechile Parameters

parameter MAX_SPEED = 160;
parameter IDLE_RPM = 800;
parameter REDLINE = 7500;
parameter LOW_FUEL_LIMIT = 15;
parameter INITIAL_TEMP = 70;
parameter NORMAL_TEMP = 195;
parameter OVERHEAT_TEMP = 230;
parameter MAX_TEMP =280;

//Internal declaration

reg[6:0] fuel_counter;
reg[6:0] fuel_limit;
reg[7:0] acceleration_rate;
reg [7:0] gear_speed_limit;

//Fuel Consumption
always @(*)
begin
if(brake)
fuel_limit =119;
else if (accelerate && rpm >= 6000)
fuel_limit=4;
else if (accelerate && rpm >= 4000)
fuel_limit=9;
else if (accelerate && rpm >= 2000)
fuel_limit=19;
else if (accelerate)
fuel_limit =39;
else if (speed>0)
fuel_limit =59;
else
fuel_limit =119;
end

//Gear-dependant acceleration with speed limits

always @(*)
begin
case (gear)

3'd1: begin
 acceleration_rate =16;
 gear_speed_limit=53;
 end
 
3'd2: begin
acceleration_rate =12;
gear_speed_limit=81;
end

3'd3: begin
acceleration_rate =9;
gear_speed_limit= 120;
end

3'd4: begin 
acceleration_rate =6;
gear_speed_limit=160;
end

3'd5: begin
acceleration_rate =4;
gear_speed_limit=160;
end

3'd6: begin 
acceleration_rate =2;
gear_speed_limit=160;
end
default:begin 
acceleration_rate =0;
gear_speed_limit=0;

end
endcase 
end

//Vechile operation

always @(posedge clk) begin
if (reset) begin
speed<=0;
fuel<=100;
temperature <= INITIAL_TEMP;
fuel_counter <=0;
end
else if(tick) begin

//Speed control

if(brake) begin
if(speed>25)
speed <= speed-25;
else
speed<=0;
end

else if (accelerate && fuel > 0 &&
gear >= 1 && gear <= 6) begin
if (speed < MAX_SPEED && rpm < REDLINE) begin
if ({1'b0, speed} + acceleration_rate >= MAX_SPEED)
speed <= MAX_SPEED;
else if ({1'b0, speed} + acceleration_rate >= gear_speed_limit)
speed <= gear_speed_limit;
else
speed <= speed + acceleration_rate;
end
end


//Natural deceleration

else if (speed >0) begin
if (speed >= 100)
speed<=speed-3;
else if (speed >= 50)
speed <= speed-2;
else
speed <=speed-1;
end


//Fuel consumption

if (fuel >0) begin
if (fuel_counter >= fuel_limit) begin
fuel <= fuel -1;
fuel_counter <= 0;
end
else begin
fuel_counter <= fuel_counter+1;
end
end

//Engine Temp

if (fuel == 0) begin
if (temperature > INITIAL_TEMP)
temperature <= temperature-1;
end
else if (accelerate && !brake && rpm>=4000) begin
if (temperature <MAX_TEMP)
temperature <= temperature +1;
end
else begin
if (temperature < NORMAL_TEMP)
temperature <= temperature +1;
else if (temperature > NORMAL_TEMP)
temperature <= temperature -1;
end
end
end

//Engine Rotation Per Minute calculation
//Based on gear ratios mustang
//Mustang Gt 2024 transmission RPM calculations

always @(*)
begin
case(gear)
3'd0: rpm = IDLE_RPM;
3'd1:rpm=speed*143;
3'd2:rpm=speed*93;
3'd3:rpm=speed*63;
3'd4:rpm=speed*44;
3'd5:rpm=speed*36;
3'd6:rpm=speed*27;
default: rpm = IDLE_RPM;
endcase

if (rpm<IDLE_RPM)
rpm =IDLE_RPM;
end

//Warning indicators

assign redline = (rpm >= REDLINE);
assign low_fuel=(fuel <=LOW_FUEL_LIMIT);
assign overheat = (temperature >= OVERHEAT_TEMP);

endmodule