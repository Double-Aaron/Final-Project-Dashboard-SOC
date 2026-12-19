## Project Demonstration
https://www.youtube.com/watch?v=RA5eX8eSMg0
# Dashboard – Final Project

# FPGA Vehicle Dashboard

## Overview
This project implements a digital vehicle dashboard using
the Zybo Z7-10 FPGA board. The dashboard displays vehicle
speed, RPM, fuel level, engine temperature, gear position,
and warning indicators through an HDMI display.

## Features
- Vehicle speed from 0 to 120 MPH
- Engine RPM display
- Fuel level monitoring
- Engine temperature display
- Gear position indicator
- Low fuel and overheating warnings
- Button and switch controls
- Real-time HDMI display

## How It Works
The Verilog hardware generates and updates simulated vehicle
data. A C program reads the buttons and switches on the FPGA
board and sends commands to the hardware through an AXI4-Lite
interface.

The video generator converts the vehicle data into graphics
that are displayed on a monitor through HDMI. All vehicle
data is simulated without using external sensors.

## Hardware and Software
- Zybo Z7-10 FPGA
- Verilog
- C programming
- Vivado
- Vitis
- AXI4-Lite
- AXI GPIO
- HDMI

## Objective
The goal of this project is to demonstrate hardware and
software integration, digital system design, and real-time
video generation using an FPGA.


