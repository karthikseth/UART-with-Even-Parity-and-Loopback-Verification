module uart_tx #(
    parameter CLKS_PER_BIT = 868
)(
    input  logic       clk,
    input  logic       rst_n,
    input  logic [7:0] tx_data,
    input  logic       tx_start,
    output logic       tx_done,
    output logic       tx_serial
);
    typedef enum logic [2:0] {IDLE, START, DATA, STOP, CLEANUP} state_t;
    state_t state;

    logic [15:0] clk_count;
    logic [3:0]  bit_index; // Increased to 4 bits to count to 9
    logic [8:0]  tx_frame;  // 8 bits data + 1 bit parity

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            tx_serial <= 1'b1;
            tx_done <= 1'b0;
            clk_count <= 0;
        end else begin
            case (state)
                IDLE: begin
                    tx_done <= 1'b0;
                    tx_serial <= 1'b1;
                    clk_count <= 0;
                    bit_index <= 0;
                    if (tx_start) begin
                        tx_frame <= {^tx_data, tx_data}; // Even Parity + Data
                        state <= START;
                    end
                end

                START: begin
                    tx_serial <= 1'b0;
                    if (clk_count < CLKS_PER_BIT - 1) clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        state <= DATA;
                    end
                end

                DATA: begin
                    tx_serial <= tx_frame[bit_index];
                    if (clk_count < CLKS_PER_BIT - 1) clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        if (bit_index < 8) bit_index <= bit_index + 1; // 0-7 data, 8 is parity
                        else begin
                            bit_index <= 0;
                            state <= STOP;
                        end
                    end
                end

                STOP: begin
                    tx_serial <= 1'b1;
                    if (clk_count < CLKS_PER_BIT - 1) clk_count <= clk_count + 1;
                    else begin
                        tx_done <= 1'b1;
                        state <= CLEANUP;
                    end
                end

                CLEANUP: begin
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule