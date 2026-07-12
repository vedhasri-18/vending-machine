`timescale 1ns/1ps

module tb_vending_machine;

    reg clk, rst, coin5, coin10;
    wire dispense, ret5;

    // Instantiate DUT (Device Under Test)
    vending_machine DUT (
        .clk(clk),
        .rst(rst),
        .coin5(coin5),
        .coin10(coin10),
        .dispense(dispense),
        .ret5(ret5)
    );

    // Clock generation: 10ns period
    always #5 clk = ~clk;

    // Waveform dump for GTKWave
    initial begin
        $dumpfile("vending_machine.vcd");
        $dumpvars(0, tb_vending_machine);
    end

    initial begin
        // Init
        clk = 0; rst = 1; coin5 = 0; coin10 = 0;
        @(posedge clk); @(posedge clk);
        rst = 0;

        $display("\n---- TEST 1: 5 + 5 + 5 = 15 (exact change) ----");
        insert_coin5();
        insert_coin5();
        insert_coin5();
        @(posedge clk);

        $display("\n---- TEST 2: 10 + 5 = 15 (exact change) ----");
        insert_coin10();
        insert_coin5();
        @(posedge clk);

        $display("\n---- TEST 3: 5 + 10 = 15 (exact change) ----");
        insert_coin5();
        insert_coin10();
        @(posedge clk);

        $display("\n---- TEST 4: 10 + 10 = 20 (overpay, expect change) ----");
        insert_coin10();
        insert_coin10();
        @(posedge clk);

        $display("\n---- TEST 5: reset mid-transaction ----");
        insert_coin5();
        rst = 1;
        @(posedge clk);
        rst = 0;
        @(posedge clk);

        $display("\nAll tests completed.");
        #20;
        $finish;
    end

    // Monitor every state change
    always @(posedge clk) begin
        $display("time=%0t | state=%b | coin5=%b coin10=%b | dispense=%b ret5=%b",
                  $time, DUT.state, coin5, coin10, dispense, ret5);
    end

    // Tasks to pulse a coin input for one clock cycle
    task insert_coin5;
        begin
            @(posedge clk);
            coin5 = 1;
            @(posedge clk);
            coin5 = 0;
        end
    endtask

    task insert_coin10;
        begin
            @(posedge clk);
            coin10 = 1;
            @(posedge clk);
            coin10 = 0;
        end
    endtask

endmodule
