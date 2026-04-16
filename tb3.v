`timescale 1ns/1ps

module tb3;
    reg clk;
    reg reset;


    dut dut_instance(
        .clk(clk),
        .reset(reset)
    );

    initial clk = 0;
    always #10 clk = ~clk;

    initial begin
        reset = 1;
        clk = 0;
        
        // 0: addi x1, x0, 0       (0x00000093)
        dut_instance.CPU.IMEM.b0[0]=8'h93; dut_instance.CPU.IMEM.b1[0]=8'h00; dut_instance.CPU.IMEM.b2[0]=8'h00; dut_instance.CPU.IMEM.b3[0]=8'h00;
        // 1: addi x2, x0, 1       (0x00100113)
        dut_instance.CPU.IMEM.b0[1]=8'h13; dut_instance.CPU.IMEM.b1[1]=8'h01; dut_instance.CPU.IMEM.b2[1]=8'h10; dut_instance.CPU.IMEM.b3[1]=8'h00;
        // 2: addi x3, x0, 10      (0x00A00193)
        dut_instance.CPU.IMEM.b0[2]=8'h93; dut_instance.CPU.IMEM.b1[2]=8'h01; dut_instance.CPU.IMEM.b2[2]=8'ha0; dut_instance.CPU.IMEM.b3[2]=8'h00;
        
        // --- LOOP START ---
        // 3: add x4, x1, x2       (0x00208233)
        dut_instance.CPU.IMEM.b0[3]=8'h33; dut_instance.CPU.IMEM.b1[3]=8'h82; dut_instance.CPU.IMEM.b2[3]=8'h20; dut_instance.CPU.IMEM.b3[3]=8'h00;
        // 4: add x1, x2, x0       (0x000100B3)
        dut_instance.CPU.IMEM.b0[4]=8'hb3; dut_instance.CPU.IMEM.b1[4]=8'h00; dut_instance.CPU.IMEM.b2[4]=8'h01; dut_instance.CPU.IMEM.b3[4]=8'h00;
        // 5: add x2, x4, x0       (0x00020133)
        dut_instance.CPU.IMEM.b0[5]=8'h33; dut_instance.CPU.IMEM.b1[5]=8'h01; dut_instance.CPU.IMEM.b2[5]=8'h02; dut_instance.CPU.IMEM.b3[5]=8'h00;
        // 6: addi x3, x3, -1      (0xFFF18193)
        dut_instance.CPU.IMEM.b0[6]=8'h93; dut_instance.CPU.IMEM.b1[6]=8'h81; dut_instance.CPU.IMEM.b2[6]=8'hf1; dut_instance.CPU.IMEM.b3[6]=8'hff;
        // 7: bne x3, x0, loop     (0xFE0198E3) -> Branch back -16 bytes (to inst 3)
        dut_instance.CPU.IMEM.b0[7]=8'he3; dut_instance.CPU.IMEM.b1[7]=8'h98; dut_instance.CPU.IMEM.b2[7]=8'h01; dut_instance.CPU.IMEM.b3[7]=8'hfe;

        #15 reset = 0;

        // Loop is 5 instructions, runs 10 times = 50 cycles + 3 init cycles
        // Wait long enough for complete execution (~1200 ns)
        #1500 

        $display("\n================ Program 3 Results ================");
        $display("| %-8s | %-14s | %-14s |", "Register", "Expected Value", "Observed Value");
        $display("|----------|----------------|----------------|");
        $display("| %-8s | %-14d | %-14d |", "x1", 55, dut_instance.CPU.regfie.reg_file[1]);
        $display("| %-8s | %-14d | %-14d |", "x2", 89, dut_instance.CPU.regfie.reg_file[2]);
        $display("| %-8s | %-14d | %-14d |", "x3", 0, dut_instance.CPU.regfie.reg_file[3]);
        $display("| %-8s | %-14d | %-14d |", "x4", 89, dut_instance.CPU.regfie.reg_file[4]);
        $display("===================================================\n");
        $finish;
    end
endmodule