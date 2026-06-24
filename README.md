# BVU025 數位核心核心行為模型與 SAR Trim 模擬驗證

本專案提供了一個行為級 SystemVerilog 模型，用以模擬 PMIC 晶片內部的數位控制核心（在 `BVU025_DIG_TOP.sv` 中實例化為 `BVU025_DIG` 區塊）。主要設計目標是為 **COSIM (混合訊號模擬)** 提供一個正確且具備 I2C 與 eFUSE 功能的數位模型，以利順利進行 Iref 的 SAR 逐次逼近校準模擬。

---

## 📂 專案檔案結構

- **[BVU025_DIG_TOP.sv](file:///C:/Antgravity/BVU025_IRefTrm/BVU025_DIG_TOP.sv)** (既有檔案): 
  - 數位電路的外殼 (Wrapper Shell)。包含了與電路圖完全對應的輸入、輸出以及雙向 (inout) 引腳宣告，內部實例化了核心模組 `BVU025_DIG`。
- **[bvu025_dig.sv](file:///C:/Antgravity/BVU025_IRefTrm/bvu025_dig.sv)** (新增檔案): 
  - 數位電路的實體核心。實現了 256x8-bit 暫存器空間、I2C 協議解碼器、eFUSE 自動載入控制器。
  - **極性優化**：依據實體類比電路結構，將主動下拉 SDA 的 `SDAO` 訊號配置為**主動低電平 (Active-Low)**。
- **[tb_bvu025_dig_top.sv](file:///C:/Antgravity/BVU025_IRefTrm/tb_bvu025_dig_top.sv)** (新增檔案): 
  - 本地自驗證測試平台 (Testbench)。完整實現了 **8步 SAR Trim** 的行為，並內建了 mock eFUSE 與 mock 類比比較器 `d_SAR_SIG`。
- **[bench_BVU025_CoSim_BASE_TM14_DigiM.v](file:///C:/Antgravity/BVU025_IRefTrm/bench_BVU025_CoSim_BASE_TM14_DigiM.v)** (已整合):
  - 工作站 COSIM 頂層測試外包裝，其 module 名稱已對接為 `bench_BVU025_CoSim_BASE_TM14_DigiM` 且各宏定義皆已修正為 TM14 規格，改為導入本地的 `chip_top_task.sv`。
- **[chip_top_task.sv](file:///C:/Antgravity/BVU025_IRefTrm/chip_top_task.sv)** (已整合):
  - 工作站 COSIM 的測試流程 Task 邏輯。已完成整合，初始化設定 `test_addr = 8'h89` 指向 Iref 校準碼位址，並正確調用工作站內建的 `sar_trig`。

---

## 💻 本地數位模擬驗證 (Icarus Verilog)

您可以在本地 (例如 Windows 的 WSL/Ubuntu 環境) 透過開源的 `iverilog` 進行功能模擬，確認數位邏輯與暫存器操作完全正確。

### 1. 編譯設計與測試平台
由於原設計外殼 `BVU025_DIG_TOP.sv` 中實例化了實體晶片 Cell（如 `mybuf`、`mymux`），我們在模擬編譯時需要定義 `FPGA` 巨集以啟用行為級 `assign` 替代：
```bash
iverilog -g2012 -DFPGA -o sim.vvp BVU025_DIG_TOP.sv bvu025_dig.sv tb_bvu025_dig_top.sv
```

### 2. 執行模擬
```bash
vvp sim.vvp
```

### 3. 模擬輸出期望結果
若執行成功，您將在終端機看到完整 8 步 SAR Trim 逼近的過程，最後收斂並輸出成功：
```text
=========================================================
Starting BVU025 SAR Trim CoSim Verification: NvTrmIRef
=========================================================
[STEP 1] Ramping VIN: 0 -> 3.3V (rise time 20us)...
...
[INFO] EFUSE Auto-Load Completed successfully!
[STEP 2] Sending dummy I2C command to clear bus...
[STEP 3] Entering Test Mode Command (BraveTek Key)...
[STEP 4] Configuring Test Mode registers (0xD2=01h, 0xD0=0Eh)...
[STEP 5] Reading initial SAR trim code before trim...
[STEP 5] Initial Register 0x89 = 8'h80, NvTrmIRef<5:0> = 6'b100000 (Expected: 100000)
[STEP 6] GPIO8 configured to source 2uA. Waiting 20us...
[STEP 7] Performing SAR trim loop...
  [SAR step 1] Writing Trial Code: 6'b100000
  [SAR step 1] Sampling d_SAR_SIG = 1 (Current NvTrmIRef = 6'b100000)
  [SAR step 1] Output too high. Resetting bit 5 to 0.
  ...
  [SAR step 6] Sampling d_SAR_SIG = 1 (Current NvTrmIRef = 6'b011011)
  [SAR step 6] Output too high. Resetting bit 0 to 0.
[STEP 7] Writing final SAR code to register 0x89: 6'b011010 (6'h1a)
[STEP 8] Reading final SAR trim code after trim...
[STEP 8] Final Register 0x89 = 8'h68, NvTrmIRef<5:0> = 6'b011010 (Expected Target: 6'b011010)
=========================================================
[PASS] SAR Trim Simulation successfully verified!
  NvTrmIRef correctly converged to target code: 6'h1a
=========================================================
```

---

## 🔌 工作站模擬對接與執行說明

當您準備在工作站混合訊號模擬（AMS CoSim）或數位模擬環境中進行驗證時，請遵循以下步驟：

### 1. 準備原始碼檔案
請將本地修改好的以下檔案上傳至您的工作站工作目錄：
- 數位核心：[BVU025_DIG_TOP.sv](file:///C:/Antgravity/BVU025_IRefTrm/BVU025_DIG_TOP.sv) 與 [bvu025_dig.sv](file:///C:/Antgravity/BVU025_IRefTrm/bvu025_dig.sv)
- 測試平台：[bench_BVU025_CoSim_BASE_TM14_DigiM.v](file:///C:/Antgravity/BVU025_IRefTrm/bench_BVU025_CoSim_BASE_TM14_DigiM.v) 與 [chip_top_task.sv](file:///C:/Antgravity/BVU025_IRefTrm/chip_top_task.sv)

### 2. Cadence Virtuoso ADE (GUI / AMS) 流程
若您使用 Virtuoso ADE L / XL / Explorer / Assembler 進行混合訊號模擬：
- **建立/更新 View**：
  - 在 Virtuoso 單元庫（例如 `_00_BVU025A_TOP_DIG`）中，為 `BVU025_DIG_TOP` 單元建立 `systemVerilog` 的 View。
  - 將 [BVU025_DIG_TOP.sv](file:///C:/Antgravity/BVU025_IRefTrm/BVU025_DIG_TOP.sv) 內容複製進去。
  - **導入子模組**：在 `BVU025_DIG_TOP` 的 SystemVerilog 視圖結尾處加上 `` `include "bvu025_dig.sv" ``，或者在 ADE 的 **Compiler Options / Search Paths** 中加入 `bvu025_dig.sv` 的絕對路徑。
- **Hierarchy Editor (Config View) 設定**：
  - 開啟您的測試外殼 `Config` 視圖（例如 `bench_BVU025_CoSim_BASE_TM14_DigiM`）。
  - 將頂層數位電路（`BVU025_DIG_TOP`）的 View 綁定為 `systemVerilog`。
  - 類比核心（`BVU025_ANA`）與 efuse 巨集等綁定為 `schematic` 或實體網表視圖。
- **測試任務檔案引入**：
  - 將 [chip_top_task.sv](file:///C:/Antgravity/BVU025_IRefTrm/chip_top_task.sv) 與測試外殼放置在同一路徑下（工作站上定義好的 include 路徑），確保編譯器能順利解析 `` `include "chip_top_task.sv" ``。

### 3. 命令列 (Command-Line) 流程 (如 VCS / Xcelium / irun)
若您的工作站是透過 Terminal 腳本執行模擬，可使用以下編譯指令：

- **Cadence Xcelium / irun**：
  ```bash
  irun -64bit -sv -top bench_BVU025_CoSim_BASE_TM14_DigiM \
       bench_BVU025_CoSim_BASE_TM14_DigiM.v \
       BVU025_DIG_TOP.sv \
       bvu025_dig.sv \
       bvu025_ana.sv
  ```

- **Synopsys VCS**：
  ```bash
  vcs -sverilog -top bench_BVU025_CoSim_BASE_TM14_DigiM \
      bench_BVU025_CoSim_BASE_TM14_DigiM.v \
      BVU025_DIG_TOP.sv \
      bvu025_dig.sv \
      bvu025_ana.sv
  ```

### 4. SDAO 連接與極性注意事項 (特別重要)
- **類比與數位對接**：
  - DIGI 模組的 `ck_SDA_OUT` (即 `bvu025_dig.sv` 內部的 `SDAO` 暫存器輸出) 在頂層被對接至類比端的 `naSDAO`。
  - 在類比端，`naSDAO` 透過 **3 級反向器** 驅動 `SDA_PL`。
  - 本核心模型之 `SDAO` 已配置為**主動低電平**：當數位欲驅動 ACK (拉低 SDA) 時，`SDAO` 輸出為 `0` $\rightarrow$ 經過 3 級反向後，類比 Gate `SDA_PL` 為 `1` $\rightarrow$ NMOS 導通，SDA 成功下拉。此行為與您的實體類比電路結構 100% 契合。

---

## 📈 測試平台模擬之 8 步 SAR Trim 算法說明

驗證測試平台中執行的 SAR (逐次逼近暫存器) 演算法邏輯如下：
1. **上電初始化**： VIN 於 20us 內從 0V 爬升至 3.3V。當 `d_UVLO` 釋放後，數位核心透過 `EFUSE_ADDR` (0x00~0x7F) 從外部 eFUSE ROM 自動讀取資料。載入至位址 `7'h10` 時，其值 `8'h20` 將自動映射載入至 `0x89` 暫存器的 `<7:2>` 位元。
2. **進入測試模式**：透過 I2C 送出裝置地址，接著送入 key 序列以解鎖。
3. **配置暫存器**：寫入 `0xD2 = 01h` 啟用測試，寫入 `0xD0 = 0Eh` 設定 Block 與步進。
4. **讀取初始值**：此時讀取的 `0x89<7:2>` 應為預設載入的 `100000` (即 32)。
5. **SAR 逐次逼近逼近過程 (6 步)**：
   - 每次迴圈將測試位元 (從 MSB bit 5 到 LSB bit 0) 設為 `1` 並透過 I2C 寫入。
   - 等待 20us。
   - 採樣類比反饋 `d_SAR_SIG`。若為高電平 (表示當前值過高)，將測試位元清除為 `0`；若為低電平，則保留為 `1`。
   - 進行下一個位元的試探。
   - 6 個位元試探結束後，將最終確定的校準碼寫入暫存器，順利完成 Trim 流程。
