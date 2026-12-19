`timescale 1ns / 1ps

module video_generator(

    input clk,
    input reset,
    input data_clk,

    // Vehicle dashboard inputs
    input [7:0] speed_in,
    input [15:0] rpm_in,
    input [2:0] gear_in,
    input [7:0] fuel_in,
    input [8:0] temperature_in,
    input low_fuel_in,
    input overheat_in,
    input redline_in,
    input ignition_in,

    // HDMI outputs
    output hsync,
    output vsync,
    output video_active,
    output reg [23:0] rgb
);

// 720p display parameters

parameter H_ACTIVE = 1280;
parameter H_FRONT  = 110;
parameter H_SYNC   = 40;
parameter H_BACK   = 220;
parameter H_TOTAL  = 1650;

parameter V_ACTIVE = 720;
parameter V_FRONT  = 5;
parameter V_SYNC   = 5;
parameter V_BACK   = 20;
parameter V_TOTAL  = 750;

// Internal counters

reg [10:0] h_count;
reg [9:0] v_count;

// =====================================
// Clock Domain Crossing
// =====================================

reg [47:0] source_data = 0;
reg source_send = 0;

wire source_received;
wire destination_valid;
wire [47:0] destination_data;

// Capture a complete vehicle data sample

always @(posedge data_clk) begin

    if (!source_send && !source_received) begin

        source_data <= {
            speed_in,
            rpm_in,
            gear_in,
            fuel_in,
            temperature_in,
            low_fuel_in,
            overheat_in,
            redline_in,
            ignition_in
        };

        source_send <= 1'b1;
    end

    else if (source_send && source_received)
        source_send <= 1'b0;

end

// Transfer data from 50 MHz to pixel clock

xpm_cdc_handshake #(
    .DEST_EXT_HSK(0),
    .DEST_SYNC_FF(4),
    .SRC_SYNC_FF(4),
    .INIT_SYNC_FF(1),
    .SIM_ASSERT_CHK(0),
    .WIDTH(48)
) dashboard_cdc (
    .src_clk(data_clk),
    .src_in(source_data),
    .src_send(source_send),
    .src_rcv(source_received),

    .dest_clk(clk),
    .dest_out(destination_data),
    .dest_req(destination_valid),
    .dest_ack(1'b0)
);

// Store received vehicle information

reg [47:0] latest_data;
reg [47:0] display_data;

always @(posedge clk) begin

    if (reset) begin
        latest_data <= 0;
        display_data <= 0;
    end

    else begin

        if (destination_valid)
            latest_data <= destination_data;

        // Update graphics once per frame

        if (h_count == 0 && v_count == V_ACTIVE)
            display_data <= latest_data;

    end
end

// Separate vehicle information

wire [7:0] speed;
wire [15:0] rpm;
wire [2:0] gear;
wire [7:0] fuel;
wire [8:0] temperature;

wire low_fuel;
wire overheat;
wire redline;
wire ignition;

assign {
    speed,
    rpm,
    gear,
    fuel,
    temperature,
    low_fuel,
    overheat,
    redline,
    ignition
} = display_data;

// =====================================
// Pixel Position
// =====================================

always @(posedge clk) begin

    if (reset) begin
        h_count <= 0;
        v_count <= 0;
    end

    else begin

        if (h_count == H_TOTAL - 1) begin

            h_count <= 0;

            if (v_count == V_TOTAL - 1)
                v_count <= 0;
            else
                v_count <= v_count + 1;

        end

        else
            h_count <= h_count + 1;

    end
end

// Horizontal synchronization

assign hsync =
    (h_count >= H_ACTIVE + H_FRONT) &&
    (h_count < H_ACTIVE + H_FRONT + H_SYNC);

// Vertical synchronization

assign vsync =
    (v_count >= V_ACTIVE + V_FRONT) &&
    (v_count < V_ACTIVE + V_FRONT + V_SYNC);

// Visible display area

assign video_active =
    (h_count < H_ACTIVE) &&
    (v_count < V_ACTIVE);

// =====================================
// Dashboard Colors (RBG)
// =====================================

localparam BLACK  = 24'h000000;
localparam WHITE  = 24'hFFFFFF;
localparam BLUE   = 24'h00FF00;
localparam GREEN  = 24'h0000FF;
localparam RED    = 24'hFF0000;
localparam YELLOW = 24'hFF00FF;
localparam GRAY   = 24'h404040;
localparam DARK   = 24'h102018;

// =====================================
// Calculate Gauge Widths
// =====================================

wire [10:0] speed_width;
wire [10:0] rpm_width;
wire [10:0] fuel_width;
wire [10:0] temp_width;

assign speed_width =
    (speed >= 160) ? 800 : speed * 5;

assign rpm_width =
    (rpm >= 8000) ? 800 : rpm / 10;

assign fuel_width =
    (fuel >= 100) ? 800 : fuel * 8;

assign temp_width =
    (temperature >= 400) ? 800 : temperature * 2;
// =====================================
// 5x7 Character Font
// =====================================

function [34:0] font;
    input [7:0] character;

    begin
        case (character)

        "A": font = 35'b01110_10001_10001_11111_10001_10001_10001;
        "B": font = 35'b11110_10001_10001_11110_10001_10001_11110;
        "C": font = 35'b01111_10000_10000_10000_10000_10000_01111;
        "D": font = 35'b11110_10001_10001_10001_10001_10001_11110;
        "E": font = 35'b11111_10000_10000_11110_10000_10000_11111;
        "F": font = 35'b11111_10000_10000_11110_10000_10000_10000;
        "G": font = 35'b01110_10001_10000_10111_10001_10001_01110;
        "H": font = 35'b10001_10001_10001_11111_10001_10001_10001;
        "I": font = 35'b11111_00100_00100_00100_00100_00100_11111;
        "L": font = 35'b10000_10000_10000_10000_10000_10000_11111;
        "M": font = 35'b10001_11011_10101_10101_10001_10001_10001;
        "N": font = 35'b10001_11001_10101_10011_10001_10001_10001;
        "O": font = 35'b01110_10001_10001_10001_10001_10001_01110;
        "P": font = 35'b11110_10001_10001_11110_10000_10000_10000;
        "R": font = 35'b11110_10001_10001_11110_10100_10010_10001;
        "S": font = 35'b01111_10000_10000_01110_00001_00001_11110;
        "T": font = 35'b11111_00100_00100_00100_00100_00100_00100;
        "U": font = 35'b10001_10001_10001_10001_10001_10001_01110;
        "V": font = 35'b10001_10001_10001_10001_10001_01010_00100;
        "W": font = 35'b10001_10001_10001_10101_10101_11011_10001;

        "1": font = 35'b00100_01100_00100_00100_00100_00100_01110;
        "2": font = 35'b01110_10001_00001_00010_00100_01000_11111;
        "3": font = 35'b11110_00001_00001_01110_00001_00001_11110;
        "4": font = 35'b00010_00110_01010_10010_11111_00010_00010;
        "5": font = 35'b11111_10000_10000_11110_00001_00001_11110;
        "6": font = 35'b01110_10000_10000_11110_10001_10001_01110;

        "(": font = 35'b00010_00100_01000_01000_01000_00100_00010;
        ")": font = 35'b01000_00100_00010_00010_00010_00100_01000;

        default: font = 35'b0;

        endcase
    end
endfunction

// =====================================
// Text Renderer
// =====================================

function text_pixel;

    input [10:0] x;
    input [9:0] y;

    input integer start_x;
    input integer start_y;

    input [159:0] message;
    input integer length;
    input integer scale;

    integer char_index;
    integer column;
    integer row;
    integer local_x;
    integer local_y;

    reg [7:0] character;
    reg [34:0] bitmap;

    begin

        text_pixel = 1'b0;

        if (x >= start_x &&
            x < start_x + length * 6 * scale &&
            y >= start_y &&
            y < start_y + 7 * scale) begin

            local_x = (x - start_x) / scale;
            local_y = (y - start_y) / scale;

            char_index = local_x / 6;

            column = local_x % 6;
            row = local_y;

            character = message >>
                        ((length - 1 - char_index) * 8);

            bitmap = font(character);

            if (column < 5 && row < 7)
                text_pixel = bitmap[34 - row * 5 - column];

        end
    end

endfunction

// =====================================
// Dashboard Graphics
// =====================================

always @(*) begin

    rgb = DARK;

    if (!video_active)
        rgb = BLACK;

    // Header

    else if (v_count < 80)
        rgb = GRAY;

    // Speed Gauge

    else if (h_count >= 100 && h_count < 900 &&
             v_count >= 120 && v_count < 180) begin

        if (h_count < 100 + speed_width)
            rgb = BLUE;
        else
            rgb = GRAY;

    end

    // RPM Gauge

    else if (h_count >= 100 && h_count < 900 &&
             v_count >= 230 && v_count < 290) begin

        if (h_count < 100 + rpm_width)
            rgb = redline ? RED : BLUE;
        else
            rgb = GRAY;

    end

    // Fuel Gauge

    else if (h_count >= 100 && h_count < 900 &&
             v_count >= 340 && v_count < 400) begin

        if (h_count < 100 + fuel_width)
            rgb = low_fuel ? RED : GREEN;
        else
            rgb = GRAY;

    end

    // Temperature Gauge

    else if (h_count >= 100 && h_count < 900 &&
             v_count >= 450 && v_count < 510) begin

        if (h_count < 100 + temp_width)
            rgb = overheat ? RED : YELLOW;
        else
            rgb = GRAY;

    end

    // Gear indicator blocks
else if (h_count >= 1000 && h_count < 1180 &&
         v_count >= 120 && v_count < 470) begin
    

        if (v_count >= 120 && v_count < 170)
            rgb = (gear == 1) ? WHITE : GRAY;

        else if (v_count >= 180 && v_count < 230)
            rgb = (gear == 2) ? WHITE : GRAY;

        else if (v_count >= 240 && v_count < 290)
            rgb = (gear == 3) ? WHITE : GRAY;

        else if (v_count >= 300 && v_count < 350)
            rgb = (gear == 4) ? WHITE : GRAY;

        else if (v_count >= 360 && v_count < 410)
            rgb = (gear == 5) ? WHITE : GRAY;

        else if (v_count >= 420 && v_count < 470)
            rgb = (gear == 6) ? WHITE : GRAY;

    end

    // Ignition indicator

    else if (h_count >= 100 && h_count < 300 &&
             v_count >= 590 && v_count < 660)
        rgb = ignition ? GREEN : GRAY;

    // Low Fuel Warning

    else if (h_count >= 380 && h_count < 580 &&
             v_count >= 590 && v_count < 660)
        rgb = low_fuel ? RED : GRAY;

    // Overheat Warning

    else if (h_count >= 660 && h_count < 860 &&
             v_count >= 590 && v_count < 660)
        rgb = overheat ? RED : GRAY;

    // Redline Warning

// Redline Warning

else if (h_count >= 940 && h_count < 1140 &&
         v_count >= 590 && v_count < 660)
    rgb = redline ? RED : GRAY;


// =====================================
// Dashboard Text Overlay
// =====================================

if (video_active) begin

    // Dashboard Title

    if (text_pixel(h_count, v_count,
        424, 12, "DASHBOARD", 9, 8))
        rgb = WHITE;

    // Speed Label

    if (text_pixel(h_count, v_count,
        100, 86, "SPEED (MPH)", 11, 4))
        rgb = WHITE;

    // RPM Label

    if (text_pixel(h_count, v_count,
        100, 196, "ENGINE RPM", 10, 4))
        rgb = WHITE;

    // Fuel Label

    if (text_pixel(h_count, v_count,
        100, 306, "FUEL LEVEL", 10, 4))
        rgb = WHITE;

    // Temperature Label

    if (text_pixel(h_count, v_count,
        100, 416, "ENGINE TEMPERATURE", 18, 4))
        rgb = WHITE;

    // Gear Label

    if (text_pixel(h_count, v_count,
        1042, 86, "GEAR", 4, 4))
        rgb = WHITE;

    // Gear Numbers

    if (text_pixel(h_count, v_count,
        1080, 131, "1", 1, 4))
        rgb = (gear == 1) ? BLACK : WHITE;

    if (text_pixel(h_count, v_count,
        1080, 191, "2", 1, 4))
        rgb = (gear == 2) ? BLACK : WHITE;

    if (text_pixel(h_count, v_count,
        1080, 251, "3", 1, 4))
        rgb = (gear == 3) ? BLACK : WHITE;

    if (text_pixel(h_count, v_count,
        1080, 311, "4", 1, 4))
        rgb = (gear == 4) ? BLACK : WHITE;

    if (text_pixel(h_count, v_count,
        1080, 371, "5", 1, 4))
        rgb = (gear == 5) ? BLACK : WHITE;

    if (text_pixel(h_count, v_count,
        1080, 431, "6", 1, 4))
        rgb = (gear == 6) ? BLACK : WHITE;

    // Ignition Label

    if (text_pixel(h_count, v_count,
        100, 552, "IGNITION", 8, 4))
        rgb = WHITE;

    // Low Fuel Label

    if (text_pixel(h_count, v_count,
        372, 552, "LOW FUEL", 8, 4))
        rgb = WHITE;

    // Overheat Label

    if (text_pixel(h_count, v_count,
        664, 552, "OVERHEAT", 8, 4))
        rgb = WHITE;

    // Redline Label

    if (text_pixel(h_count, v_count,
        956, 552, "REDLINE", 7, 4))
        rgb = WHITE;

end

end

endmodule
