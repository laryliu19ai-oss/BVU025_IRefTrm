// =============================================================================
// File Name   : tb_bvu025_dig_top.sv
// Description : Testbench to verify BVU025_DIG_TOP with 8-step SAR trim.
// =============================================================================

`timescale 1ns/1ps

module tb_bvu025_dig_top;

    // Power and reset signals
    real tb_VIN;
    reg tb_dVdd_reg;
    reg tb_UVLO_reg;
    always @(tb_clk_6M) begin
        tb_dVdd_reg = (tb_VIN >= 2.0);
        tb_UVLO_reg = (tb_VIN < 2.7);
    end

    wire dVdd_conn = tb_dVdd_reg;
    wire dVss_conn = 1'b0;
    wire PSUB_conn = 1'b0;
    wire tb_UVLO   = tb_UVLO_reg;

    // Clock generator (6MHz -> ~166.67ns period)
    reg tb_clk_6M;
    initial begin
        tb_clk_6M = 0;
        forever #83.333 tb_clk_6M = ~tb_clk_6M;
    end

    // I2C SCL/SDA lines
    reg tb_SCL;
    reg tb_SDA_reg;
    tri1 tb_sda_net;
    assign tb_sda_net = tb_SDA_reg;

    // Connections between DIG_TOP and ANA
    wire [2:0] RgBlkSel;
    wire RgTestMode;
    wire [3:0] RgTestStep;
    wire [5:0] NvTrmIRef;
    wire ck_SDA_OUT;
    wire ck_SCL_IN;
    wire ck_SDA_IN;
    wire d_SAR_SIG;

    reg sar_clk_en;
    reg sar_clk_set;

    wire scl_pad_conn = sar_clk_en ? sar_clk_set : tb_SCL;
    wire sda_pad_conn;
    tranif0 (sda_pad_conn, tb_sda_net, sar_clk_en);

    // Instantiate ANA module (behaves as the analog circuit front-end)
    BVU025_ANA #(
        .TARGET_TRIM_CODE(6'h1A)
    ) ana_inst (
        .SCL_pad(scl_pad_conn),
        .SDA_pad(sda_pad_conn),
        .VIN(tb_VIN),
        .RgTestMode(RgTestMode),
        .RgTestStep(RgTestStep),
        .RgBlkSel(RgBlkSel),
        .ck_SCL_IN(ck_SCL_IN),
        .ck_SDA_IN(ck_SDA_IN),
        .ck_SDA_OUT(ck_SDA_OUT),
        .NvTrmIRef(NvTrmIRef),
        .d_SAR_SIG(d_SAR_SIG)
    );

    // eFUSE Interface connections
    wire [6:0] rgADDR;
    wire [7:0] rgDIN;
    wire rgEFuseEn;
    wire rgIFUSE;
    wire rgMGN;
    wire rgWREn;
    wire [7:0] adDOUT;
    wire qsAIO;

    // Instantiate real EFUSE model from Fig 2 & Fig 3
    eFuse1024bits_TopLV3_A01 efuse_inst (
        .DO(adDOUT),
        .Gnd(dVss_conn),
        .Sub(PSUB_conn),
        .Vdd(dVdd_conn),
        .qsAIO(qsAIO),
        .A(rgADDR),
        .DI(rgDIN),
        .EN(rgEFuseEn),
        .Ifuse(rgIFUSE),
        .MGN(rgMGN),
        .WR(rgWREn)
    );

    // Other top-level connections
    reg tb_OtWarn;
    reg tb_OtShdn;
    reg tb_SysMon;
    reg tb_SysWarn;
    reg tb_PokOv;
    reg tb_AvinOv;
    reg tb_VoutLowAll;

    // Instantiation of DUT (top-level digital shell using original BVU025_DIG_TOP)
    BVU025_DIG_TOP dut (
        `ifdef COSIM
        .PSUB(PSUB_conn),
        .dVdd(dVdd_conn),
        .dVss(dVss_conn),
        `endif
        .adDOUT(adDOUT),
        .ck_6M(tb_clk_6M),
        .ck_SCL_IN(ck_SCL_IN),
        .ck_SDA_IN(ck_SDA_IN),
        .d_OtShdn(tb_OtShdn),
        .d_OtWarn(tb_OtWarn),
        .d_SAR_SIG(d_SAR_SIG),
        .d_UVLO(tb_UVLO),
        .t_AvinOv(tb_AvinOv),
        .t_PokOv(tb_PokOv),
        .t_SysMon(tb_SysMon),
        .t_SysWarn(tb_SysWarn),
        .t_VoutLowAll(tb_VoutLowAll),

        // Trim outputs
        .NvTrmIRef(NvTrmIRef),

        // Test mode configurations
        .RgBlkSel(RgBlkSel),
        .RgTestMode(RgTestMode),
        .RgTestStep(RgTestStep),

        // eFUSE outputs to EFUSE block
        .rgADDR(rgADDR),
        .rgDIN(rgDIN),
        .rgEFuseEn(rgEFuseEn),
        .rgIFUSE(rgIFUSE),
        .rgMGN(rgMGN),
        .rgWREn(rgWREn),
        .StatFuseLoad(StatFuseLoad),

        // SDAO
        .ck_SDA_OUT(ck_SDA_OUT)
    );

    // I2C Slave Address
    localparam SLAVEID_USER = 8'h94; // 7'h4A + Write 0 = 8'h94
    localparam SLAVEID_READ = 8'h95; // 7'h4A + Read 1 = 8'h95

    // Waveform dumping for local validation
    initial begin
        $dumpfile("sim.vcd");
        $dumpvars(0, tb_bvu025_dig_top);
    end

    // Diagnostic monitor to output state at startup
    initial begin
        #100;
        repeat (200) begin
            $display("[MONITOR time=%0d ns] VIN=%0.2fV, UVLO=%b, dut_d_UVLO=%b, d_UVLO_in=%b, core_d_UVLO=%b, rst_n=%b, clk=%b, state=%d",
                     $time, tb_VIN, tb_UVLO, dut.d_UVLO, dut.d_UVLO_in, dut.BVU025_DIG.d_UVLO, dut.BVU025_DIG.internal_rst_n, tb_clk_6M, dut.BVU025_DIG.efuse_state);
            #100;
        end
    end

    // Simulation Timeout (2ms)
    initial begin
        #2000000;
        $display("[TIMEOUT] Simulation hung and timed out after 2ms!");
        $finish;
    end

    // Power up VIN (0 to 3.3V in 20us)
    task power_up_vin;
        integer steps;
        begin
            tb_VIN = 0.0;
            for (steps = 0; steps <= 20; steps = steps + 1) begin
                tb_VIN = (3.3 * steps) / 20.0;
                #1000; // 1us step
            end
            tb_VIN = 3.3;
        end
    endtask

    // I2C Write byte at 2MHz (SCL high/low = 250ns)
    task i2c_write_2mhz(input [7:0] dev_addr_byte, input [7:0] reg_addr, input [7:0] data);
        integer j;
        begin
            // START Condition
            tb_SDA_reg = 1;
            tb_SCL     = 1;
            #250;
            tb_SDA_reg = 0;
            #250;
            tb_SCL     = 0;
            #250;

            // Send Device Address (8 bits)
            for (j = 7; j >= 0; j = j - 1) begin
                tb_SDA_reg = dev_addr_byte[j];
                #250;
                tb_SCL     = 1;
                #250;
                tb_SCL     = 0;
                #250;
            end

            // Wait for ACK
            tb_SDA_reg = 1'bz;
            #250;
            tb_SCL     = 1;
            #250;
            tb_SCL     = 0;
            #250;

            // Send Register Address
            for (j = 7; j >= 0; j = j - 1) begin
                tb_SDA_reg = reg_addr[j];
                #250;
                tb_SCL     = 1;
                #250;
                tb_SCL     = 0;
                #250;
            end

            // Wait for ACK
            tb_SDA_reg = 1'bz;
            #250;
            tb_SCL     = 1;
            #250;
            tb_SCL     = 0;
            #250;

            // Send Data Byte
            for (j = 7; j >= 0; j = j - 1) begin
                tb_SDA_reg = data[j];
                #250;
                tb_SCL     = 1;
                #250;
                tb_SCL     = 0;
                #250;
            end

            // Wait for ACK
            tb_SDA_reg = 1'bz;
            #250;
            tb_SCL     = 1;
            #250;
            tb_SCL     = 0;
            #250;

            // STOP Condition
            tb_SDA_reg = 0;
            #250;
            tb_SCL     = 1;
            #250;
            tb_SDA_reg = 1;
            #250;
        end
    endtask

    // Master I2C sequential write task for Test Mode Entry Command (BraveTek)
    task i2c_write_test_key_2mhz;
        integer j, b;
        reg [7:0] bytes [0:8];
        begin
            bytes[0] = 8'hF0; // First byte (Dev addr 7'h78 + write 0 = 8'hF0)
            bytes[1] = 8'h42; // 'B'
            bytes[2] = 8'h72; // 'r'
            bytes[3] = 8'h61; // 'a'
            bytes[4] = 8'h76; // 'v'
            bytes[5] = 8'h6F; // 'o'
            bytes[6] = 8'h54; // 'T'
            bytes[7] = 8'h65; // 'e'
            bytes[8] = 8'h6B; // 'k'

            // START Condition
            tb_SDA_reg = 1;
            tb_SCL     = 1;
            #250;
            tb_SDA_reg = 0;
            #250;
            tb_SCL     = 0;
            #250;

            for (b = 0; b < 9; b = b + 1) begin
                for (j = 7; j >= 0; j = j - 1) begin
                    tb_SDA_reg = bytes[b][j];
                    #250;
                    tb_SCL     = 1;
                    #250;
                    tb_SCL     = 0;
                    #250;
                end
                // Wait for ACK
                tb_SDA_reg = 1'bz;
                #250;
                tb_SCL     = 1;
                #250;
                tb_SCL     = 0;
                #250;
            end

            // STOP Condition
            tb_SDA_reg = 0;
            #250;
            tb_SCL     = 1;
            #250;
            tb_SDA_reg = 1;
            #250;
        end
    endtask

    // Master I2C read task at 2MHz (Repeated Start)
    task i2c_read_2mhz(input [7:0] dev_addr_write, input [7:0] dev_addr_read, input [7:0] reg_addr, output [7:0] read_data);
        integer j;
        reg [7:0] rdata;
        begin
            // START Condition
            tb_SDA_reg = 1;
            tb_SCL     = 1;
            #250;
            tb_SDA_reg = 0;
            #250;
            tb_SCL     = 0;
            #250;

            // Send Device Address (Write)
            for (j = 7; j >= 0; j = j - 1) begin
                tb_SDA_reg = dev_addr_write[j];
                #250;
                tb_SCL     = 1;
                #250;
                tb_SCL     = 0;
                #250;
            end

            // Wait for ACK
            tb_SDA_reg = 1'bz;
            #250;
            tb_SCL     = 1;
            #250;
            tb_SCL     = 0;
            #250;

            // Send Register Address
            for (j = 7; j >= 0; j = j - 1) begin
                tb_SDA_reg = reg_addr[j];
                #250;
                tb_SCL     = 1;
                #250;
                tb_SCL     = 0;
                #250;
            end

            // Wait for ACK
            tb_SDA_reg = 1'bz;
            #250;
            tb_SCL     = 1;
            #250;
            tb_SCL     = 0;
            #250;

            // Repeated START Condition
            tb_SDA_reg = 1;
            #250;
            tb_SCL     = 1;
            #250;
            tb_SDA_reg = 0;
            #250;
            tb_SCL     = 0;
            #250;

            // Send Device Address (Read)
            for (j = 7; j >= 0; j = j - 1) begin
                tb_SDA_reg = dev_addr_read[j];
                #250;
                tb_SCL     = 1;
                #250;
                tb_SCL     = 0;
                #250;
            end

            // Wait for ACK
            tb_SDA_reg = 1'bz;
            #250;
            tb_SCL     = 1;
            #250;
            tb_SCL     = 0;
            #250;

            // Read Data Byte (driven by slave)
            rdata = 8'h00;
            for (j = 7; j >= 0; j = j - 1) begin
                #250;
                tb_SCL     = 1;
                #100; // Sample SDA in high phase
                rdata[j]   = tb_sda_net;
                #150;
                tb_SCL     = 0;
                #250;
            end

            // NACK (master drives SDA high to end sequential read)
            tb_SDA_reg = 1;
            #250;
            tb_SCL     = 1;
            #250;
            tb_SCL     = 0;
            #250;

            // STOP Condition
            tb_SDA_reg = 0;
            #250;
            tb_SCL     = 1;
            #250;
            tb_SDA_reg = 1;
            #250;

            read_data = rdata;
        end
    endtask

    // Main Test Stimulus
    reg [7:0] i2c_rdata;
    reg [5:0] sar_code;
    reg [5:0] target_trim_code = 6'h1A; 
    integer step_idx;

    initial begin
        #100;
        $display("[DIAGNOSTIC at 100ns] tb_UVLO = %b", tb_UVLO);
        $display("[DIAGNOSTIC at 100ns] dut.d_UVLO = %b", dut.d_UVLO);
        $display("[DIAGNOSTIC at 100ns] dut.d_UVLO_in = %b", dut.d_UVLO_in);
        $display("[DIAGNOSTIC at 100ns] dut.BVU025_DIG.d_UVLO = %b", dut.BVU025_DIG.d_UVLO);
        $display("[DIAGNOSTIC at 100ns] dut.BVU025_DIG.internal_rst_n = %b", dut.BVU025_DIG.internal_rst_n);
        $display("=========================================================");
        $display("Starting BVU025 SAR Trim CoSim Verification: NvTrmIRef");
        $display("=========================================================");

        // Initial inputs
        tb_VIN          = 0.0;
        tb_dVdd_reg     = 1'b0;
        tb_UVLO_reg     = 1'b1;
        tb_SCL          = 1'b1;
        tb_SDA_reg      = 1'b1;
        tb_OtWarn       = 1'b0;
        tb_OtShdn       = 1'b0;
        tb_SysMon       = 1'b0;
        tb_SysWarn      = 1'b0;
        tb_PokOv        = 1'b0;
        tb_AvinOv       = 1'b0;
        tb_VoutLowAll   = 1'b0;
        sar_clk_en      = 1'b0;
        sar_clk_set     = 1'b0;

        // 1. 設定 Power VIN=0->3.3V (rise time 20us) 然後 wait 20us
        $display("[STEP 1] Ramping VIN: 0 -> 3.3V (rise time 20us)...");
        power_up_vin();
        $display("[STEP 1] VIN reached 3.3V, waiting 20us...");
        #20000;

        // Wait for EFUSE automatic load to complete
        $display("[INFO] Waiting for EFUSE Auto-Load to complete...");
        wait (StatFuseLoad === 1'b1);
        $display("[INFO] EFUSE Auto-Load Completed successfully!");
        #1000;

        // 2. 使用2MHz 的頻率打 I2C 訊號然後 wait 5us
        $display("[STEP 2] Sending dummy I2C command to clear bus...");
        i2c_write_2mhz(SLAVEID_USER, 8'h7F, 8'h00);
        #5000; // wait 5us

        // 3. Enter test mode command (BraveTek) 然後 wait 5us
        //    a) 輸入裝置 SLAVEID_USER 地址
        //    b) 發出 I2C start 訊號 "8'hF0", 送出資料 "8'h42"、"8'h72"、"8'h61"、"8'h76"、"8'h6F"、"8'h54"、"8'h65", 發出 I2C stop 訊號 "8'h6B"
        $display("[STEP 3] Entering Test Mode Command (BraveTek Key)...");
        i2c_write_test_key_2mhz();
        #5000; // wait 5us

        // 4. Set test mode 0xD2=01h, Set block and teststep 0xD0=0Eh 然後 wait 5us
        $display("[STEP 4] Configuring Test Mode registers (0xD2=01h, 0xD0=0Eh)...");
        i2c_write_2mhz(SLAVEID_USER, 8'hD2, 8'h01);
        #1000;
        i2c_write_2mhz(SLAVEID_USER, 8'hD0, 8'h0E);
        #5000; // wait 5us

        // 5. Read SAR trim code before trim 0x89<7:2>
        $display("[STEP 5] Reading initial SAR trim code before trim...");
        i2c_read_2mhz(SLAVEID_USER, SLAVEID_READ, 8'h89, i2c_rdata);
        $display("[STEP 5] Initial Register 0x89 = 8'h%h, NvTrmIRef<5:0> = 6'b%b (Expected: 100000)", i2c_rdata, i2c_rdata[7:2]);
        if (i2c_rdata[7:2] !== 6'b100000) begin
            $display("[FAIL] Initial trim code is incorrect!");
        end

        // 6. GPIO8 = source 2uA 然後 wait 20us
        $display("[STEP 6] GPIO8 configured to source 2uA. Waiting 20us...");
        #20000; // wait 20us

        // 7. do SAR, SAR time step: 20us, Negative edge capture results
        $display("[STEP 7] Performing hardware SAR trim clock generation...");
        // Write target address 8'h89 to register 8'hE1 via I2C to trigger digital core SAR
        i2c_write_2mhz(SLAVEID_USER, 8'hE1, 8'h89);
        #5000; // wait 5us

        // Switch to hardware-driven SCL clocking mode
        sar_clk_en = 1'b1;
        repeat(13) begin
            sar_clk_set = 1'b1;
            #20000; // 20us high phase (25kHz SCL)
            sar_clk_set = 1'b0;
            #20000; // 20us low phase (25kHz SCL)
        end
        sar_clk_en = 1'b0;
        #5000; // wait 5us

        // 8. Read SAR trim code after trim 0x89<7:2>
        $display("[STEP 8] Reading final SAR trim code after trim...");
        i2c_read_2mhz(SLAVEID_USER, SLAVEID_READ, 8'h89, i2c_rdata);
        $display("[STEP 8] Final Register 0x89 = 8'h%h, NvTrmIRef<5:0> = 6'b%b (Expected Target: 6'b%b)", i2c_rdata, i2c_rdata[7:2], target_trim_code);

        if (i2c_rdata[7:2] === target_trim_code) begin
            $display("=========================================================");
            $display("[PASS] SAR Trim Simulation successfully verified!");
            $display("  NvTrmIRef correctly converged to target code: 6'h%h", target_trim_code);
            $display("=========================================================");
        end else begin
            $display("=========================================================");
            $display("[FAIL] SAR Trim Simulation failed. Converged to 6'h%h instead of 6'h%h", i2c_rdata[7:2], target_trim_code);
            $display("=========================================================");
        end

        $finish;
    end

endmodule
