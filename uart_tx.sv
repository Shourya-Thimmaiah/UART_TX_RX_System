`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 10:46:31
// Design Name: 
// Module Name: uart_tx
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

module uart_tx #(
    parameter integer CLK_FREQ = 100_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input logic clk,
    input logic rst,
    input logic tx_start,
    input logic [7:0] data_in,

    output logic tx,
    output logic tx_busy,
    output logic tx_done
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
        state <= IDLE;
        tx <= 1'b1;
        tx_busy <= 1'b0;
        tx_done <= 1'b0;

        shift_reg <= 8'b0;
        baud_counter <= 0;
        bit_counter <= 0;
    end

    else begin
        tx_done <= 1'b0;

        case (state)

            IDLE: begin
                tx <= 1'b1;
                tx_busy <= 1'b0;
                baud_counter <= 0;
                bit_counter <= 0;

                if (tx_start) begin
                    shift_reg <= data_in;
                    tx_busy <= 1'b1;
                    state <= START;
                end
            end

            START: begin
                tx <= 1'b0;

                if (baud_counter == CLKS_PER_BIT - 1) begin
                    baud_counter <= 0;
                    state <= DATA;
                end
                else begin
                    baud_counter <= baud_counter + 1;
                end
            end

            DATA: begin
                tx <= shift_reg[0];

                if (baud_counter == CLKS_PER_BIT - 1) begin
                    baud_counter <= 0;
                    shift_reg <= shift_reg >> 1;

                    if (bit_counter == 7) begin
                        bit_counter <= 0;
                        state <= STOP;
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
                tx <= 1'b1;

                if (baud_counter == CLKS_PER_BIT - 1) begin
                    baud_counter <= 0;
                    tx_done <= 1'b1;
                    state <= IDLE;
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
