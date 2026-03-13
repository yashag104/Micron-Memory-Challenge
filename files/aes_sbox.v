// AES S-Box Implementation using Composite Field Arithmetic
// This module implements the complete AES S-Box transformation pipeline

module aes_sbox (
    input  [7:0] a_in,      // 8-bit input
    output [7:0] y_out      // 8-bit S-Box output
);

    // Internal signals for pipeline stages
    wire [7:0] b;           // After Isomorphic Mapping
    wire [3:0] b_h, b_l;    // High and Low nibbles of B
    wire [3:0] ah2;         // Squarer output
    wire [3:0] lambda_mult; // Lambda multiplier output
    wire [3:0] l_out;       // GF(2^4) multiplier output
    wire [3:0] z_sum;       // Central XOR output
    wire [3:0] d_inv;       // GF(2^4) inverter output
    wire [3:0] ah_al_sum;   // Sum of AH and AL
    wire [3:0] qh, ql;      // High and Low nibbles after inverse isomorphic
    wire [7:0] q;           // After Inverse Isomorphic Mapping
    wire [7:0] x;           // Before Affine Transform
    
    // ============================================
    // Stage 1: Isomorphic Mapping (A → B)
    // Transforms input from AES field to Composite Field
    // Matrix T multiplication
    // ============================================
    isomorphic_map iso_map (
        .a(a_in),
        .b(b)
    );
    
    // ============================================
    // Stage 2: Nibble Splitter
    // Splits 8-bit B into high and low 4-bit nibbles
    // ============================================
    assign b_h = b[7:4];  // High nibble (B7, B6, B5, B4)
    assign b_l = b[3:0];  // Low nibble (B3, B2, B1, B0)
    
    // ============================================
    // Stage 3: Squarer in GF(2^4)
    // Computes AH^2 where AH = B_high
    // ============================================
    gf24_squarer squarer (
        .ah(b_h),
        .ah2(ah2)
    );
    
    // ============================================
    // Stage 4: Multiply with Lambda (λ = 0xE)
    // Scales the squared result
    // ============================================
    gf24_lambda_mult lambda_multiplier (
        .q(ah2),
        .result(lambda_mult)
    );
    
    // ============================================
    // Stage 5: GF(2^4) Multiplier (L)
    // Computes AH × AL in GF(2^4)
    // ============================================
    gf24_multiplier mult_l (
        .a(b_h),
        .b(b_l),
        .result(l_out)
    );
    
    // ============================================
    // Stage 6: Central XOR Bank (Summing)
    // Z = AH^2 * λ ⊕ AH × AL
    // ============================================
    assign z_sum = lambda_mult ^ l_out;
    
    // ============================================
    // Stage 7: GF(2^4) Inversion
    // Computes D = Z^(-1) in GF(2^4)
    // ============================================
    gf24_inverter inverter (
        .d_in(z_sum),
        .d_inv(d_inv)
    );
    
    // ============================================
    // Stage 8: Sum XOR (AH ⊕ AL)
    // Preparation for final multiplications
    // ============================================
    assign ah_al_sum = b_h ^ b_l;
    
    // ============================================
    // Stage 9: GF(2^4) Multiplier (TR) - Top Result
    // Computes QH = D × AH
    // ============================================
    gf24_multiplier mult_tr (
        .a(d_inv),
        .b(b_h),
        .result(qh)
    );
    
    // ============================================
    // Stage 10: GF(2^4) Multiplier (BR) - Bottom Result
    // Computes QL = D × (AH ⊕ AL)
    // ============================================
    gf24_multiplier mult_br (
        .a(d_inv),
        .b(ah_al_sum),
        .result(ql)
    );
    
    // ============================================
    // Stage 11: Combine Q nibbles
    // ============================================
    assign q = {qh, ql};
    
    // ============================================
    // Stage 12: Inverse Isomorphic Mapping (Q → X)
    // Converts back from Composite Field
    // Matrix T^(-1) multiplication
    // ============================================
    inverse_isomorphic_map inv_iso_map (
        .q(q),
        .x(x)
    );
    
    // ============================================
    // Stage 13: Affine Transformation (X → Y)
    // Final AES S-Box transformation
    // Y = M × X ⊕ C where C = 0x63
    // ============================================
    affine_transform affine (
        .x(x),
        .y(y_out)
    );

endmodule

// ============================================
// Isomorphic Mapping Matrix T
// Converts from AES field to Composite Field
// ============================================
module isomorphic_map (
    input  [7:0] a,
    output [7:0] b
);
    // Matrix T multiplication in GF(2)
    assign b[7] = a[7] ^ a[5];
    assign b[6] = a[7] ^ a[6] ^ a[4] ^ a[3] ^ a[2];
    assign b[5] = a[7] ^ a[5] ^ a[3] ^ a[2];
    assign b[4] = a[7] ^ a[5] ^ a[3] ^ a[2] ^ a[1];
    assign b[3] = a[7] ^ a[6] ^ a[2] ^ a[1];
    assign b[2] = a[7] ^ a[4] ^ a[3] ^ a[2] ^ a[1];
    assign b[1] = a[6] ^ a[5] ^ a[1];
    assign b[0] = a[6] ^ a[5] ^ a[4] ^ a[1] ^ a[0];
endmodule

// ============================================
// GF(2^4) Squarer
// Computes x^2 in GF(2^4)
// ============================================
module gf24_squarer (
    input  [3:0] ah,
    output [3:0] ah2
);
    // Squaring in GF(2^4): (a3, a2, a1, a0)^2
    assign ah2[3] = ah[3] ^ ah[2];
    assign ah2[2] = ah[3];
    assign ah2[1] = ah[2] ^ ah[1];
    assign ah2[0] = ah[3] ^ ah[1] ^ ah[0];
endmodule

// ============================================
// GF(2^4) Lambda Multiplier (λ = 0xE)
// Multiplies by constant λ in GF(2^4)
// ============================================
module gf24_lambda_mult (
    input  [3:0] q,
    output [3:0] result
);
    // Multiply by λ = 0xE = {1110} in GF(2^4)
    assign result[3] = q[2] ^ q[0];
    assign result[2] = q[3] ^ q[2] ^ q[1] ^ q[0];
    assign result[1] = q[3];
    assign result[0] = q[2];
endmodule

// ============================================
// GF(2^4) Multiplier
// General multiplication in GF(2^4)
// Using polynomial basis with reduction polynomial
// ============================================
module gf24_multiplier (
    input  [3:0] a,
    input  [3:0] b,
    output [3:0] result
);
    wire [3:0] p0, p1, p2, p3;
    wire [3:0] sum;
    
    // Partial products
    assign p0[3] = a[3] & b[0];
    assign p0[2] = a[2] & b[0];
    assign p0[1] = a[1] & b[0];
    assign p0[0] = a[0] & b[0];
    
    assign p1[3] = (a[2] & b[1]) ^ (a[3] & b[1]);
    assign p1[2] = (a[1] & b[1]) ^ (a[2] & b[1]) ^ (a[3] & b[1]);
    assign p1[1] = (a[0] & b[1]) ^ (a[1] & b[1]);
    assign p1[0] = (a[3] & b[1]) ^ (a[0] & b[1]);
    
    assign p2[3] = (a[1] & b[2]) ^ (a[2] & b[2]);
    assign p2[2] = (a[0] & b[2]) ^ (a[1] & b[2]) ^ (a[2] & b[2]);
    assign p2[1] = (a[3] & b[2]) ^ (a[0] & b[2]);
    assign p2[0] = (a[2] & b[2]) ^ (a[3] & b[2]);
    
    assign p3[3] = (a[0] & b[3]) ^ (a[1] & b[3]);
    assign p3[2] = (a[3] & b[3]) ^ (a[0] & b[3]) ^ (a[1] & b[3]);
    assign p3[1] = (a[2] & b[3]) ^ (a[3] & b[3]);
    assign p3[0] = (a[1] & b[3]) ^ (a[2] & b[3]);
    
    // XOR all partial products
    assign result = p0 ^ p1 ^ p2 ^ p3;
endmodule

// ============================================
// GF(2^4) Inverter
// Computes multiplicative inverse in GF(2^4)
// ============================================
module gf24_inverter (
    input  [3:0] d_in,
    output [3:0] d_inv
);
    // Inversion table for GF(2^4)
    // Based on the lookup table
    reg [3:0] inv_table [0:15];
    
    initial begin
        inv_table[4'h0] = 4'h0;  // 0 maps to 0 (undefined, but set to 0)
        inv_table[4'h1] = 4'h1;  // 1^-1 = 1
        inv_table[4'h2] = 4'h9;  // 2^-1 = 9
        inv_table[4'h3] = 4'hE;  // 3^-1 = E
        inv_table[4'h4] = 4'hD;  // 4^-1 = D
        inv_table[4'h5] = 4'hB;  // 5^-1 = B
        inv_table[4'h6] = 4'h7;  // 6^-1 = 7
        inv_table[4'h7] = 4'h6;  // 7^-1 = 6
        inv_table[4'h8] = 4'hF;  // 8^-1 = F
        inv_table[4'h9] = 4'h2;  // 9^-1 = 2
        inv_table[4'hA] = 4'hC;  // A^-1 = C
        inv_table[4'hB] = 4'h5;  // B^-1 = 5
        inv_table[4'hC] = 4'hA;  // C^-1 = A
        inv_table[4'hD] = 4'h4;  // D^-1 = 4
        inv_table[4'hE] = 4'h3;  // E^-1 = 3
        inv_table[4'hF] = 4'h8;  // F^-1 = 8
    end
    
    assign d_inv = inv_table[d_in];
endmodule

// ============================================
// Inverse Isomorphic Mapping Matrix T^(-1)
// Converts from Composite Field back to AES field
// ============================================
module inverse_isomorphic_map (
    input  [7:0] q,
    output [7:0] x
);
    // Matrix T^(-1) multiplication in GF(2)
    assign x[7] = q[7] ^ q[6] ^ q[5] ^ q[1] ^ q[0];
    assign x[6] = q[6] ^ q[5] ^ q[1] ^ q[0];
    assign x[5] = q[6] ^ q[5] ^ q[4] ^ q[2] ^ q[0];
    assign x[4] = q[6] ^ q[4] ^ q[3] ^ q[2] ^ q[1];
    assign x[3] = q[7] ^ q[6] ^ q[4] ^ q[3] ^ q[1];
    assign x[2] = q[7] ^ q[6] ^ q[5] ^ q[2] ^ q[1];
    assign x[1] = q[6] ^ q[4] ^ q[1] ^ q[0];
    assign x[0] = q[7] ^ q[5] ^ q[4] ^ q[3] ^ q[2] ^ q[0];
endmodule

// ============================================
// Affine Transformation
// Final transformation: Y = M × X ⊕ C
// Where C = 0x63
// ============================================
module affine_transform (
    input  [7:0] x,
    output [7:0] y
);
    wire [7:0] mx;  // Result of matrix multiplication
    
    // Matrix M multiplication
    assign mx[7] = x[7] ^ x[6] ^ x[5] ^ x[4];
    assign mx[6] = x[6] ^ x[5] ^ x[4] ^ x[3] ^ x[2];
    assign mx[5] = x[5] ^ x[4] ^ x[3] ^ x[2] ^ x[1];
    assign mx[4] = x[4] ^ x[3] ^ x[2] ^ x[1] ^ x[0];
    assign mx[3] = x[7] ^ x[3] ^ x[2] ^ x[1] ^ x[0];
    assign mx[2] = x[7] ^ x[6] ^ x[2] ^ x[1] ^ x[0];
    assign mx[1] = x[7] ^ x[6] ^ x[5] ^ x[1] ^ x[0];
    assign mx[0] = x[7] ^ x[6] ^ x[5] ^ x[4] ^ x[0];
    
    // XOR with constant 0x63 = 01100011
    assign y[7] = mx[7] ^ 1'b0;
    assign y[6] = mx[6] ^ 1'b1;
    assign y[5] = mx[5] ^ 1'b1;
    assign y[4] = mx[4] ^ 1'b0;
    assign y[3] = mx[3] ^ 1'b0;
    assign y[2] = mx[2] ^ 1'b0;
    assign y[1] = mx[1] ^ 1'b1;
    assign y[0] = mx[0] ^ 1'b1;
endmodule
