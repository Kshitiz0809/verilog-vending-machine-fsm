// Testbench for vending_machine
`timescale 1ns / 1ps

module vending_machine_tb;

    localparam PRICE = 30;

    reg clk, rst_n;
    reg nickel_in, dime_in, quarter_in;
    wire dispense;
    wire [5:0] change_cents;

    integer errors = 0;

    vending_machine #(.PRICE(PRICE)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .nickel_in(nickel_in),
        .dime_in(dime_in),
        .quarter_in(quarter_in),
        .dispense(dispense),
        .change_cents(change_cents)
    );

    always #5 clk = ~clk;

    task insert_nickel;  begin @(negedge clk); nickel_in=1;  @(negedge clk); nickel_in=0;  end endtask
    task insert_dime;    begin @(negedge clk); dime_in=1;    @(negedge clk); dime_in=0;    end endtask
    task insert_quarter; begin @(negedge clk); quarter_in=1; @(negedge clk); quarter_in=0; end endtask

    task expect_dispense(input exp_dispense, input [5:0] exp_change, input [511:0] label);
        begin
            if (dispense !== exp_dispense || (exp_dispense && change_cents !== exp_change)) begin
                errors = errors + 1;
                $display("FAIL [%0s]: dispense=%0b change=%0d (expected dispense=%0b change=%0d)",
                          label, dispense, change_cents, exp_dispense, exp_change);
            end else begin
                $display("PASS [%0s]: dispense=%0b change=%0d", label, dispense, change_cents);
            end
        end
    endtask

    initial begin
        $dumpfile("vending_machine_tb.vcd");
        $dumpvars(0, vending_machine_tb);

        clk = 0; rst_n = 0;
        nickel_in = 0; dime_in = 0; quarter_in = 0;

        @(negedge clk);
        rst_n = 1;

        // Exact change: quarter + nickel = 30
        insert_quarter();
        expect_dispense(1'b0, 6'd0, "after quarter (25c, no dispense yet)");
        insert_nickel();
        expect_dispense(1'b1, 6'd0, "quarter+nickel=30 exact change");

        // Overpay: 3 dimes = 30 exact
        insert_dime(); insert_dime(); insert_dime();
        expect_dispense(1'b1, 6'd0, "3 dimes=30 exact change");

        // Overpay: quarter + quarter = 50, expect change 20
        insert_quarter();
        expect_dispense(1'b0, 6'd0, "after 1st quarter of 2 (25c)");
        insert_quarter();
        expect_dispense(1'b1, 6'd20, "2 quarters=50 -> change 20");

        // Partial insert then reset should clear running total
        insert_dime();
        expect_dispense(1'b0, 6'd0, "single dime, no dispense");
        @(negedge clk);
        rst_n = 0;
        @(negedge clk);
        rst_n = 1;
        insert_dime(); insert_dime();
        expect_dispense(1'b0, 6'd0, "after reset, 2 dimes=20, not enough yet");
        insert_dime();
        expect_dispense(1'b1, 6'd0, "3rd dime after reset completes 30");

        if (errors == 0)
            $display("\nALL TESTS PASSED");
        else
            $display("\n%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
