`timescale 1ns/1ps

module tb_rv32i_top;
    reg         clk;
    reg         rst_n;
    wire [31:0] pc;
    wire [31:0] instr;
    wire [31:0] dmem_addr;
    wire [31:0] dmem_wdata;
    wire        dmem_we;
    wire [31:0] dmem_rdata;

    reg [31:0] imem [0:15];
    reg [31:0] dmem [0:15];
    integer    errors = 0;

    assign instr      = imem[pc[5:2]];
    assign dmem_rdata = dmem[dmem_addr[5:2]];

    always @(posedge clk) begin
        if (dmem_we)
            dmem[dmem_addr[5:2]] <= dmem_wdata;
    end

    rv32i_top dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .pc         (pc),
        .instr      (instr),
        .dmem_addr  (dmem_addr),
        .dmem_wdata (dmem_wdata),
        .dmem_we    (dmem_we),
        .dmem_rdata (dmem_rdata)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("rv32i_top.vcd");
        $dumpvars(0, tb_rv32i_top);

        // Mini RV32I Program:
        // 0x00: addi x1, x0, 5        -> x1 = 5
        // 0x04: addi x2, x0, 7        -> x2 = 7
        // 0x08: add  x3, x1, x2       -> x3 = 12
        // 0x0C: sw   x3, 0(x0)        -> dmem[0] = 12
        // 0x10: lw   x4, 0(x0)        -> x4 = 12
        // 0x14: beq  x3, x4, +8       -> taken! skip next instr
        // 0x18: addi x5, x0, 99       -> skipped (x5 stays 0)
        // 0x1C: sub  x6, x4, x1       -> x6 = 7
        imem[0] = 32'h00500093; // addi x1, x0, 5
        imem[1] = 32'h00700113; // addi x2, x0, 7
        imem[2] = 32'h002081b3; // add  x3, x1, x2
        imem[3] = 32'h00302023; // sw   x3, 0(x0)
        imem[4] = 32'h00002203; // lw   x4, 0(x0)
        imem[5] = 32'h00418463; // beq  x3, x4, +8
        imem[6] = 32'h06300293; // addi x5, x0, 99 (skipped)
        imem[7] = 32'h40120333; // sub  x6, x4, x1
        imem[8] = 32'h00000013; // nop (addi x0, x0, 0)

        dmem[0] = 32'd0;
        dut.u_rf.regs[5] = 32'd0;

        rst_n = 0;
        repeat (2) @(posedge clk);
        rst_n = 1;

        repeat (10) @(posedge clk);

        if (dut.u_rf.regs[1] !== 32'd5)  begin $display("FAIL: x1=%0d", dut.u_rf.regs[1]); errors = errors + 1; end
        if (dut.u_rf.regs[2] !== 32'd7)  begin $display("FAIL: x2=%0d", dut.u_rf.regs[2]); errors = errors + 1; end
        if (dut.u_rf.regs[3] !== 32'd12) begin $display("FAIL: x3=%0d", dut.u_rf.regs[3]); errors = errors + 1; end
        if (dmem[0]          !== 32'd12) begin $display("FAIL: dmem[0]=%0d", dmem[0]); errors = errors + 1; end
        if (dut.u_rf.regs[4] !== 32'd12) begin $display("FAIL: x4=%0d", dut.u_rf.regs[4]); errors = errors + 1; end
        if (dut.u_rf.regs[5] !== 32'd0)  begin $display("FAIL: x5=%0d (branch failed!)", dut.u_rf.regs[5]); errors = errors + 1; end
        if (dut.u_rf.regs[6] !== 32'd7)  begin $display("FAIL: x6=%0d", dut.u_rf.regs[6]); errors = errors + 1; end

        if (errors == 0)
            $display("\n=== ALL RV32I MINI CORE TESTS PASSED (0 errors) ===");
        else
            $display("\n=== RV32I MINI CORE TESTS FAILED (%0d errors) ===", errors);
        $finish;
    end
endmodule
