//Control the update of information

`timescale 1ns/1ps

module tick_generator #(
parameter COUNT_MAX = 49_999_999)(
input clk,
input reset,
output reg tick
);

//32bit counter register
reg [31:0] tick_counter;

always @(posedge clk)
begin

//Reset counter

if (reset) begin
tick_counter <=0;
tick<=0;
end

//Every rising edge of the clock increases counter by 1

else if (tick_counter == COUNT_MAX) begin
tick_counter <=0;
tick <=1;
end

//increment by 1

else begin
tick_counter <= tick_counter+1;
tick<=0;
end 
end


endmodule