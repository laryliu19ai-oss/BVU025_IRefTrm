//---------------------------//
//      Initial Vector       //
//---------------------------//
initial begin
    delay_ns(500);
    efuse_rstb = 0;
    delay_ns(50);
    efuse_rstb = 1;
    delay_ns(50);
    efuse_rstb = 0;
    delay_ns(500);
    efuse_rstb = 1;
end

//---------------------------//
// 	basic task	     //
//---------------------------//
task power_on;
begin
    // VIN < UVLO < UV_DESP
    delay_ns(500);
    UVLO_tb = 1'b1;
    SysMon_tb = 1'b1;

    // UVLO < VIN < UV_DESP
    delay_us(5);
    UVLO_tb = 1'b0;

    // UVLO < UV_DESP < VIN
    delay_us(5);
    SysMon_tb = 1'b0;


end
endtask

task power_on_new;
begin
    delay_ns(500);
    rstn = 0;
    delay_ns(500);
    rstn = 1;
    delay_ns(500);
    delay_ns(500);
    delay_ns(500);
    rstn = 0;
    delay_ns(500);
    rstn = 1;
    delay_ns(500);
end
endtask

task delay_ns;
input	integer		delay_time;
begin
    repeat(delay_time)    begin
 	#1;
    end	
end
endtask

task delay_us;
input	integer		delay_time;
begin
    repeat(delay_time)    begin
 	#1000;
    end	
end
endtask

task delay_ms;
input	integer		delay_time;
begin
    repeat(delay_time)    begin
 	#1000000;
    end	
end
endtask

task enter_tm_mode;
begin

$display("--------------------------");
$display("Enter test mode code");
$display("--------------------------");
TEST_PROC = "TEST_PROC_ENTER_TM";
`SET_I2C_ID(SLAVEID_USER);

`I2C_BWADDR(8'hF0);
`I2C_BWR0(8'h42);
`I2C_BWR0(8'h72);
`I2C_BWR0(8'h61);
`I2C_BWR0(8'h76);
`I2C_BWR0(8'h6F);
`I2C_BWR0(8'h54);
`I2C_BWR0(8'h65);
`I2C_BWR1(8'h6B);

`SET_I2C_ID(8'hD0);

end
endtask

task enter_nvm_mode;
begin

$display("--------------------------");
$display("Enter NVM code");
$display("--------------------------");
`SET_I2C_ID(SLAVEID_USER);

`I2C_BWADDR(8'hD0);
`I2C_BWR0(8'h62);
`I2C_BWR0(8'h4E);
`I2C_BWR0(8'h76);
`I2C_BWR1(8'h4D);


end
endtask

task enter_hidden_mode;
begin

$display("--------------------------");
$display("Enter Hidden code");
$display("--------------------------");
`SET_I2C_ID(SLAVEID_USER);

`I2C_BWADDR(8'hE0);
`I2C_BWR0(8'h48);
`I2C_BWR0(8'h69);
`I2C_BWR0(8'h44);
`I2C_BWR1(8'h6E);


end
endtask

task enter_gpio_mode;
begin

$display("--------------------------");
$display("Enter GPIO code");
$display("--------------------------");
`SET_I2C_ID(SLAVEID_USER);

`I2C_BWADDR(8'hDA);
`I2C_BWR0(8'h47);
`I2C_BWR0(8'h70);
`I2C_BWR0(8'h31);
`I2C_BWR1(8'h6F);


end
endtask


task enter_atm_mode;
begin

$display("--------------------------");
$display("Enter Analog test mode ");
$display("--------------------------");
i2c_wr(SLAVEID_USER, 0, 8'hE4 , 8'h01);

end
endtask

task exit_tm_mode;
begin

$display("--------------------------");
$display("Exit test mode code");
$display("--------------------------");
i2c_wr(SLAVEID_USER, 0, 8'hE4 , 8'h02);


end
endtask
	
task enter_dft_mode;
begin

$display("--------------------------");
$display("Enter Analog test mode ");
$display("--------------------------");
i2c_wr(SLAVEID_USER, 0, 8'hE6 , 8'hA5);

end
endtask

task ic_wakeup;
begin

$display("--------------------------");
$display("Enter IC Wake up command");
$display("--------------------------");

i2c_wr(SLAVEID_USER, 0, 8'h80 , 8'h80);

end
endtask

task ic_sleep;
begin

$display("--------------------------");
$display("Enter IC Sleep command");
$display("--------------------------");

i2c_wr(SLAVEID_USER, 0, 8'h80 , 8'h10);

end
endtask

task ic_restr;
begin

$display("--------------------------");
$display("Enter IC Re-start command");
$display("--------------------------");

i2c_wr(SLAVEID_USER, 0, 8'h80 , 8'hD0);

end
endtask

task irqb_tmen_set;
input	data_i;
begin

$display("--------------------------");
$display("Enter IC Re-start command");
$display("--------------------------");

i2c_wr(SLAVEID_USER, 0, 8'hE5 , {4'h1,data_i,3'h0});

end
endtask

//****************
//  PG Setting
//****************

task pg_setting;
input	[2:0]	pg_set;
reg	[7:0]	rdata;
begin

$display("--------------------------");
$display("Enter IC Wake up command");
$display("--------------------------");
i2c_rd(SLAVEID_USER, 0, 8'h0A , rdata);

i2c_wr(SLAVEID_USER, 0, 8'h0A , {rdata[7],pg_set,rdata[3:0]} );

end
endtask

//****************
//  I2C VO0 Setting
//****************
task i2c_vox_set;
input	[6:0]	vo0_set;
input	[7:0]	vo1_set;
input	[7:0]	vo2_set;
input	[7:0]	vo3_set;
reg	[7:0]	wr_data	[0:31];
begin

wr_data[0] = {1'h0,vo0_set};
wr_data[1] = {vo1_set};
wr_data[2] = {vo2_set};
wr_data[3] = {vo3_set};
i2c_wr_burst( .id(SLAVEID_USER), .number(4), .reg_addr(8'h00), .reg_data(wr_data)); 

end
endtask


task i2c_vo0_set;
input	[6:0]	vo0_set;
begin

i2c_wr(SLAVEID_USER, 0, 8'h00 , {1'h0,vo0_set});

end
endtask

task i2c_vo1_set;
input	[7:0]	vo1_set;
begin

i2c_wr(SLAVEID_USER, 0, 8'h01 , {vo1_set});

end
endtask

task i2c_vo2_set;
input	[7:0]	vo2_set;
begin

i2c_wr(SLAVEID_USER, 0, 8'h02 , {vo2_set});

end
endtask

task i2c_vo3_set;
input	[7:0]	vo3_set;
begin

i2c_wr(SLAVEID_USER, 0, 8'h03 , {vo3_set});

end
endtask

task i2c_lo4_set;
input	[6:0]	lo4_set;
begin

i2c_wr(SLAVEID_USER, 0, 8'h04 , {1'h0,lo4_set});

end
endtask

//****************
//  Protect Status Record
//****************

//****************
//  SAR trig
//****************
task sar_trig;
input	[7:0]	addr;
input	integer	tstep;
reg	[7:0]	wdata;
begin
wdata = {addr};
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

//****************
//  SAR trig I2C 
//****************
task sar_trig_i2c;
input	[7:0]	addr;
input	integer	tstep;
reg	[7:0]	wdata;
begin
wdata = {addr};
i2c_wr(SLAVEID_USER, 0, 8'hFB , wdata);

wdata = {8'h80};
i2c_wr(SLAVEID_USER, 0, 8'hE1 , wdata);

delay_us(5);
//**********
//   Clock Generate
//**********
repeat(14) begin 
    i2c_wr(SLAVEID_USER, 0, 8'hE1 , 8'h83);
    delay_us(tstep);
    i2c_wr(SLAVEID_USER, 0, 8'hE1 , 8'h82);
    delay_us(tstep);
end

end
endtask


//****************
//  Initial Register Data
//****************

task ini_reg_data;
begin

// Index Flag
//force	test_chip_top.BVK026_DIG_TOP.BVK026_DIG.i_05_regbk_top.i_01_idx_flag_reg.Load_USER_En   = 0 ;
//force	test_chip_top.BVK026_DIG_TOP.BVK026_DIG.i_05_regbk_top.i_01_idx_flag_reg.Load_Trim_En   = 0 ;


end
endtask

task release_reg_data;
begin

// Index Flag
//release	test_chip_top.BVK026_DIG_TOP.BVK026_DIG.i_05_regbk_top.i_01_idx_flag_reg.Load_Trim_En   ;

// TM Mode

end
endtask


//****************
//  Data check mask
//****************
task reg_data_chk_mask;
input	[7:0]	addr;
input	[7:0]	in;
output	[7:0]	out;
begin

// USER Mode 
if     (addr == 8'h00) out = in & 8'hFF;
else if(addr == 8'h01) out = in & 8'hFF;
else if(addr == 8'h02) out = in & 8'hFF;
else if(addr == 8'h03) out = in & 8'hFF;
else if(addr == 8'h04) out = in & 8'hFF;
else if(addr == 8'h05) out = in & 8'hFF;
else if(addr == 8'h06) out = in & 8'h7F;
else if(addr == 8'h07) out = in & 8'hFF;
else if(addr == 8'h08) out = in & 8'hFF;
else if(addr == 8'h09) out = in & 8'hFF;
else if(addr == 8'h0A) out = in & 8'hFF;
else if(addr == 8'h0B) out = in & 8'hFF;
else if(addr == 8'h0C) out = in & 8'hFF;
else if(addr == 8'h0D) out = in & 8'hFF;
else if(addr == 8'h0E) out = in & 8'hFF;
else if(addr == 8'h0F) out = in & 8'hFF;
else if(addr == 8'h10) out = in & 8'hFF;
else if(addr == 8'h11) out = in & 8'hFF;
else if(addr == 8'h12) out = in & 8'hFF;
else if(addr == 8'h13) out = in & 8'hFF;
else if(addr == 8'h14) out = in & 8'hF0;
else if(addr == 8'h15) out = in & 8'hFF;
else if(addr == 8'h16) out = in & 8'hFF;
else if(addr == 8'h17) out = in & 8'hFF;
else if(addr == 8'h18) out = in & 8'hFF;
else if(addr == 8'h19) out = in & 8'hFF;
else if(addr == 8'h1A) out = in & 8'hFF;
else if(addr == 8'h1B) out = in & 8'hFF;
else if(addr == 8'h1C) out = in & 8'hFF;
else if(addr == 8'h1D) out = in & 8'hFF;
else if(addr == 8'h1E) out = in & 8'hFF;
else if(addr == 8'h1F) out = in & 8'hFF;
else if(addr == 8'h20) out = in & 8'hFF;
else if(addr == 8'h21) out = in & 8'hFF;
else if(addr == 8'h22) out = in & 8'hFF;
else if(addr == 8'h23) out = in & 8'hFF;
else if(addr == 8'h24) out = in & 8'hFF;
else if(addr == 8'h25) out = in & 8'hFF;
else if(addr == 8'h26) out = in & 8'hFF;
else if(addr == 8'h27) out = in & 8'hFF;
else if(addr == 8'h28) out = in & 8'hFF;
else if(addr == 8'h29) out = in & 8'hFF;
else if(addr == 8'h2A) out = in & 8'hFF;
else if(addr == 8'h2B) out = in & 8'hFF;
else if(addr == 8'h2C) out = in & 8'hFF;
else if(addr == 8'h2D) out = in & 8'hFF;
else if(addr == 8'h2E) out = in & 8'hFF;
else if(addr == 8'h2F) out = in & 8'hFF;
else if(addr == 8'h30) out = in & 8'hFF;
else if(addr == 8'h31) out = in & 8'hFF;
else if(addr == 8'h32) out = in & 8'hFF;
else if(addr == 8'h33) out = in & 8'hFF;
else if(addr == 8'h34) out = in & 8'hFF;
else if(addr == 8'h35) out = in & 8'hFF;
else if(addr == 8'h36) out = in & 8'hFF;
else if(addr == 8'h37) out = in & 8'hFF;
else if(addr == 8'h38) out = in & 8'hFF;
else if(addr == 8'h39) out = in & 8'hFF;
else if(addr == 8'h3A) out = in & 8'hFF;
else if(addr == 8'h3B) out = in & 8'hFF;
else if(addr == 8'h3C) out = in & 8'hFF;
else if(addr == 8'h3D) out = in & 8'hFF;
else if(addr == 8'h3E) out = in & 8'h9F;
else if(addr == 8'h3F) out = in & 8'hFF;
else if(addr == 8'h40) out = in & 8'hFF;
else if(addr == 8'h41) out = in & 8'hFF;
else if(addr == 8'h42) out = in & 8'hFF;
else if(addr == 8'h43) out = in & 8'hFF;
else if(addr == 8'h44) out = in & 8'h00;
else if(addr == 8'h45) out = in & 8'h00;
else if(addr == 8'h46) out = in & 8'h00;
else if(addr == 8'h47) out = in & 8'h00;
else if(addr == 8'h48) out = in & 8'hFF;
else if(addr == 8'h49) out = in & 8'h00;
else if(addr == 8'h4A) out = in & 8'h00;
else if(addr == 8'h4B) out = in & 8'h00;
else if(addr == 8'h4C) out = in & 8'h00;
else if(addr == 8'h4D) out = in & 8'h00;
else if(addr == 8'h4E) out = in & 8'h00;
else if(addr == 8'h4F) out = in & 8'h00;
// TEST MODE 
else if(addr == 8'h80) out = in & 8'hFF;
else if(addr == 8'h81) out = in & 8'hFF;
else if(addr == 8'h82) out = in & 8'hFF;
else if(addr == 8'h83) out = in & 8'hFF;
else if(addr == 8'h84) out = in & 8'hFF;
else if(addr == 8'h85) out = in & 8'hFF;
else if(addr == 8'h86) out = in & 8'hFF;
else if(addr == 8'h87) out = in & 8'hFF;
else if(addr == 8'h88) out = in & 8'hFF;
else if(addr == 8'h89) out = in & 8'hFF;
else if(addr == 8'h8A) out = in & 8'hFF;
else if(addr == 8'h8B) out = in & 8'hFF;
else if(addr == 8'h8C) out = in & 8'hFF;
else if(addr == 8'h8D) out = in & 8'hFF;
else if(addr == 8'h8E) out = in & 8'hFF;
else if(addr == 8'h8F) out = in & 8'hFF;
else if(addr == 8'h90) out = in & 8'hFF;
else if(addr == 8'h91) out = in & 8'hFF;
else if(addr == 8'h92) out = in & 8'hFF;
else if(addr == 8'h93) out = in & 8'hFF;
else if(addr == 8'h94) out = in & 8'hFF;
else if(addr == 8'h95) out = in & 8'hFF;
else if(addr == 8'h96) out = in & 8'hFF;
else if(addr == 8'h97) out = in & 8'hFF;
else if(addr == 8'h98) out = in & 8'hFF;
else if(addr == 8'h99) out = in & 8'hFF;
else if(addr == 8'h9A) out = in & 8'hFF;
else if(addr == 8'h9B) out = in & 8'hFF;
else if(addr == 8'h9C) out = in & 8'hFF;
else if(addr == 8'h9D) out = in & 8'hFF;
else if(addr == 8'h9E) out = in & 8'hFF;
else if(addr == 8'h9F) out = in & 8'hFF;
end
endtask

//************************************
//	Default Check
//************************************
task default_data;
input	[7:0]	ADDR;
output	[7:0]	deflt_data;
begin
    if	   (ADDR == 8'h00)	deflt_data = 8'h00;
    else if(ADDR == 8'h01)	deflt_data = 8'h00;
    else if(ADDR == 8'h02)	deflt_data = 8'h00;
    else if(ADDR == 8'h03)	deflt_data = 8'h00;
    else if(ADDR == 8'h04)	deflt_data = 8'h00;
    else if(ADDR == 8'h05)	deflt_data = 8'h24;
    else if(ADDR == 8'h06)	deflt_data = 8'h00;
    else if(ADDR == 8'h07)	deflt_data = 8'h00;
    else if(ADDR == 8'h08)	deflt_data = 8'h00;
    else if(ADDR == 8'h09)	deflt_data = (GPIO3_IN_tb == 2'h3 ) ? 8'h98 : 8'h90 ;
    else if(ADDR == 8'h0A)	deflt_data = 8'h00;
    else if(ADDR == 8'h0B)	deflt_data = 8'hB0;
    else if(ADDR == 8'h0C)	deflt_data = 8'hA0;
    else if(ADDR == 8'h0D)	deflt_data = (GPIO3_IN_tb == 2'h0 ) ? 8'h06 : 8'h6C ;
    else if(ADDR == 8'h0E)	deflt_data = 8'h88;
    else if(ADDR == 8'h0F)	deflt_data = 8'h00;
    else if(ADDR == 8'h10)	deflt_data = 8'h00;
    else if(ADDR == 8'h11)	deflt_data = 8'h00;
    else if(ADDR == 8'h12)	deflt_data = 8'h00;
    else if(ADDR == 8'h13)	deflt_data = 8'hFC;
    else if(ADDR == 8'h14)	deflt_data = 8'h07;
    else if(ADDR == 8'h15)	deflt_data = 8'h07;
    else if(ADDR == 8'h16)	deflt_data = 8'hC0;
    else if(ADDR == 8'h17)	deflt_data = 8'hC0;
    else if(ADDR == 8'h18)	deflt_data = 8'h00;
    else if(ADDR == 8'h19)	deflt_data = 8'h45;
    else if(ADDR == 8'h1A)	deflt_data = 8'h29;
    else if(ADDR == 8'h1B)	deflt_data = 8'h00;
    else if(ADDR == 8'h19)	deflt_data = 8'h45;
    else if(ADDR == 8'h1A)	deflt_data = 8'h29;
    else if(ADDR == 8'h1B)	deflt_data = {7'h32,(GPIO2_IN_tb == 2'h3)};
    else if(ADDR == 8'h1C)	deflt_data = 8'h7D;
    else if(ADDR == 8'h1D)	deflt_data = 8'h64;
    else if(ADDR == 8'h1E)	deflt_data = (GPIO2_IN_tb == 2'h0 ) ? 8'h78 : 8'h5B ;
    else if(ADDR == 8'h1F)	deflt_data = (GPIO2_IN_tb == 2'h0 ) ? 8'h78 : 8'h5B ;
    else if(ADDR == 8'h20)	deflt_data = 8'h64;
    else if(ADDR == 8'h21)	deflt_data = 8'h4E;
    else if(ADDR == 8'h22)	deflt_data = 8'h4E;
    else if(ADDR == 8'h23)	deflt_data = 8'h64;
    else if(ADDR == 8'h24)	deflt_data = (GPIO4_IN_tb == 2'h3 ) ? 8'h6E : 8'h78 ;
    else if(ADDR == 8'h25)	deflt_data = (GPIO4_IN_tb == 2'h0 ) ? 8'h64 : 8'h48 ;
    else if(ADDR == 8'h26)	deflt_data = 8'h48;
    else if(ADDR == 8'h27)	deflt_data = {(B1_TSLOT!=0), (B2_TSLOT!=0), (B3_TSLOT!=0), (B4_TSLOT!=0), (L1_TSLOT!=0), (L2_TSLOT!=0),
					      (GPIO4_IN_tb == 2'h1) & test_chip_top.BVU025_DIG_TOP.BVU025_DIG.i_05_regbk_top.B4_GPIO4_Hiz_Mode , ~GPIO6_IN_tb };
    else if(ADDR == 8'h28)	deflt_data = 8'h00;
    else if(ADDR == 8'h29)	deflt_data = 8'hFC;
    else if(ADDR == 8'h2A)	deflt_data = 8'hFC;
    else if(ADDR == 8'h2B)	deflt_data = 8'h00;
    else if(ADDR == 8'h2C)	deflt_data = 8'hFC;
    else if(ADDR == 8'h2D)	deflt_data = 8'h15;
    else if(ADDR == 8'h2E)	deflt_data = {4'hD,GPIO4_IN_tb,2'h0};
    else if(ADDR == 8'h2F)	deflt_data = 8'h00;
    else if(ADDR == 8'h30)	deflt_data = 8'h00;
    else if(ADDR == 8'h31)	deflt_data = 8'h0E;
    else if(ADDR == 8'h32)	deflt_data = 8'h00;
    else if(ADDR == 8'h33)	deflt_data = 8'h04;
    else if(ADDR == 8'h34)	deflt_data = 8'h00;
    else if(ADDR == 8'h35)	deflt_data = 8'h01;
    else if(ADDR == 8'h36)	deflt_data = 8'h00;
    else if(ADDR == 8'h37)	deflt_data = 8'h01;
    else if(ADDR == 8'h38)	deflt_data = 8'h00;
    else if(ADDR == 8'h39)	deflt_data = 8'h00;
    else if(ADDR == 8'h3A)	deflt_data = 8'h01;
    else if(ADDR == 8'h3B)	deflt_data = 8'h00;
    else if(ADDR == 8'h3C)	deflt_data = 8'h01;
    else if(ADDR == 8'h3D)	deflt_data = 8'h07;
    else if(ADDR == 8'h3E)	deflt_data = 8'h00;
    else if(ADDR == 8'h3F)	deflt_data = 8'h00;
    else if(ADDR == 8'h40)	deflt_data = 8'h00;
    else if(ADDR == 8'h41)	deflt_data = 8'h00;
    else if(ADDR == 8'h42)	deflt_data = 8'h00;
    else if(ADDR == 8'h43)	deflt_data = 8'h00;
    else if(ADDR == 8'h44)	deflt_data = 8'h00;
    else if(ADDR == 8'h45)	deflt_data = 8'h00;
    else if(ADDR == 8'h46)	deflt_data = 8'h00;
    else if(ADDR == 8'h47)	deflt_data = 8'h00;
    else if(ADDR == 8'h48)	deflt_data = 8'h00;
    else if(ADDR == 8'h49)	deflt_data = 8'h00;
    else if(ADDR == 8'h4A)	deflt_data = 8'h00;
    else if(ADDR == 8'h4B)	deflt_data = 8'h00;
    else if(ADDR == 8'h4C)	deflt_data = 8'h00;
    else if(ADDR == 8'h4D)	deflt_data = 8'h00;
    else if(ADDR == 8'h4E)	deflt_data = 8'h00;
    else if(ADDR == 8'h4F)	deflt_data = 8'h00;
    // Test Mode
    else if(ADDR == 8'h80)	deflt_data = 8'h00;
    else if(ADDR == 8'h81)	deflt_data = 8'h00;
    else if(ADDR == 8'h82)	deflt_data = 8'h00;
    else if(ADDR == 8'h83)	deflt_data = 8'h00;
    else if(ADDR == 8'h84)	deflt_data = 8'h00;
    else if(ADDR == 8'h85)	deflt_data = 8'h0F;
    else if(ADDR == 8'h86)	deflt_data = 8'h00;
    else if(ADDR == 8'h87)	deflt_data = 8'hD1;
    else if(ADDR == 8'h88)	deflt_data = 8'hA0;
    else if(ADDR == 8'h89)	deflt_data = 8'h80;
    else if(ADDR == 8'h8A)	deflt_data = 8'h80;
    else if(ADDR == 8'h8B)	deflt_data = 8'h84;
    else if(ADDR == 8'h8C)	deflt_data = 8'h84;
    else if(ADDR == 8'h8D)	deflt_data = 8'h81;
    else if(ADDR == 8'h8E)	deflt_data = 8'h81;
    else if(ADDR == 8'h8F)	deflt_data = 8'h81;
    else if(ADDR == 8'h90)	deflt_data = 8'h10;
    else if(ADDR == 8'h91)	deflt_data = 8'h10;
    else if(ADDR == 8'h92)	deflt_data = 8'h10;
    else if(ADDR == 8'h93)	deflt_data = 8'h10;
    else if(ADDR == 8'h94)	deflt_data = 8'h10;
    else if(ADDR == 8'h95)	deflt_data = 8'h10;
    else if(ADDR == 8'h96)	deflt_data = 8'h10;
    else if(ADDR == 8'h97)	deflt_data = 8'h10;
    else if(ADDR == 8'h98)	deflt_data = 8'h00;
    else if(ADDR == 8'h99)	deflt_data = 8'h80;
    else if(ADDR == 8'h9A)	deflt_data = 8'h10;
    else if(ADDR == 8'h9B)	deflt_data = 8'h10;
    else if(ADDR == 8'h9C)	deflt_data = 8'h10;
    else if(ADDR == 8'h9D)	deflt_data = 8'h10;
    else if(ADDR == 8'h9E)	deflt_data = 8'h00;
    else if(ADDR == 8'h9F)	deflt_data = 8'h00;
end
endtask


//****************
//  Data compare
//****************

task data_compare;
input	[7:0]	gold;
input	[7:0] 	result;
output		cmp_flag;
begin

    if(result !== gold) begin 
	cmp_flag = 1;
        $display("Compare Fail : Expect : 0x%2X ; Result : 0x%2X",gold,result);
    end
    else begin
	cmp_flag = 0;
    end
end
endtask


//***********************************************************************
//  Protect
//***********************************************************************
task ocp_rd_0_flag;
output	flag;
reg	[7:0] reg_rdata;
begin
    flag = 0;
    i2c_rd(SLAVEID_USER,0,8'h81,reg_rdata);
    if(reg_rdata !== 8'h00) flag =1;
    $display("OCP64m flag should be 0, Report = %0d",reg_rdata[7]);
end
endtask

task ocp_rd_1_flag;
output	flag;
reg	[7:0] reg_rdata;
begin
    flag = 0;
    i2c_rd(SLAVEID_USER,0,8'h81,reg_rdata);
    if(reg_rdata !== 8'h80) flag =1;
    $display("OCP64m flag should be 1, Report = %0d",reg_rdata[7]);
end
endtask

task cox_rd_0_flag;
output	flag;
reg	[7:0] reg_rdata;
begin
    flag = 0;
    i2c_rd(SLAVEID_USER,0,8'h81,reg_rdata);
    if(reg_rdata !== 8'h00) flag =1;
    $display("COxUVP flag should be 0, Report = %0d",reg_rdata[5]);
end
endtask

task cox_rd_1_flag;
output	flag;
reg	[7:0] reg_rdata;
begin
    flag = 0;
    i2c_rd(SLAVEID_USER,0,8'h81,reg_rdata);
    if(reg_rdata !== 8'h20) flag =1;
    $display("COxUVP flag should be 1, Report = %0d",reg_rdata[5]);
end
endtask


task vox_rd_0_flag;
output	flag;
reg	[7:0] reg_rdata;
begin
    flag = 0;
    i2c_rd(SLAVEID_USER,0,8'h81,reg_rdata);
    if(reg_rdata !== 8'h00) begin	
	flag =1;
    	$display("VOxUVP flag should be 0, Report = %0d",reg_rdata[5]);
    end
end
endtask

task vox_rd_1_flag;
output	flag;
reg	[7:0] reg_rdata;
begin
    flag = 0;
    i2c_rd(SLAVEID_USER,0,8'h81,reg_rdata);
    if(reg_rdata !== 8'h20) begin
	flag =1;
    	$display("VOxUVP flag should be 1, Report = %0d",reg_rdata[5]);
    end
end
endtask

tatask otp_rd_0_flag;
output	flag;
reg	[7:0] reg_rdata;
begin
    flag = 0;
    i2c_rd(SLAVEID_USER,0,8'h81,reg_rdata);
    if(reg_rdata !== 8'h00) flag =1;
    $display("OTP160 flag should be 0, Report = %0d",reg_rdata[6]);
end
endtask

task otp_rd_1_flag;
output	flag;
reg	[7:0] reg_rdata;
begin
    flag = 0;
    i2c_rd(SLAVEID_USER,0,8'h81,reg_rdata);
    if(reg  _rdata !== 8'h40) flag =1;
    $display("OTP160 flag should be 1, Report = %0d",reg_rdata[6]);
end
endtask

//************************************
//	PWM Dimming
//************************************

function unsigned [10:0] dec2bin;
input	real  dec;


reg	[10:0]	out_tmp;

begin
    out_tmp = dec * 16;
    dec2bin = out_tmp[10:0];
end

endfunction


function signed [19:0] dac_dec2bin;
input	real  dec;


reg	[19:0]	out_tmp;

begin
    out_tmp = dec * 1024;
    dac_dec2bin = out_tmp[19:0] dac_dec2bin;
input	real  dec;


reg	[19:0]	out_tmp;

begin
    out_tmp = dec * 1024;
    dac_dec2bin = out_tmp[19:0];
end

endfunction

//-------------------------------------
//  Display Color specify
//  The message to be printed is ("%c[TYPE;COLOURm",27);. 
//  
//  TYPE specifies how the message should be? 
//  
//  1 set bold 
//  2 set half-bright (simulated with color on a color display) 
//  4 set underscore (simulated with color on a color display) 
//  5 set blink 
//  7 set reverse video 
//  
//  COLOR specifies the message color. 
//  
//  30 set black foreground 
//  31 set red foreground 
//  32 set green foreground
//  33 set brown foreground 
//  34 set blue foreground 
//  35 set magenta foreground 
//  36 set cyan foreground 
//  37 set white foreground
//-------------------------------------  
task display_pass;
      $display("%c[1;32m",27);
      $display("***************************************");
      $display("*********** TEST PASSED    ************");
      $display("***************************************");
      $write("%c[0m",27);
endtask

task display_fail;
      $display("%c[1;31m",27);
      $display("***************************************");
      $display("*********** TEST FAILED    ************");
      $display("***************************************");
      $display("%c[0m",27);
endtask