`timescale 1ns/1ps

module tb_serial_adder;
    reg clk = 0;
    reg rst_n = 0;
    reg [7:0] ui_in = 0;
    reg [7:0] uio_in = 0;
    wire [7:0] uo_out;

`ifdef USE_POWER_PINS
    supply1 vdd;
    supply0 vss;
`endif

    tt_um_tiny_sparse_acc_ramzxc dut (
`ifdef USE_POWER_PINS
        .VPWR(vdd), .VGND(vss),
`endif
        .clk(clk), .rst_n(rst_n), .ena(1'b1),
        .ui_in(ui_in), .uio_in(uio_in), .uo_out(uo_out),
        .uio_out(), .uio_oe()
    );

    function automatic [255:0] make_config();
        reg [255:0] cfg;
        begin
            cfg = 0;

            // A = ui_in[0] via H0[0], B = ui_in[1] via H1[0].
            // q00 = A ^ B, q01 = A & B.
            cfg[0 +: 4] = 4'h6;
            cfg[4 +: 4] = 4'h8;
            cfg[144 +: 2] = 2'd2;
            cfg[146 +: 2] = 2'd2;

            // q11 = delayed q01, so G and P & carry arrive together.
            cfg[16 +: 4] = 4'hc;
            cfg[104 +: 2] = 2'd3;

            // q22 = P & carry. q20 = q22 | q11.
            cfg[32 +: 4] = 4'h8;
            cfg[112 +: 2] = 2'd2;
            cfg[160 +: 2] = 2'd1;
            cfg[24 +: 4] = 4'he;
            cfg[156 +: 2] = 2'd3;

            // q02 = P ^ carry.
            cfg[8 +: 4] = 4'h6;
            cfg[100 +: 2] = 2'd1;
            cfg[148 +: 2] = 2'd3;

            cfg[194 +: 2] = 2'd1; // H0[1] <- q00 (P)
            cfg[198 +: 2] = 2'd2; // H1[1] <- q11 (delayed G)
            cfg[200 +: 2] = 2'd3; // H2[0] <- q22 (P & carry)
            cfg[202 +: 2] = 2'd1; // H2[1] <- q20 (carry)

            cfg[224 +: 5] = 5'd11; // V0[0] <- H1[0] (B)
            cfg[229 +: 5] = 5'd12; // V0[1] <- H1[1] (delayed G)
            cfg[234 +: 5] = 5'd11; // V1[0] <- H1[0] (B)
            cfg[239 +: 5] = 5'd1;  // V1[1] <- q01 (G)
            cfg[244 +: 5] = 5'd10; // V2[0] <- H0[1] (P)
            cfg[249 +: 5] = 5'd14; // V2[1] <- H2[1] (carry)
            make_config = cfg;
        end
    endfunction

    localparam [255:0] CONFIG = make_config();
    integer half_period = 25;
    integer count = 0;
    reg smoke = 0;

    task automatic tick;
        begin
            #(half_period) clk = 1;
            #(half_period) clk = 0;
        end
    endtask

    task automatic check_word(
        input reg [7:0] a, b,
        input reg carry_in,
        input reg prime_carry,
        input reg print_result
    );
        reg [8:0] expected, actual;
        reg [1:0] step_expected;
        reg carry;
        integer bit_index;
        begin
            expected = {1'b0, a} + {1'b0, b} + {8'b0, carry_in};
            carry = carry_in;

            // A=B=0 or A=B=1 deterministically seeds the internal carry.
            if (prime_carry) begin
                ui_in[1:0] = {carry_in, carry_in};
                tick();
                tick();
            end

            for (bit_index = 0; bit_index < 8; bit_index++) begin
                ui_in[1:0] = {b[bit_index], a[bit_index]};
                tick();
                if (uo_out[6] !== carry)
                    $fatal(1, "carry into bit %0d: %h + %h + %b got %b expected %b",
                           bit_index, a, b, carry_in, uo_out[6], carry);

                step_expected = {1'b0, a[bit_index]} + {1'b0, b[bit_index]} + {1'b0, carry};
                tick();
                actual[bit_index] = uo_out[2];
                if (actual[bit_index] !== step_expected[0])
                    $fatal(1, "sum bit %0d: %h + %h + %b got %b expected %b",
                           bit_index, a, b, carry_in, actual[bit_index], step_expected[0]);
                carry = step_expected[1];
            end
            tick();
            actual[8] = uo_out[6];
            if (actual !== expected)
                $fatal(1, "%h + %h + %b got %h expected %h", a, b, carry_in, actual, expected);
            if (print_result)
                $display("%02h + %02h + %b = %03h", a, b, carry_in, actual);
            count++;
        end
    endtask

    integer a, b, cin, nibble;
    initial begin
        if ($value$plusargs("half_period=%d", half_period)) begin end
        smoke = $test$plusargs("smoke");
        $display("bitstream=%064h clock_period_ns=%0d", CONFIG, 2 * half_period);
        tick();
        rst_n = 1;
        for (nibble = 63; nibble >= 0; nibble--) begin
            uio_in = {4'b0001, CONFIG[4 * nibble +: 4]};
            tick();
        end
        uio_in = 0; // Run mode, output bank 0.

        check_word(8'hff, 8'h01, 1'b0, 1'b0, 1'b1);
        check_word(8'ha5, 8'h5a, 1'b0, 1'b1, 1'b1);
        check_word(8'hff, 8'hff, 1'b1, 1'b1, 1'b1);
        if (!smoke)
            for (cin = 0; cin < 2; cin++)
                for (a = 0; a < 256; a++)
                    for (b = 0; b < 256; b++)
                        check_word(a[7:0], b[7:0], cin[0], 1'b1, 1'b0);

        $display("PASS %0d additions, one configuration load", count);
        $finish;
    end
endmodule
