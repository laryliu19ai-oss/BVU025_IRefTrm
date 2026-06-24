// =============================================================================
// File Name   : chip_top_task.sv
// Description : Self-contained I2C Master driver and SAR trim calibration tasks
//               for BVU025 workstation co-simulation.
// =============================================================================

// Define dummy macro to prevent syntax errors if called in main block
`define SET_I2C_PERIOD(x)

// Global Variables
string	        test_act           ;
integer 	fp_w               ;
integer 	wr_chip            ;
event		test_trig;
reg	[7:0]	reg_rdata;
reg	[7:0]	reg_i;
reg	[7:0]	efuse_data [0:63];
reg	[7:0]	gold_data [0:191];

reg	[15:0]	efuse_chk = 0;

reg	[7:0]	efuse_mask [0:63];
reg	[95:0]	data_cmp_flag [0:31] ;
reg	[7:0]	i2c_rdata;
reg	[7:0]	reg_test_data;
reg	[7:0]	burst_wdata	[0:31] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
integer		load_i, l;
integer         chk_flag = 0;
integer         i;

reg [2:0] i2c_RgBlkSel;
reg [3:0] i2c_RgTestStep;
reg [3:0] tmp_4b;

integer sar_i = 5;
reg sar_test_en=0;
reg [7:0] test_addr;
reg [7:0] final_sar_data;

// =============================================================================
// I2C Signal registers and driving logic
// =============================================================================
reg scl_out;
reg sda_out;
reg sda_oe;

// Drive the testbench port nets
assign SCL_M = sar_clk_en ? sar_clk_set : scl_out;
assign SDA_M = sar_clk_en ? 1'bz : ((sda_oe && !sda_out) ? 1'b0 : 1'bz);

// Connect comparator feedback wire to the macro path
wire d_SAR_SIG = `SAR_SIG_PATH;

// Initialize I2C lines to high (idle)
initial begin
    scl_out = 1'b1;
    sda_out = 1'b1;
    sda_oe  = 1'b1;
    sar_clk_en = 1'b0;
    sar_clk_set = 1'b0;
end

// =============================================================================
// Helper Delay Tasks
// =============================================================================
task delay_us(input integer us);
    begin
        #(us * 1000);
    end
endtask

task delay_ns(input integer ns);
    begin
        #(ns);
    end
endtask

// =============================================================================
// I2C Byte Level Drivers (2MHz: period 500ns, half cycle 250ns)
// =============================================================================
task i2c_write_byte(input [7:0] data_byte);
    integer j;
    begin
        for (j = 7; j >= 0; j = j - 1) begin
            sda_oe  = 1'b1;
            sda_out = data_byte[j];
            #250;
            scl_out = 1'b1;
            #250;
            scl_out = 1'b0;
            #100; // Hold-time delay to prevent race at SCL fall / SDA change
        end
        // Wait for ACK from slave
        sda_oe = 1'b0; // Release SDA line
        #250;
        scl_out = 1'b1;
        #250;
        scl_out = 1'b0;
        #100; // Hold-time delay
    end
endtask

task i2c_read_byte(output [7:0] data_byte, input send_ack);
    integer j;
    reg [7:0] rdata;
    begin
        sda_oe = 1'b0; // Release SDA line for slave
        rdata = 8'h00;
        for (j = 7; j >= 0; j = j - 1) begin
            #250;
            scl_out = 1'b1;
            #100; // Sample SDA in high phase
            rdata[j] = SDA_M;
            #150;
            scl_out = 1'b0;
            #100; // Hold-time delay
        end
        
        // Send ACK/NACK
        sda_oe  = 1'b1;
        sda_out = send_ack ? 1'b0 : 1'b1; // 0 is ACK, 1 is NACK
        #250;
        scl_out = 1'b1;
        #250;
        scl_out = 1'b0;
        #100; // Hold-time delay
        
        data_byte = rdata;
    end
endtask

// =============================================================================
// I2C Write and Read Transaction Tasks
// =============================================================================
task i2c_wr(
    input [7:0] dev_addr_byte,
    input [7:0] block_id, // Unused
    input [7:0] reg_addr,
    input [7:0] data
);
    begin
        // START Condition
        sda_oe  = 1'b1;
        sda_out = 1'b1;
        scl_out = 1'b1;
        #250;
        sda_out = 1'b0;
        #250;
        scl_out = 1'b0;
        #250;

        // Device Address
        i2c_write_byte(dev_addr_byte);

        // Register Address
        i2c_write_byte(reg_addr);

        // Data Byte
        i2c_write_byte(data);

        // STOP Condition
        sda_oe  = 1'b1;
        sda_out = 1'b0;
        #250;
        scl_out = 1'b1;
        #250;
        sda_out = 1'b1;
        #250;
    end
endtask

task i2c_rd(
    input [7:0] dev_addr_byte, // Write address (e.g. 8'h4A)
    input [7:0] block_id,
    input [7:0] reg_addr,
    output [7:0] read_data
);
    reg [7:0] dev_addr_read;
    reg [7:0] rdata;
    begin
        dev_addr_read = dev_addr_byte | 8'h01; // Set read bit (LSB = 1)

        // START Condition
        sda_oe  = 1'b1;
        sda_out = 1'b1;
        scl_out = 1'b1;
        #250;
        sda_out = 1'b0;
        #250;
        scl_out = 1'b0;
        #250;

        // Device Address (Write)
        i2c_write_byte(dev_addr_byte);

        // Register Address
        i2c_write_byte(reg_addr);

        // Repeated START Condition
        sda_oe  = 1'b1;
        sda_out = 1'b1;
        #250;
        scl_out = 1'b1;
        #250;
        sda_out = 1'b0;
        #250;
        scl_out = 1'b0;
        #250;

        // Device Address (Read)
        i2c_write_byte(dev_addr_read);

        // Read Data Byte (NACK to end transaction)
        i2c_read_byte(rdata, 1'b0); // 1'b0 sends NACK

        // STOP Condition
        sda_oe  = 1'b1;
        sda_out = 1'b0;
        #250;
        scl_out = 1'b1;
        #250;
        sda_out = 1'b1;
        #250;

        read_data = rdata;
    end
endtask

// Test Mode Entry (BraveTek key seq)
task enter_tm_mode;
    integer b;
    reg [7:0] bytes [0:7];
    begin
        bytes[0] = 8'h42; // 'B'
        bytes[1] = 8'h72; // 'r'
        bytes[2] = 8'h61; // 'a'
        bytes[3] = 8'h76; // 'v'
        bytes[4] = 8'h6F; // 'o'
        bytes[5] = 8'h54; // 'T'
        bytes[6] = 8'h65; // 'e'
        bytes[7] = 8'h6B; // 'k'

        // START Condition
        sda_oe  = 1'b1;
        sda_out = 1'b1;
        scl_out = 1'b1;
        #250;
        sda_out = 1'b0;
        #250;
        scl_out = 1'b0;
        #250;

        // Write Device ID: SLAVEID_USER (e.g. 8'h4A)
        i2c_write_byte(SLAVEID_USER);

        // Write Register Address: 8'hF0
        i2c_write_byte(8'hF0);

        // Write 8 Key Bytes as Data
        for (b = 0; b < 8; b = b + 1) begin
            i2c_write_byte(bytes[b]);
        end

        // STOP Condition
        sda_oe  = 1'b1;
        sda_out = 1'b0;
        #250;
        scl_out = 1'b1;
        #250;
        sda_out = 1'b1;
        #250;
    end
endtask


// SAR Trim Calibration Task (kept for compatibility)
task sar_trig(
    input [7:0] addr,
    input integer tstep
);
    reg [7:0] wdata;
    begin
        wdata = addr;
        i2c_wr(SLAVEID_USER, 0, 8'hE1 , wdata);

        delay_us(5);
        //**********
        //   Clock Generate
        //**********
        sar_clk_en = 1;
        repeat(13) begin 
            sar_clk_set = 1;
            delay_us(tstep);
            sar_clk_set = 0;
            delay_us(tstep);
        end
        sar_clk_en = 0;
    end
endtask

// Diagnostic Message Display
task test_msg_disp;
    input string test_item;
    begin
        $display("----------------------------------------");
        $display("Test %0s .....time : %0d", test_item, $time);
        $display("----------------------------------------");
    end
endtask

// =============================================================================
// Main Test Stimulus Sequence
// =============================================================================
initial begin
    TEST_PROC = "CoSim BASE TM14 (IRef SAR Trim)";
    $display("----------------------------------------");
    $display("Test %0s starting..... time: %0d ns", TEST_PROC, $time);
    $display("----------------------------------------");

    // Enable clock at startup for EFUSE loading
    clk_gate_en = 1'b1;

    // Wait for EFUSE automatic load to complete
    $display("[TB] Waiting for StatFuseLoad...");
    wait (`TB_TOP_DIG.StatFuseLoad == 1'b1);
    $display("cosim @ %f: StatFuseLoad=%b", $realtime, `TB_TOP_DIG.StatFuseLoad); 

    // Wait for the real analog d_UVLO to drop to 0 (power-up complete)
    // to prevent resetting the digital core when we release the forces.
    $display("[TB] Waiting for real analog d_UVLO to drop to 0...");
    wait (`TB_TOP.TOP.d_UVLO == 1'b0);
    $display("cosim @ %f: Real d_UVLO=%b", $realtime, `TB_TOP.TOP.d_UVLO);

    // Release mock clock to let ANA drive ck_6M and d_UVLO (no longer forced at startup)
    // release `TB_TOP_DIG.ck_6M;
    // release `TB_TOP_DIG.d_UVLO;
    $display("[TB] ck_6M and d_UVLO are fully driven by ANA.");

    // Keep clock enabled during idle/I2C phase for digital registers functionality
    clk_gate_en = 1'b1;


    // 2. Generate I2C signals at 2MHz frequency then wait 50us
    $display("[STEP 2] Initializing I2C bus at 2MHz and waiting 500us...");
    delay_us(50);

    // 3. Read SAR trim code before trim 0x89
    test_addr = 8'h89;
    $display("[STEP 5] Reading initial SAR trim code before trim (0x89)...");
    i2c_rd(SLAVEID_TM, 0, test_addr, final_sar_data);
    $display("[STEP 5] Initial Register 0x89 = 8'h%h, Trim code 0x89<7:2> = 6'b%b", final_sar_data, final_sar_data[7:2]);

    // 4. Enter test mode command (BraveTek key seq) then wait 5us
    $display("[STEP 3] Entering Test Mode (BraveTek Key)...");
    enter_tm_mode;
    delay_us(5);

    // 5. Set test mode 0xD2=01h, set BASE block and teststep with 0xD0, then wait 5us
    $display("[STEP 4a] Writing register 0xD2 = 01h to enable RgTestMode...");
    i2c_wr(SLAVEID_USER, 0, 8'hD2, 8'h01);
    delay_us(5);

    i2c_RgBlkSel = 3'h0;   // BASE block
    i2c_RgTestStep = 4'hE; // TM=0xE: check BASE bias current

    $display("[STEP 4b] Writing register 0xD0 = %h to set rgTMBASE and RgTestStep = E...", {1'b0, i2c_RgBlkSel, i2c_RgTestStep});
    i2c_wr(SLAVEID_USER, 0, 8'hD0, {1'b0, i2c_RgBlkSel, i2c_RgTestStep});
    delay_us(5);


    // 6. Wait for analog current source and comparator to stabilize
    $display("[STEP 6] Waiting 20us for comparator and analog currents to stabilize...");
    delay_us(20);

    // 7. do SAR, SAR time step: 20us, Negative edge capture results
    $display("[STEP 7] Performing hardware SAR trim clock generation (25kHz)...");
    // Write target address to trigger register 8'hE1 via I2C to trigger digital core SAR
    i2c_wr(SLAVEID_USER, 0, 8'hE1, test_addr);

    // Enable clock for SAR trim hardware execution
    clk_gate_en = 1'b1;

    // Switch to hardware-driven SCL clocking mode (25kHz)
    sar_clk_en = 1'b1;
    repeat(13) begin 
        sar_clk_set = 1'b1;
        #20000; // 20us high phase (25kHz SCL)
        sar_clk_set = 1'b0;
        #20000; // 20us low phase (25kHz SCL)
    end
    sar_clk_en = 1'b0;

    // Keep clock enabled after SAR trim is done
    clk_gate_en = 1'b1;
    delay_us(5); // wait 5us

    // 8. Read SAR trim code after trim
    $display("[STEP 8] Reading final SAR trim code after trim...");
    i2c_rd(SLAVEID_TM, 0, test_addr, final_sar_data);
    $display("[STEP 8] Final Register 0x89 = 8'h%h, Trim code 0x89<7:2> = 6'b%b", final_sar_data, final_sar_data[7:2]);

    $display("=========================================================");
    $display("BVU025 SAR Trim Calibration Finished! Final code: 6'b%b", final_sar_data[7:2]);
    $display("=========================================================");
    delay_us(5);
    $finish(0);
end