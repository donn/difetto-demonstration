// Adapted from PicoSoC
/*
 *  PicoSoC - A simple example SoC using PicoRV32
 *
 *  Copyright (C) 2017  Claire Xenia Wolf <claire@yosyshq.com>
 *
 *  Permission to use, copy, modify, and/or distribute this software for any
 *  purpose with or without fee is hereby granted, provided that the above
 *  copyright notice and this permission notice appear in all copies.
 *
 *  THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
 *  WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
 *  MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
 *  ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
 *  WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
 *  ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
 *  OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
 *
 */

`default_nettype none

module chip_core #(
    parameter NUM_INPUT_PADS,
    parameter NUM_BIDIR_PADS,
    parameter NUM_ANALOG_PADS
    )(
    `ifdef USE_POWER_PINS
    inout  wire VDD,
    inout  wire VSS,
    `endif
    
    input  wire clk,       // clock
    input  wire rst_n,     // reset (active low)
    
    input  wire [NUM_INPUT_PADS-1:0] input_in,   // Input value
    output wire [NUM_INPUT_PADS-1:0] input_pu,   // Pull-up
    output wire [NUM_INPUT_PADS-1:0] input_pd,   // Pull-down

    input  wire [NUM_BIDIR_PADS-1:0] bidir_in,   // Input value
    output wire [NUM_BIDIR_PADS-1:0] bidir_out,  // Output value
    output wire [NUM_BIDIR_PADS-1:0] bidir_oe,   // Output enable
    output wire [NUM_BIDIR_PADS-1:0] bidir_cs,   // Input type (0=CMOS Buffer, 1=Schmitt Trigger)
    output wire [NUM_BIDIR_PADS-1:0] bidir_sl,   // Slew rate (0=fast, 1=slow)
    output wire [NUM_BIDIR_PADS-1:0] bidir_ie,   // Input enable
    output wire [NUM_BIDIR_PADS-1:0] bidir_pu,   // Pull-up
    output wire [NUM_BIDIR_PADS-1:0] bidir_pd,   // Pull-down

    inout  wire [NUM_ANALOG_PADS-1:0] analog  // Analog
);

    // See here for usage: https://gf180mcu-pdk.readthedocs.io/en/latest/IPs/IO/gf180mcu_fd_io/digital.html
    
    // Disable pull-up and pull-down for input
    assign input_pu = '0;
    assign input_pd = '0;

    // Set the bidir as output except bits 3-0 and bit 4 (ser_rx)
    wire[3:0] flash_io_oe;

    localparam ESSENTIAL_PADS = 12;
    localparam LEFTOVER_PADS = NUM_BIDIR_PADS - ESSENTIAL_PADS;
    assign bidir_oe = {
        {(LEFTOVER_PADS){1'b1}}, // leftover gpio outputs
        1'b1, // 11: tap_tdo
        1'b0, // 10: tap_tdi
        1'b0, // 9: tap_tms
        1'b0, // 8:  tap_tck
        1'b1, // 7:  flash_csb
        1'b1, // 6:  flash_clk
        1'b1, // 5:  ser_tx
        1'b0, // 4:  ser_rx
        flash_io_oe // 0-3
    };
    assign bidir_cs = '0;
    assign bidir_sl = '0;
    assign bidir_ie = ~bidir_oe;
    assign bidir_pu = '0;
    assign bidir_pd = '0;

    wire        iomem_valid;
    reg         iomem_ready;
    wire [3:0]  iomem_wstrb;
    wire [31:0] iomem_addr;
    wire [31:0] iomem_wdata;
    reg  [31:0] iomem_rdata;

    reg [31:0] gpio;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            gpio <= 0;
        end else begin
            iomem_ready <= 0;
            if (iomem_valid && !iomem_ready && iomem_addr[31:24] == 8'h 03) begin
                iomem_ready <= 1;
                iomem_rdata <= gpio;
                if (iomem_wstrb[0]) gpio[ 7: 0] <= iomem_wdata[ 7: 0];
                if (iomem_wstrb[1]) gpio[15: 8] <= iomem_wdata[15: 8];
                if (iomem_wstrb[2]) gpio[23:16] <= iomem_wdata[23:16];
                if (iomem_wstrb[3]) gpio[31:24] <= iomem_wdata[31:24];
            end
        end
    end

    wire[3:0] flash_io_di;
    wire[3:0] flash_io_do;


    assign bidir_out[3:0] = flash_io_do;
    assign flash_io_di = bidir_in[3:0];

    wire ser_rx, ser_tx;
    assign ser_rx = bidir_in[4];
    assign bidir_out[4] = 1'b0; // dummy
    assign bidir_out[5] = ser_tx;

    wire flash_csb, flash_clk;
    assign bidir_out[6] = flash_csb;
    assign bidir_out[7] = flash_clk;
    
    wire tap_tck, tap_tms, tap_tdi, tap_tdo;
    assign tap_tck = bidir_in[8];
    assign tap_tms = bidir_in[9];
    assign tap_tdi = bidir_in[10];
    assign bidir_out[10:8] = 3'b0;
    assign bidir_out[11] = tap_tdo;

    // assign bidir_out[NUM_BIDIR_PADS-1:ESSENTIAL_PADS] = gpio;
    picosoc soc (
        .clk(clk),
        .resetn(rst_n),

        .ser_tx       (ser_tx      ),
        .ser_rx       (ser_rx      ),

        .flash_csb    (flash_csb   ),
        .flash_clk    (flash_clk   ),

        .flash_io0_oe (flash_io_oe[0]),
        .flash_io1_oe (flash_io_oe[1]),
        .flash_io2_oe (flash_io_oe[2]),
        .flash_io3_oe (flash_io_oe[3]),

        .flash_io0_do (flash_io_do[0]),
        .flash_io1_do (flash_io_do[1]),
        .flash_io2_do (flash_io_do[2]),
        .flash_io3_do (flash_io_do[3]),

        .flash_io0_di (flash_io_di[0]),
        .flash_io1_di (flash_io_di[1]),
        .flash_io2_di (flash_io_di[2]),
        .flash_io3_di (flash_io_di[3]),

        .irq_5        (1'b0        ),
        .irq_6        (1'b0        ),
        .irq_7        (1'b0        ),

        .iomem_valid  (iomem_valid ),
        .iomem_ready  (iomem_ready ),
        .iomem_wstrb  (iomem_wstrb ),
        .iomem_addr   (iomem_addr  ),
        .iomem_wdata  (iomem_wdata ),
        .iomem_rdata  (iomem_rdata ),
        
        .tap_tck(tap_tck),
        .tap_tms(tap_tms),
        .tap_tdi(tap_tdi),
        .tap_tdo(tap_tdo)
    );

endmodule

`default_nettype wire
