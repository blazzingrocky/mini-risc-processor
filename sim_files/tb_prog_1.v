`timescale 1ns / 1ps

module tb_top_all_inst;

    reg clk;
    reg rst;
    reg display_select;
    wire [15:0] led;

    // Instantiate DUT
    top_all_inst DUT (
        .clk(clk),
        .rst(rst),
        .display_select(display_select),
        .led(led)
    );

    // Generate 100 MHz clock (10 ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // Toggle every 5 ns
    end

    // Main test sequence
    initial begin
        // Initialize
        rst = 0;
        display_select = 0;

        // Apply reset pulse
        rst = 1;  // Start execution
        #20 rst = 0;


        // Run for a while (you can adjust this based on your slow_clk divider)
        repeat (1000) begin
            @(posedge DUT.U9.clk_out);  // Wait for slow clock edge
            print_status();
        end

        // Display final result
        $display("=======================================================");
        $display("Simulation complete at time %0t", $time);
        $display("LED Output (R2 value) = %0d (hex = %h) and value of R5 = %0d", DUT.display_output, DUT.display_output,DUT.U2.U1.R[5]);
        $display("=======================================================");

        #50 
         rst = 1;  // Start execution
        #20 rst = 0;


        // Run for a while (you can adjust this based on your slow_clk divider)
        repeat (1000) begin
            @(posedge DUT.U9.clk_out);  // Wait for slow clock edge
            print_status();
        end

        // Display final result
        $display("=======================================================");
        $display("Simulation complete at time %0t", $time);
        $display("LED Output (R3 value) = %0d (hex = %h)", $signed(DUT.display_output), DUT.display_output);
        $display("=======================================================");

    end

    // Debug printing task
    task print_status;
        begin
            $display("Time=%0t | slow_clk=%b | PC=%0d | R3=%h | R2=%h | R5 =%d | R6=%d | R7 = %h | LED=%h | State=%b",
                $time,
                DUT.U9.clk_out,
                DUT.pc,
                DUT.U2.U1.R[3],
                DUT.U2.U1.R[2],
                DUT.U2.U1.R[5],
                DUT.U2.U1.R[6],
                DUT.U2.U1.R[7],
                DUT.led,
                DUT.state
            );
        end
    endtask

endmodule
