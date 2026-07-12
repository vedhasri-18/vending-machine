// =====================================================================
// Module      : vending_machine
// Description : Mealy/Moore FSM based Vending Machine
//               Item price = 15 (rupees/cents/units)
//               Accepts two coin types: coin5 (5 units) and coin10 (10 units)
//               Dispenses item once inserted amount >= 15
//               Returns change (ret5 pulse) if 20 was inserted (10+10)
// =====================================================================

module vending_machine (
    input  wire clk,        // clock
    input  wire rst,        // synchronous active-high reset
    input  wire coin5,      // 1 = user inserted a 5-unit coin (pulse)
    input  wire coin10,     // 1 = user inserted a 10-unit coin (pulse)
    output reg  dispense,   // 1 = item released (1 clock pulse)
    output reg  ret5        // 1 = return 5 units change (1 clock pulse)
);

    // ---------------- State encoding ----------------
    localparam S0  = 2'b00; // 0 units inserted
    localparam S5  = 2'b01; // 5 units inserted
    localparam S10 = 2'b10; // 10 units inserted
    localparam S15 = 2'b11; // 15+ units inserted -> dispense state

    reg [1:0] state, next_state;

    // ---------------- State register ----------------
    always @(posedge clk or posedge rst) begin
        if (rst)
            state <= S0;
        else
            state <= next_state;
    end

    // ---------------- Next state logic ----------------
    always @(*) begin
        case (state)
            S0: begin
                if (coin5)       next_state = S5;
                else if (coin10) next_state = S10;
                else             next_state = S0;
            end

            S5: begin
                if (coin5)       next_state = S10;
                else if (coin10) next_state = S15;   // 5+10 = 15 -> dispense
                else             next_state = S5;
            end

            S10: begin
                if (coin5)       next_state = S15;   // 10+5 = 15 -> dispense
                else if (coin10)  next_state = S15;   // 10+10 = 20 -> dispense + change
                else             next_state = S10;
            end

            S15: next_state = S0; // after dispensing, go back to idle

            default: next_state = S0;
        endcase
    end

    // ---------------- Output logic (Moore) ----------------
    always @(*) begin
        dispense = 1'b0;
        ret5     = 1'b0;
        if (state == S15) begin
            dispense = 1'b1;
            // change is owed only if we reached S15 by 10+10 (20 units)
        end
    end

    // Extra register to remember if we overpaid (10+10) so we can flag ret5
    reg overpay;
    always @(posedge clk or posedge rst) begin
        if (rst)
            overpay <= 1'b0;
        else if (state == S10 && coin10)
            overpay <= 1'b1;      // will hit S15 with 20 units total
        else if (state == S15)
            overpay <= 1'b0;      // consumed
    end

    always @(*) begin
        if (state == S15 && overpay)
            ret5 = 1'b1;
    end

endmodule
