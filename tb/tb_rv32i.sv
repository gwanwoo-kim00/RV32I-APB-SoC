module tb_rv32i ();

    logic clk = 0, rst = 1;
    logic [7:0] sw  = 8'd0;
    logic [7:0] led;

    always #5 clk = ~clk;

    rv32i_top DUT (.*);

    initial begin
        $dumpfile("wave.fsdb");
        $dumpvars(0, tb_rv32i);
    end

    initial begin
        #10;
        rst = 0;

        #15000;
        $finish;
    end

endmodule
