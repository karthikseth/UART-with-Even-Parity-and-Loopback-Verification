module uart_rx #(
    parameter CLKS_PER_BIT = 868
)(
    input  logic       clk,
    input  logic       rst_n,
    input  logic       rx_serial,
    output logic [7:0] rx_data,
    output logic       rx_done,
    output logic       parity_error
);
    typedef enum logic [2:0] {IDLE, START, DATA, STOP, CLEANUP} state_t;
    state_t state;

    logic [15:0] clk_count;
    logic [3:0]  bit_index;
    logic [8:0]  rx_frame;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            rx_done <= 1'b0;
            parity_error <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    rx_done <= 1'b0;
                    clk_count <= 0;
                    bit_index <= 0;
                    if (rx_serial == 1'b0) state <= START;
                end

                START: begin
                    if (clk_count == (CLKS_PER_BIT-1)/2) begin
                        clk_count <= 0;
                        state <= DATA;
                    end else clk_count <= clk_count + 1;
                end

                DATA: begin
                    if (clk_count < CLKS_PER_BIT - 1) clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        rx_frame[bit_index] <= rx_serial;
                        if (bit_index < 8) bit_index <= bit_index + 1;
                        else state <= STOP;
                    end
                end

                STOP: begin
                    if (clk_count < CLKS_PER_BIT - 1) clk_count <= clk_count + 1;
                    else begin
                        rx_data <= rx_frame[7:0];
                        // Parity check: XOR of data bits vs the 9th received bit
                        parity_error <= (rx_frame[8] !== ^rx_frame[7:0]);
                        rx_done <= 1'b1;
                        state <= CLEANUP;
                    end
                end

                CLEANUP: begin
                    rx_done <= 1'b0;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule