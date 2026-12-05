module logic_block (
    input wire clk,
    input wire rst_n,
    input wire config_en,
    input wire a,
    input wire b,
    input wire [3:0] lut_cfg,
    output reg q
);

    // Use {a, b} to read one bit from lut_cfg.
    // Capture that bit in q on the rising edge of clk.

    always @(posedge clk) begin
        if (!rst_n || config_en) begin
            q <= 0;
        end
        else begin
            q <= lut_cfg[{a, b}];
        end
    end

endmodule
