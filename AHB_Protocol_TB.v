`timescale 1ns/1ps

module tb_ahb;


reg clk;
reg rst;


ahb_top dut(

    .clk(clk),
    .rst(rst)

);


always #5 clk = ~clk;


initial
begin

    $dumpfile("dump.vcd");
    $dumpvars(0,tb_ahb);


    clk = 0;
    rst = 1;


    $display("================================");
    $display("       AHB PROTOCOL TEST");
    $display("================================");


    #20;

    rst = 0;

    $display("[%0t] Reset Released",$time);


    #200;


    $display("[%0t] Simulation Finished",$time);

    $finish;

end



initial
begin

$monitor("Time=%0t | Reset=%b | HADDR=%h | HWRITE=%b | HTRANS=%b | HSIZE=%b | HWDATA=%h | HRDATA=%h | HREADY=%b",

$time,

rst,

dut.HADDR,

dut.HWRITE,

dut.HTRANS,

dut.HSIZE,

dut.HWDATA,

dut.HRDATA,

dut.HREADY

);

end


endmodule