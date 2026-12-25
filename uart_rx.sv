`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 15:08:13
// Design Name: 
// Module Name: uart_rx
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module uart_rx #(
    parameter integer CLK_FREQ = 100_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input logic clk,
    input logic rst,
    input logic rx,

    output logic [7:0] rx_data,
    output logic rx_done,
    output logic rx_busy
);

    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    typedef enum logic [1:0] {
        IDLE,
        START,
        DATA,
        STOP
    } state_type;

    state_type state;

    logic [7:0] shift_reg;
    logic [13:0] baud_counter;
    logic [2:0] bit_counter;

    always_ff @(posedge clk or posedge rst) begin

        if (rst) begin
            state        <= IDLE;
            rx_data      <= 8'b0;
            shift_reg    <= 8'b0;
            baud_counter <= 0;
            bit_counter  <= 0;
            rx_done      <= 0;
            rx_busy      <= 0;
        end

        else begin

            rx_done <= 0;

            case (state)

                IDLE: begin
                    rx_busy      <= 0;
                    baud_counter <= 0;
                    bit_counter  <= 0;

                    if (rx == 0) begin
                        rx_busy <= 1;
                        state   <= START;
                    end
                end

                START: begin

                    // Sample the middle of the start bit
                    if (baud_counter == (CLKS_PER_BIT/2) - 1) begin
                        baud_counter <= 0;

                        if (rx == 0)
                            state <= DATA;
                        else begin
                            state   <= IDLE;
                            rx_busy <= 0;
                        end
                    end

                    else begin
                        baud_counter <= baud_counter + 1;
                    end

                end

                DATA: begin

                    // Sample each data bit at its middle
                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= 0;

                        shift_reg[bit_counter] <= rx;

                        if (bit_counter == 7) begin
                            bit_counter <= 0;
                            state       <= STOP;
                        end

                        else begin
                            bit_counter <= bit_counter + 1;
                        end

                    end

                    else begin
                        baud_counter <= baud_counter + 1;
                    end

                end

                STOP: begin

                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= 0;

                        if (rx == 1) begin
                            rx_data <= shift_reg;
                            rx_done <= 1;
                        end

                        rx_busy <= 0;
                        state   <= IDLE;
                    end

                    else begin
                        baud_counter <= baud_counter + 1;
                    end

                end

                default: begin
                    state <= IDLE;
                end

            endcase

        end

    end

endmodule

