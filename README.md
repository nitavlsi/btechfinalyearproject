# Patient Health Monitoring System

An FPGA-based IoT system for real-time monitoring of heart rate and body temperature, with local LCD display and remote data visualization through ThingSpeak.

## Key Features

- Parallel sensor data acquisition and processing
- SPI-based 12-bit ADC interfacing
- FSM-based LCD controller
- UART communication with ESP8266 Wi-Fi module
- VHDL modelling, simulation and synthesis
- Hardware implementation using Spartan-6 FPGA

## Tools and Technologies

VHDL, Xilinx ISE, Spartan-6 FPGA, ThingSpeak

## Hardware Components

- Spartan-6 FPGA (XC6SLX16)
- Pulse sensor
- Temperature sensor
- MCP3202 two-channel ADC
- ESP8266 Wi-Fi module
- 16×2 LCD

## System Architecture

Sensors → ADC → FPGA → LCD / Wi-Fi Module → ThingSpeak

## Project Details

B.Tech Final Year Project, Electronics and Communication Engineering, 2020.
