`timescale 1ns / 1ps

module tb_uart_top();
    logic clk = 0;
    logic rst_n;
    logic [7:0] tx_data, rx_data;
    logic tx_start, tx_done, rx_done, parity_error, serial_bus;

    always #5 clk = ~clk; // 100MHz

    uart_tx #(868) TX_INST (.*, .tx_serial(serial_bus));
    uart_rx #(868) RX_INST (.*, .rx_serial(serial_bus));

    initial begin
        rst_n = 0; tx_start = 0; tx_data = 0;
        #100 rst_n = 1;
        #100;

        // Test Case 1: 0xAA (10101010) - Even Parity should be 0
        @(posedge clk);
        tx_data <= 8'hAA;
        tx_start <= 1'b1;
        @(posedge clk) tx_start <= 1'b0;
        wait(rx_done);
        $display("[TEST] Sent: AA, Recv: %h, Error: %b", rx_data, parity_error);

        #10000;

        // Test Case 2: 0x01 (00000001) - Even Parity should be 1
        @(posedge clk);
        tx_data <= 8'h01;
        tx_start <= 1'b1;
        @(posedge clk) tx_start <= 1'b0;
        wait(rx_done);
        $display("[TEST] Sent: 01, Recv: %h, Error: %b", rx_data, parity_error);

        #10000 $finish;
    end
endmodule