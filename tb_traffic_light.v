verilog
`timescale 1ns/1ps

module tb_traffic_light;

    reg        clk;
    reg        rst_n;
    wire [2:0] main_light;
    wire [2:0] side_light;

    traffic_light_controller uut (
        .clk        (clk),
        .rst_n      (rst_n),
        .main_light (main_light),
        .side_light (side_light)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("traffic_light.vcd");
        $dumpvars(0, tb_traffic_light);

        clk   = 0;
        rst_n = 0;

        #20 rst_n = 1;
        #350;

        $display("Simulation completed successfully.");
        $finish;
    end

    always @(posedge clk) begin
        if (rst_n && (main_light != 3'b100) && (side_light != 3'b100)) begin
            $error("SAFETY VIOLATION: Both streets active at time %0t!", $time);
        end
    end

endmodule
