// Self-checking loopback testbench for spi_master (MOSI tied to MISO)
`timescale 1ns/1ps

module tb_spi_master;
    localparam integer DATA_WIDTH = 8;

    reg                   clk = 1'b0;
    reg                   rst_n = 1'b0;
    reg                   start = 1'b0;
    reg  [DATA_WIDTH-1:0] mosi_data = 8'h00;
    wire                  sclk, mosi, cs_n, busy, done;
    wire [DATA_WIDTH-1:0] rx_data;

    always #5 clk = ~clk;

    spi_master #(.DATA_WIDTH(DATA_WIDTH), .CLK_DIV(2)) dut (
        .clk(clk), .rst_n(rst_n), .start(start),
        .mosi_data(mosi_data), .miso(mosi),
        .sclk(sclk), .mosi(mosi), .cs_n(cs_n),
        .rx_data(rx_data), .busy(busy), .done(done)
    );

    task transfer_and_check(input [7:0] val);
        begin
            @(negedge clk);
            mosi_data = val;
            start     = 1'b1;
            @(negedge clk);
            start     = 1'b0;

            @(posedge done);
            if (rx_data !== val) begin
                $display("FAIL: expected 0x%02h, got 0x%02h", val, rx_data);
                $fatal(1);
            end
        end
    endtask

    initial begin
        $dumpfile("tb_spi_master.vcd");
        $dumpvars(0, tb_spi_master);
        #25;
        rst_n = 1'b1;
        #20;

        transfer_and_check(8'hA5);
        transfer_and_check(8'h5A);
        transfer_and_check(8'hC3);
        transfer_and_check(8'hFF);

        $display("ALL SPI MASTER TESTS PASSED");
        $finish;
    end
endmodule
