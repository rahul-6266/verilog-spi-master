// Synthesizable Parameterized SPI Master (Mode 0: CPOL=0, CPHA=0)
`timescale 1ns/1ps

module spi_master #(
    parameter integer DATA_WIDTH = 8,
    parameter integer CLK_DIV    = 4
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  start,
    input  wire [DATA_WIDTH-1:0] mosi_data,
    input  wire                  miso,
    output reg                   sclk,
    output reg                   mosi,
    output reg                   cs_n,
    output reg  [DATA_WIDTH-1:0] rx_data,
    output reg                   busy,
    output reg                   done
);
    localparam [1:0] IDLE     = 2'd0,
                     TRANSFER = 2'd1,
                     FINISH   = 2'd2;

    reg [1:0]            state;
    reg [31:0]           div_cnt;
    reg [15:0]           bit_cnt;
    reg [DATA_WIDTH-1:0] tx_shift;
    reg [DATA_WIDTH-1:0] rx_shift;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state    <= IDLE;
            div_cnt  <= 32'd0;
            bit_cnt  <= 16'd0;
            tx_shift <= {DATA_WIDTH{1'b0}};
            rx_shift <= {DATA_WIDTH{1'b0}};
            sclk     <= 1'b0;
            mosi     <= 1'b0;
            cs_n     <= 1'b1;
            rx_data  <= {DATA_WIDTH{1'b0}};
            busy     <= 1'b0;
            done     <= 1'b0;
        end else begin
            done <= 1'b0;
            case (state)
                IDLE: begin
                    sclk    <= 1'b0;
                    cs_n    <= 1'b1;
                    div_cnt <= 32'd0;
                    bit_cnt <= DATA_WIDTH[15:0];
                    if (start) begin
                        tx_shift <= mosi_data;
                        mosi     <= mosi_data[DATA_WIDTH-1];
                        cs_n     <= 1'b0;
                        busy     <= 1'b1;
                        state    <= TRANSFER;
                    end else begin
                        busy <= 1'b0;
                    end
                end

                TRANSFER: begin
                    if (div_cnt == CLK_DIV - 1) begin
                        div_cnt <= 32'd0;
                        sclk    <= ~sclk;
                        if (sclk == 1'b0) begin
                            rx_shift <= {rx_shift[DATA_WIDTH-2:0], miso};
                        end else begin
                            if (bit_cnt == 16'd1) begin
                                state <= FINISH;
                            end else begin
                                bit_cnt  <= bit_cnt - 16'd1;
                                tx_shift <= {tx_shift[DATA_WIDTH-2:0], 1'b0};
                                mosi     <= tx_shift[DATA_WIDTH-2];
                            end
                        end
                    end else begin
                        div_cnt <= div_cnt + 32'd1;
                    end
                end

                FINISH: begin
                    sclk    <= 1'b0;
                    cs_n    <= 1'b1;
                    rx_data <= rx_shift;
                    busy    <= 1'b0;
                    done    <= 1'b1;
                    state   <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
