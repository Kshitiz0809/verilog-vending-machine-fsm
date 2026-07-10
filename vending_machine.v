// Vending Machine Controller
// Week 3 project: finite state machine practice.
//
// Accepts nickel (5c), dime (10c) and quarter (25c) coin pulses.
// Item price is PRICE cents. Once the running total reaches or exceeds
// PRICE, the machine dispenses the item for one clock cycle and returns
// any overpayment as change_cents.
//
// The FSM state register holds the amount collected so far (in cents),
// which doubles as a natural, easy-to-read set of states.

module vending_machine #(
    parameter PRICE = 30 // item price in cents
) (
    input  wire       clk,
    input  wire       rst_n,       // active-low synchronous reset
    input  wire       nickel_in,   // 5 cent coin inserted (pulse)
    input  wire       dime_in,     // 10 cent coin inserted (pulse)
    input  wire       quarter_in,  // 25 cent coin inserted (pulse)
    output reg        dispense,    // pulses high for 1 cycle when item is released
    output reg  [5:0] change_cents // valid the same cycle as dispense
);

    localparam [5:0] S_IDLE = 6'd0; // reset / no money state

    reg [5:0] state, next_state;
    reg [5:0] coin_value, total;
    reg       next_dispense;
    reg [5:0] next_change;

    // Next-state and output logic
    always @(*) begin
        coin_value = nickel_in  ? 6'd5  :
                     dime_in    ? 6'd10 :
                     quarter_in ? 6'd25 : 6'd0;

        total = state + coin_value;

        next_state    = state;
        next_dispense = 1'b0;
        next_change   = 6'd0;

        if (coin_value != 6'd0) begin
            if (total >= PRICE) begin
                next_state    = S_IDLE;
                next_dispense = 1'b1;
                next_change   = total - PRICE;
            end else begin
                next_state = total;
            end
        end
    end

    // State register
    always @(posedge clk) begin
        if (!rst_n) begin
            state        <= S_IDLE;
            dispense     <= 1'b0;
            change_cents <= 6'd0;
        end else begin
            state        <= next_state;
            dispense     <= next_dispense;
            change_cents <= next_change;
        end
    end

endmodule
