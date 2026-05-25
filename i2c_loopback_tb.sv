`timescale 1ns / 1ps

module i2c_loopback_tb;

    logic       clk;
    logic       reset;
    logic [7:0] sw;
    logic [4:0] btn;
    tri1        scl_bus;
    tri1        sda_bus;
    logic [6:0] seg;
    logic       dp;
    logic [3:0] an;
    logic [7:0] led;
    logic       led_15;

    i2c_top dut (
        .clk    (clk),
        .reset  (reset),
        .sw     (sw),
        .btn    (btn),
        .jb_scl (scl_bus),
        .jb_sda (sda_bus),
        .jc_scl (scl_bus),
        .jc_sda (sda_bus),
        .seg    (seg),
        .dp     (dp),
        .an     (an),
        .led    (led),
        .led_15 (led_15)
    );

    always #5 clk = ~clk;

    task automatic press_button(input int idx);
        begin
            btn[idx] = 1'b1;
            repeat (1100) @(posedge clk);
            btn[idx] = 1'b0;
            repeat (1100) @(posedge clk);
        end
    endtask

    task automatic wait_master_done;
        int cycles;
        begin
            cycles = 0;
            while (!dut.master_done && (cycles < 100000)) begin
                @(posedge clk);
                cycles++;
            end

            if (cycles == 100000) begin
                $fatal(1, "Timeout waiting for master_done");
            end

            @(posedge clk);
        end
    endtask

    initial begin
        clk   = 1'b0;
        reset = 1'b1;
        sw    = 8'h00;
        btn   = 5'b0;

        repeat (10) @(posedge clk);
        reset = 1'b0;
        repeat (20) @(posedge clk);

        sw = 8'hA5;
        press_button(3); // btn_r -> write mode
        press_button(4); // btn_c -> start
        wait_master_done();

        if (led !== 8'hA5) begin
            $fatal(1, "Write transaction failed: led=%02h", led);
        end

        if (dut.slave_ack !== 1'b0) begin
            $fatal(1, "Expected ACK after write, slave_ack=%0b", dut.slave_ack);
        end

        press_button(2); // btn_l -> read mode
        press_button(4); // btn_c -> start
        wait_master_done();

        if (dut.rx_data !== 8'hA5) begin
            $fatal(1, "Read transaction failed: rx_data=%02h", dut.rx_data);
        end

        if (dut.master_ack !== 1'b1) begin
            $fatal(1, "Expected master NACK after single-byte read, master_ack=%0b", dut.master_ack);
        end

        $display("PASS: write/read loopback completed, led=%02h rx_data=%02h", led, dut.rx_data);
        $finish;
    end

endmodule
