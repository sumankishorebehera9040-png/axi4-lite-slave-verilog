module axi4_lite_slave (
    input clk, reset,
    // Write Address Channel
    input [31:0] awaddr, input awvalid, output reg awready,
    // Write Data Channel
    input [31:0] wdata, input wvalid, output reg wready,
    // Write Response Channel
    output reg [1:0] bresp, output reg bvalid, input bready,
    // Read Address Channel
    input [31:0] araddr, input arvalid, output reg arready,
    // Read Data Channel
    output reg [31:0] rdata, output reg [1:0] rresp, output reg rvalid, input rready,
    // User Logic (Example: 4 Registers)
    output reg [31:0] reg0, reg1, reg2, reg3
);
    // Write Logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            awready <= 1; wready <= 1; bvalid <= 0;
        end else begin
            if (awvalid && wvalid && awready && wready) begin
                awready <= 0; wready <= 0; bvalid <= 1; bresp <= 2'b00; // OKAY
                case(awaddr[3:2])
                    2'b00: reg0 <= wdata;
                    2'b01: reg1 <= wdata;
                    2'b10: reg2 <= wdata;
                    2'b11: reg3 <= wdata;
                endcase
            end
            if (bvalid && bready) begin
                bvalid <= 0; awready <= 1; wready <= 1;
            end
        end
    end

    // Read Logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            arready <= 1; rvalid <= 0;
        end else begin
            if (arvalid && arready) begin
                arready <= 0; rvalid <= 1; rresp <= 2'b00; // OKAY
                case(araddr[3:2])
                    2'b00: rdata <= reg0;
                    2'b01: rdata <= reg1;
                    2'b10: rdata <= reg2;
                    2'b11: rdata <= reg3;
                endcase
            end
            if (rvalid && rready) begin
                rvalid <= 0; arready <= 1;
            end
        end
    end
endmodule
