`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 15:26:33
// Design Name: 
// Module Name: uart_loopback_tb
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
/////////////////////////////////////////////////////////////////////////////



module uart_loopback_tb;

    logic clk;
    logic rst;

    logic tx_start;
    logic [7:0] data_in;

    logic tx;
    logic tx_busy;
    logic tx_done;

    logic [7:0] rx_data;
    logic rx_done;
    logic rx_busy;

    // UART Transmitter
    uart_tx #(
        .CLK_FREQ(100),
        .BAUD_RATE(10)
    ) TX (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .data_in(data_in),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    // UART Receiver
    uart_rx #(
        .CLK_FREQ(100),
        .BAUD_RATE(10)
    ) RX (
        .clk(clk),
        .rst(rst),
        .rx(tx),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .rx_busy(rx_busy)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        rst = 1;
        tx_start = 0;
        data_in = 0;

        #20;
        rst = 0;

        // First transmission
        @(negedge clk);
        data_in = 8'b01000001;
        tx_start = 1;

        @(negedge clk);
        tx_start = 0;

        wait(rx_done == 1);
        #1;

        if (rx_data == 8'b01000001)
            $display("TEST 1 PASSED: UART received A correctly");
        else
            $error("TEST 1 FAILED");

        // Wait for receiver and transmitter to return to IDLE
        repeat (3) @(posedge clk);

        // Second transmission
        @(negedge clk);
        data_in = 8'b10101010;
        tx_start = 1;

        @(negedge clk);
        tx_start = 0;

        wait(rx_done == 1);
        #1;

        if (rx_data == 8'b10101010)
            $display("TEST 2 PASSED: Second byte received correctly");
        else
            $error("TEST 2 FAILED");
            
        // TEST 3: All zeros
        repeat (3) @(posedge clk);

        @(negedge clk);
        data_in = 8'b00000000;
        tx_start = 1;
        
        @(negedge clk);
        tx_start = 0;
        
        wait(rx_done == 1);
        #1;
        
        if (rx_data == 8'b00000000)
            $display("TEST 3 PASSED: All zeros");
        else
            $error("TEST 3 FAILED");
        
        
        // TEST 4: All ones
        repeat (3) @(posedge clk);
        
        @(negedge clk);
        data_in = 8'b11111111;
        tx_start = 1;
        
        @(negedge clk);
        tx_start = 0;
        
        wait(rx_done == 1);
        #1;
        
        if (rx_data == 8'b11111111)
            $display("TEST 4 PASSED: All ones");
        else
            $error("TEST 4 FAILED");
        
        
        // TEST 5: Alternating pattern
        repeat (3) @(posedge clk);
        
        @(negedge clk);
        data_in = 8'b11001100;
        tx_start = 1;
        
        @(negedge clk);
        tx_start = 0;
        
        wait(rx_done == 1);
        #1;
        
        if (rx_data == 8'b11001100)
            $display("TEST 5 PASSED: Alternating pattern");
        else
            $error("TEST 5 FAILED");
        
        $display("ALL UART LOOPBACK TESTS COMPLETED");
        
        #20;
        $finish;

        $display("UART LOOPBACK TEST COMPLETED");

        #20;
       $finish;

    end


endmodule
