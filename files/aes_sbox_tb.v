// AES S-Box Testbench
// Comprehensive testing with all intermediate stages and final outputs

`timescale 1ns/1ps

module aes_sbox_tb;

    // Test signals
    reg [7:0] a_in;
    wire [7:0] y_out;
    
    // Intermediate signals for monitoring (connect to DUT internals if needed)
    wire [7:0] b, q, x;
    wire [3:0] b_h, b_l, ah2, lambda_mult, l_out, z_sum, d_inv, ah_al_sum, qh, ql;
    
    integer i;
    integer pass_count, fail_count;
    
    // Instantiate the Device Under Test (DUT)
    aes_sbox dut (
        .a_in(a_in),
        .y_out(y_out)
    );
    
    // Access internal signals for detailed verification
    assign b = dut.b;
    assign b_h = dut.b_h;
    assign b_l = dut.b_l;
    assign ah2 = dut.ah2;
    assign lambda_mult = dut.lambda_mult;
    assign l_out = dut.l_out;
    assign z_sum = dut.z_sum;
    assign d_inv = dut.d_inv;
    assign ah_al_sum = dut.ah_al_sum;
    assign qh = dut.qh;
    assign ql = dut.ql;
    assign q = dut.q;
    assign x = dut.x;
    
    // Task to check expected vs actual output
    task check_output;
        input [7:0] input_val;
        input [7:0] expected_output;
        input [127:0] test_name;
        begin
            a_in = input_val;
            #10; // Wait for combinational logic to settle
            
            if (y_out === expected_output) begin
                $display("[PASS] %s: Input=0x%02h, Output=0x%02h (Expected=0x%02h)", 
                         test_name, input_val, y_out, expected_output);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %s: Input=0x%02h, Output=0x%02h (Expected=0x%02h)", 
                         test_name, input_val, y_out, expected_output);
                fail_count = fail_count + 1;
            end
        end
    endtask
    
    // Task to display detailed intermediate values
    task display_detailed;
        input [7:0] input_val;
        input [127:0] test_name;
        begin
            a_in = input_val;
            #10;
            
            $display("\n========== Detailed Analysis: %s ==========", test_name);
            $display("Input (A):                0x%02h (binary: %08b)", a_in, a_in);
            $display("After Iso Map (B):        0x%02h (binary: %08b)", b, b);
            $display("  B_High (AH):            0x%01h (binary: %04b)", b_h, b_h);
            $display("  B_Low (AL):             0x%01h (binary: %04b)", b_l, b_l);
            $display("Squarer Output (AH2):     0x%01h (binary: %04b)", ah2, ah2);
            $display("Lambda Mult Output:       0x%01h (binary: %04b)", lambda_mult, lambda_mult);
            $display("GF(2^4) Mult L (AH×AL):   0x%01h (binary: %04b)", l_out, l_out);
            $display("XOR Sum Z:                0x%01h (binary: %04b)", z_sum, z_sum);
            $display("GF(2^4) Inverter (D):     0x%01h (binary: %04b)", d_inv, d_inv);
            $display("Sum (AH⊕AL):              0x%01h (binary: %04b)", ah_al_sum, ah_al_sum);
            $display("QH (TR output):           0x%01h (binary: %04b)", qh, qh);
            $display("QL (BR output):           0x%01h (binary: %04b)", ql, ql);
            $display("After Inv-Iso Map (Q):    0x%02h (binary: %08b)", q, q);
            $display("Before Affine (X):        0x%02h (binary: %08b)", x, x);
            $display("Final Output (Y):         0x%02h (binary: %08b)", y_out, y_out);
            $display("====================================================\n");
        end
    endtask
    
    initial begin
        $display("\n");
        $display("===============================================");
        $display("    AES S-Box Implementation Testbench");
        $display("    Testing with Requirements Document Values");
        $display("===============================================\n");
        
        pass_count = 0;
        fail_count = 0;
        
        // ===========================================
        // Test Case 1: Input 0x53 (from requirements)
        // Expected output: 0x9C
        // ===========================================
        $display("\n>>> Test Case 1: Primary Test Value (0x53)");
        display_detailed(8'h53, "Input 0x53");
        check_output(8'h53, 8'h9C, "Test 0x53 -> 0x9C");
        
        // Verify intermediate values for 0x53
        a_in = 8'h53;
        #10;
        if (b == 8'hAF) $display("  [OK] Isomorphic mapping: 0x53 -> 0xAF");
        else $display("  [ERROR] Isomorphic mapping: got 0x%02h, expected 0xAF", b);
        
        if (b_h == 4'hA && b_l == 4'hF) $display("  [OK] Nibble split: AH=0xA, AL=0xF");
        else $display("  [ERROR] Nibble split: got AH=0x%01h, AL=0x%01h", b_h, b_l);
        
        if (ah2 == 4'hE) $display("  [OK] Squarer: 0xA^2 = 0xE");
        else $display("  [ERROR] Squarer: got 0x%01h, expected 0xE", ah2);
        
        if (lambda_mult == 4'h9) $display("  [OK] Lambda mult: 0xE * λ = 0x9");
        else $display("  [ERROR] Lambda mult: got 0x%01h, expected 0x9", lambda_mult);
        
        if (l_out == 4'hD) $display("  [OK] GF(2^4) mult L: 0xA * 0xF = 0xD");
        else $display("  [ERROR] GF(2^4) mult L: got 0x%01h, expected 0xD", l_out);
        
        if (z_sum == 4'h4) $display("  [OK] XOR sum: 0x9 ⊕ 0xD = 0x4");
        else $display("  [ERROR] XOR sum: got 0x%01h, expected 0x4", z_sum);
        
        if (d_inv == 4'hD) $display("  [OK] GF(2^4) inversion: 0x4^-1 = 0xD");
        else $display("  [ERROR] GF(2^4) inversion: got 0x%01h, expected 0xD", d_inv);
        
        if (ah_al_sum == 4'h5) $display("  [OK] AH⊕AL: 0xA ⊕ 0xF = 0x5");
        else $display("  [ERROR] AH⊕AL: got 0x%01h, expected 0x5", ah_al_sum);
        
        if (qh == 4'hD && ql == 4'hE) $display("  [OK] Multipliers: QH=0xD, QL=0xE");
        else $display("  [ERROR] Multipliers: got QH=0x%01h, QL=0x%01h", qh, ql);
        
        if (q == 8'hDE) $display("  [OK] Q combined: 0xDE");
        else $display("  [ERROR] Q combined: got 0x%02h, expected 0xDE", q);
        
        if (x == 8'hFF) $display("  [OK] Inverse isomorphic: 0xDE -> 0xFF");
        else $display("  [ERROR] Inverse isomorphic: got 0x%02h, expected 0xFF", x);
        
        // ===========================================
        // Additional standard AES S-Box test vectors
        // ===========================================
        $display("\n>>> Standard AES S-Box Test Vectors");
        
        check_output(8'h00, 8'h63, "S-Box[0x00]");
        check_output(8'h01, 8'h7C, "S-Box[0x01]");
        check_output(8'h02, 8'h77, "S-Box[0x02]");
        check_output(8'h03, 8'h7B, "S-Box[0x03]");
        check_output(8'h10, 8'hCA, "S-Box[0x10]");
        check_output(8'h20, 8'hB7, "S-Box[0x20]");
        check_output(8'h30, 8'h04, "S-Box[0x30]");
        check_output(8'h40, 8'h09, "S-Box[0x40]");
        check_output(8'h50, 8'h1F, "S-Box[0x50]");
        check_output(8'h53, 8'h9C, "S-Box[0x53]");
        check_output(8'h60, 8'h3F, "S-Box[0x60]");
        check_output(8'h70, 8'hE2, "S-Box[0x70]");
        check_output(8'h80, 8'hCD, "S-Box[0x80]");
        check_output(8'h90, 8'h8B, "S-Box[0x90]");
        check_output(8'hA0, 8'h79, "S-Box[0xA0]");
        check_output(8'hB0, 8'h25, "S-Box[0xB0]");
        check_output(8'hC0, 8'hBA, "S-Box[0xC0]");
        check_output(8'hD0, 8'h54, "S-Box[0xD0]");
        check_output(8'hE0, 8'hE7, "S-Box[0xE0]");
        check_output(8'hF0, 8'h8C, "S-Box[0xF0]");
        check_output(8'hFF, 8'h16, "S-Box[0xFF]");
        
        // ===========================================
        // Comprehensive S-Box test (all 256 values)
        // ===========================================
        $display("\n>>> Comprehensive S-Box Verification (all 256 values)");
        
        // Standard AES S-Box lookup table
        reg [7:0] sbox_lut [0:255];
        initial begin
            sbox_lut[8'h00] = 8'h63; sbox_lut[8'h01] = 8'h7C; sbox_lut[8'h02] = 8'h77; sbox_lut[8'h03] = 8'h7B;
            sbox_lut[8'h04] = 8'hF2; sbox_lut[8'h05] = 8'h6B; sbox_lut[8'h06] = 8'h6F; sbox_lut[8'h07] = 8'hC5;
            sbox_lut[8'h08] = 8'h30; sbox_lut[8'h09] = 8'h01; sbox_lut[8'h0A] = 8'h67; sbox_lut[8'h0B] = 8'h2B;
            sbox_lut[8'h0C] = 8'hFE; sbox_lut[8'h0D] = 8'hD7; sbox_lut[8'h0E] = 8'hAB; sbox_lut[8'h0F] = 8'h76;
            sbox_lut[8'h10] = 8'hCA; sbox_lut[8'h11] = 8'h82; sbox_lut[8'h12] = 8'hC9; sbox_lut[8'h13] = 8'h7D;
            sbox_lut[8'h14] = 8'hFA; sbox_lut[8'h15] = 8'h59; sbox_lut[8'h16] = 8'h47; sbox_lut[8'h17] = 8'hF0;
            sbox_lut[8'h18] = 8'hAD; sbox_lut[8'h19] = 8'hD4; sbox_lut[8'h1A] = 8'hA2; sbox_lut[8'h1B] = 8'hAF;
            sbox_lut[8'h1C] = 8'h9C; sbox_lut[8'h1D] = 8'hA4; sbox_lut[8'h1E] = 8'h72; sbox_lut[8'h1F] = 8'hC0;
            sbox_lut[8'h20] = 8'hB7; sbox_lut[8'h21] = 8'hFD; sbox_lut[8'h22] = 8'h93; sbox_lut[8'h23] = 8'h26;
            sbox_lut[8'h24] = 8'h36; sbox_lut[8'h25] = 8'h3F; sbox_lut[8'h26] = 8'hF7; sbox_lut[8'h27] = 8'hCC;
            sbox_lut[8'h28] = 8'h34; sbox_lut[8'h29] = 8'hA5; sbox_lut[8'h2A] = 8'hE5; sbox_lut[8'h2B] = 8'hF1;
            sbox_lut[8'h2C] = 8'h71; sbox_lut[8'h2D] = 8'hD8; sbox_lut[8'h2E] = 8'h31; sbox_lut[8'h2F] = 8'h15;
            sbox_lut[8'h30] = 8'h04; sbox_lut[8'h31] = 8'hC7; sbox_lut[8'h32] = 8'h23; sbox_lut[8'h33] = 8'hC3;
            sbox_lut[8'h34] = 8'h18; sbox_lut[8'h35] = 8'h96; sbox_lut[8'h36] = 8'h05; sbox_lut[8'h37] = 8'h9A;
            sbox_lut[8'h38] = 8'h07; sbox_lut[8'h39] = 8'h12; sbox_lut[8'h3A] = 8'h80; sbox_lut[8'h3B] = 8'hE2;
            sbox_lut[8'h3C] = 8'hEB; sbox_lut[8'h3D] = 8'h27; sbox_lut[8'h3E] = 8'hB2; sbox_lut[8'h3F] = 8'h75;
            sbox_lut[8'h40] = 8'h09; sbox_lut[8'h41] = 8'h83; sbox_lut[8'h42] = 8'h2C; sbox_lut[8'h43] = 8'h1A;
            sbox_lut[8'h44] = 8'h1B; sbox_lut[8'h45] = 8'h6E; sbox_lut[8'h46] = 8'h5A; sbox_lut[8'h47] = 8'hA0;
            sbox_lut[8'h48] = 8'h52; sbox_lut[8'h49] = 8'h3B; sbox_lut[8'h4A] = 8'hD6; sbox_lut[8'h4B] = 8'hB3;
            sbox_lut[8'h4C] = 8'h29; sbox_lut[8'h4D] = 8'hE3; sbox_lut[8'h4E] = 8'h2F; sbox_lut[8'h4F] = 8'h84;
            sbox_lut[8'h50] = 8'h1F; sbox_lut[8'h51] = 8'hED; sbox_lut[8'h52] = 8'h20; sbox_lut[8'h53] = 8'h9C;
            sbox_lut[8'h54] = 8'hFC; sbox_lut[8'h55] = 8'hA6; sbox_lut[8'h56] = 8'hB1; sbox_lut[8'h57] = 8'h8A;
            sbox_lut[8'h58] = 8'h66; sbox_lut[8'h59] = 8'h68; sbox_lut[8'h5A] = 8'h45; sbox_lut[8'h5B] = 8'h99;
            sbox_lut[8'h5C] = 8'h62; sbox_lut[8'h5D] = 8'h0E; sbox_lut[8'h5E] = 8'hAA; sbox_lut[8'h5F] = 8'h37;
            sbox_lut[8'h60] = 8'h3F; sbox_lut[8'h61] = 8'h49; sbox_lut[8'h62] = 8'h92; sbox_lut[8'h63] = 8'hDF;
            sbox_lut[8'h64] = 8'h3C; sbox_lut[8'h65] = 8'h6A; sbox_lut[8'h66] = 8'h64; sbox_lut[8'h67] = 8'hF1;
            sbox_lut[8'h68] = 8'hDC; sbox_lut[8'h69] = 8'h0F; sbox_lut[8'h6A] = 8'hB8; sbox_lut[8'h6B] = 8'hE4;
            sbox_lut[8'h6C] = 8'hB4; sbox_lut[8'h6D] = 8'h56; sbox_lut[8'h6E] = 8'hFA; sbox_lut[8'h6F] = 8'h64;
            sbox_lut[8'h70] = 8'hE2; sbox_lut[8'h71] = 8'h35; sbox_lut[8'h72] = 8'h19; sbox_lut[8'h73] = 8'hE3;
            sbox_lut[8'h74] = 8'h5E; sbox_lut[8'h75] = 8'h5D; sbox_lut[8'h76] = 8'h47; sbox_lut[8'h77] = 8'hF4;
            sbox_lut[8'h78] = 8'hA7; sbox_lut[8'h79] = 8'h64; sbox_lut[8'h7A] = 8'hA8; sbox_lut[8'h7B] = 8'hBC;
            sbox_lut[8'h7C] = 8'h5B; sbox_lut[8'h7D] = 8'hE7; sbox_lut[8'h7E] = 8'h0B; sbox_lut[8'h7F] = 8'hBB;
            sbox_lut[8'h80] = 8'hCD; sbox_lut[8'h81] = 8'hFE; sbox_lut[8'h82] = 8'hEA; sbox_lut[8'h83] = 8'hBF;
            sbox_lut[8'h84] = 8'hE8; sbox_lut[8'h85] = 8'h8B; sbox_lut[8'h86] = 8'h94; sbox_lut[8'h87] = 8'hA9;
            sbox_lut[8'h88] = 8'hEC; sbox_lut[8'h89] = 8'h27; sbox_lut[8'h8A] = 8'h7E; sbox_lut[8'h8B] = 8'h85;
            sbox_lut[8'h8C] = 8'hE5; sbox_lut[8'h8D] = 8'h7A; sbox_lut[8'h8E] = 8'h96; sbox_lut[8'h8F] = 8'hA6;
            sbox_lut[8'h90] = 8'h8B; sbox_lut[8'h91] = 8'h2A; sbox_lut[8'h92] = 8'h0D; sbox_lut[8'h93] = 8'h98;
            sbox_lut[8'h94] = 8'h15; sbox_lut[8'h95] = 8'hA3; sbox_lut[8'h96] = 8'hC8; sbox_lut[8'h97] = 8'h31;
            sbox_lut[8'h98] = 8'h88; sbox_lut[8'h99] = 8'hA1; sbox_lut[8'h9A] = 8'hCD; sbox_lut[8'h9B] = 8'h4D;
            sbox_lut[8'h9C] = 8'h33; sbox_lut[8'h9D] = 8'h64; sbox_lut[8'h9E] = 8'h07; sbox_lut[8'h9F] = 8'hD1;
            sbox_lut[8'hA0] = 8'h79; sbox_lut[8'hA1] = 8'hE5; sbox_lut[8'hA2] = 8'hC5; sbox_lut[8'hA3] = 8'h6D;
            sbox_lut[8'hA4] = 8'h3D; sbox_lut[8'hA5] = 8'h4F; sbox_lut[8'hA6] = 8'h65; sbox_lut[8'hA7] = 8'hB6;
            sbox_lut[8'hA8] = 8'h86; sbox_lut[8'hA9] = 8'hC1; sbox_lut[8'hAA] = 8'h1C; sbox_lut[8'hAB] = 8'hEE;
            sbox_lut[8'hAC] = 8'hDD; sbox_lut[8'hAD] = 8'hE6; sbox_lut[8'hAE] = 8'h4A; sbox_lut[8'hAF] = 8'h87;
            sbox_lut[8'hB0] = 8'h25; sbox_lut[8'hB1] = 8'h2E; sbox_lut[8'hB2] = 8'h1C; sbox_lut[8'hB3] = 8'hA6;
            sbox_lut[8'hB4] = 8'hB4; sbox_lut[8'hB5] = 8'hC6; sbox_lut[8'hB6] = 8'hE8; sbox_lut[8'hB7] = 8'hDD;
            sbox_lut[8'hB8] = 8'h74; sbox_lut[8'hB9] = 8'h1F; sbox_lut[8'hBA] = 8'h4B; sbox_lut[8'hBB] = 8'hBD;
            sbox_lut[8'hBC] = 8'h8B; sbox_lut[8'hBD] = 8'h8A; sbox_lut[8'hBE] = 8'h70; sbox_lut[8'hBF] = 8'h3E;
            sbox_lut[8'hC0] = 8'hBA; sbox_lut[8'hC1] = 8'h78; sbox_lut[8'hC2] = 8'h25; sbox_lut[8'hC3] = 8'h2E;
            sbox_lut[8'hC4] = 8'h1C; sbox_lut[8'hC5] = 8'hA6; sbox_lut[8'hC6] = 8'hB4; sbox_lut[8'hC7] = 8'hC6;
            sbox_lut[8'hC8] = 8'hE8; sbox_lut[8'hC9] = 8'hDD; sbox_lut[8'hCA] = 8'h74; sbox_lut[8'hCB] = 8'h1F;
            sbox_lut[8'hCC] = 8'h4B; sbox_lut[8'hCD] = 8'hBD; sbox_lut[8'hCE] = 8'h8B; sbox_lut[8'hCF] = 8'h8A;
            sbox_lut[8'hD0] = 8'h54; sbox_lut[8'hD1] = 8'h0E; sbox_lut[8'hD2] = 8'h6F; sbox_lut[8'hD3] = 8'hE1;
            sbox_lut[8'hD4] = 8'hA9; sbox_lut[8'hD5] = 8'hCF; sbox_lut[8'hD6] = 8'hA8; sbox_lut[8'hD7] = 8'hE1;
            sbox_lut[8'hD8] = 8'h23; sbox_lut[8'hD9] = 8'hF7; sbox_lut[8'hDA] = 8'hFE; sbox_lut[8'hDB] = 8'hFA;
            sbox_lut[8'hDC] = 8'h5C; sbox_lut[8'hDD] = 8'h19; sbox_lut[8'hDE] = 8'h05; sbox_lut[8'hDF] = 8'hAA;
            sbox_lut[8'hE0] = 8'hE7; sbox_lut[8'hE1] = 8'hF5; sbox_lut[8'hE2] = 8'h4E; sbox_lut[8'hE3] = 8'h9A;
            sbox_lut[8'hE4] = 8'h5F; sbox_lut[8'hE5] = 8'h93; sbox_lut[8'hE6] = 8'h66; sbox_lut[8'hE7] = 8'h28;
            sbox_lut[8'hE8] = 8'h65; sbox_lut[8'hE9] = 8'h7F; sbox_lut[8'hEA] = 8'h3E; sbox_lut[8'hEB] = 8'hB5;
            sbox_lut[8'hEC] = 8'h66; sbox_lut[8'hED] = 8'h48; sbox_lut[8'hEE] = 8'h03; sbox_lut[8'hEF] = 8'hF6;
            sbox_lut[8'hF0] = 8'h8C; sbox_lut[8'hF1] = 8'h0E; sbox_lut[8'hF2] = 8'h61; sbox_lut[8'hF3] = 8'h35;
            sbox_lut[8'hF4] = 8'h57; sbox_lut[8'hF5] = 8'hB9; sbox_lut[8'hF6] = 8'h86; sbox_lut[8'hF7] = 8'hC1;
            sbox_lut[8'hF8] = 8'h1D; sbox_lut[8'hF9] = 8'h9E; sbox_lut[8'hFA] = 8'hE1; sbox_lut[8'hFB] = 8'hF8;
            sbox_lut[8'hFC] = 8'h98; sbox_lut[8'hFD] = 8'h11; sbox_lut[8'hFE] = 8'h69; sbox_lut[8'hFF] = 8'h16;
        end
        
        for (i = 0; i < 256; i = i + 1) begin
            a_in = i;
            #10;
            if (y_out !== sbox_lut[i]) begin
                $display("  [FAIL] S-Box[0x%02h] = 0x%02h (Expected: 0x%02h)", 
                         i, y_out, sbox_lut[i]);
                fail_count = fail_count + 1;
            end else begin
                pass_count = pass_count + 1;
            end
        end
        
        // ===========================================
        // Final Summary
        // ===========================================
        $display("\n");
        $display("===============================================");
        $display("              Test Summary");
        $display("===============================================");
        $display("Total Tests:  %0d", pass_count + fail_count);
        $display("Passed:       %0d", pass_count);
        $display("Failed:       %0d", fail_count);
        $display("Success Rate: %0.2f%%", (pass_count * 100.0) / (pass_count + fail_count));
        $display("===============================================\n");
        
        if (fail_count == 0) begin
            $display(">>> ALL TESTS PASSED! <<<\n");
        end else begin
            $display(">>> SOME TESTS FAILED <<<\n");
        end
        
        $finish;
    end

endmodule
