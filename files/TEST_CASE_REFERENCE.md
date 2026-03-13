# AES S-Box Test Case: 0x53 → 0x9C
## Expected Intermediate Values

This document provides the expected intermediate values at each stage of the AES S-Box 
transformation for the test input 0x53, which should produce output 0x9C.

---

## Stage-by-Stage Breakdown

### Stage 1: Input
```
A = 0x53 = 01010011 (binary)
```

### Stage 2: Isomorphic Mapping (T)
```
Input:  A = 0x53 = 01010011
Output: B = 0xAF = 10101111
```
**Verification:** Row 2 in requirements table confirms B = 10101111 (0xAF)

### Stage 3: Nibble Splitter
```
B     = 10101111 (0xAF)
B_H   = 1010 (0xA) - High nibble
B_L   = 1111 (0xF) - Low nibble
```
**Verification:** Row 3 confirms AH=1010 (0xA), AL=1111 (0xF)

### Stage 4: GF(2^4) Squarer
```
Input:  AH = 1010 (0xA)
Output: AH² = 1110 (0xE)
```
**Verification:** Row 4 confirms Squarer output = 1110 (0xE)

### Stage 5: Lambda Multiplier (λ = 0xE)
```
Input:  AH² = 1110 (0xE)
Output: AH² × λ = 1001 (0x9)
```
**Verification:** Row 5 confirms Lambda mult output = 1001 (0x9)

### Stage 6: GF(2^4) Multiplier L (AH × AL)
```
Input:  AH = 1010 (0xA), AL = 1111 (0xF)
Output: AH × AL = 1101 (0xD)
```
**Verification:** Row 6 confirms GF(24) Mult = 1101 (0xD)

### Stage 7: Central XOR (Z = AH² × λ ⊕ AH × AL)
```
Input:  0x9 ⊕ 0xD
        1001 ⊕ 1101
Output: Z = 0100 (0x4)
```
**Note:** This is the combined result from rows 7-10 XOR gates

### Stage 8: GF(2^4) Inverter
```
Input:  Z = 0100 (0x4)
Output: D = Z^(-1) = 1101 (0xD)
```
**Verification:** Row 11 shows Inversion output = 1101 (0xD)
**Note:** In GF(2^4), 4^(-1) = D (see inversion lookup table)

### Stage 9: Sum XOR (AH ⊕ AL)
```
Input:  AH = 1010 (0xA), AL = 1111 (0xF)
        1010 ⊕ 1111
Output: 0101 (0x5)
```
**Verification:** Row 12 shows Sum = 0101 (0x5)

### Stage 10: GF(2^4) Multiplier TR (QH = D × AH)
```
Input:  D = 1101 (0xD), AH = 1010 (0xA)
Output: QH = D × AH = 1101 (0xD)
```
**Verification:** Row 13 confirms QH = 1101 (0xD)

### Stage 11: GF(2^4) Multiplier BR (QL = D × Sum)
```
Input:  D = 1101 (0xD), Sum = 0101 (0x5)
Output: QL = D × Sum = 1110 (0xE)
```
**Verification:** Row 14 confirms QL = 1110 (0xE)

### Stage 12: Combine Q
```
QH = 1101 (0xD)
QL = 1110 (0xE)
Q  = 11011110 (0xDE)
```
**Verification:** Row 15 confirms Q = 11011110 (0xDE)

### Stage 13: Inverse Isomorphic Mapping (T^(-1))
```
Input:  Q = 0xDE = 11011110
Output: X = 0xFF = 11111111
```
**Verification:** Row 15 shows T^(-1) output = 11111111 (0xFF)

### Stage 14: Affine Transformation (M × X ⊕ {63})
```
Input:  X = 0xFF = 11111111
Output: Y = 0x9C = 10011100
```
**Verification:** Row 16-17 confirm final output = 10011100 (0x9C)

---

## Summary Table

| Stage | Block | Input | Output |
|-------|-------|-------|--------|
| 1 | Input Pins | - | 0x53 |
| 2 | Isomorphic Map | 0x53 | 0xAF |
| 3 | Nibble Split | 0xAF | AH=0xA, AL=0xF |
| 4 | Squarer | 0xA | 0xE |
| 5 | Lambda Mult | 0xE | 0x9 |
| 6 | GF(24) Mult L | 0xA, 0xF | 0xD |
| 7 | XOR Sum | 0x9, 0xD | 0x4 |
| 8 | Inverter | 0x4 | 0xD |
| 9 | Sum XOR | 0xA, 0xF | 0x5 |
| 10 | GF(24) Mult TR | 0xD, 0xA | 0xD |
| 11 | GF(24) Mult BR | 0xD, 0x5 | 0xE |
| 12 | Combine | 0xD, 0xE | 0xDE |
| 13 | Inv-Iso Map | 0xDE | 0xFF |
| 14 | Affine Trans | 0xFF | **0x9C** |

---

## GF(2^4) Operations Reference

### GF(2^4) Inversion Table
Used in Stage 8 (Inverter)

| x | x^(-1) | | x | x^(-1) |
|---|--------|---|---|--------|
| 0 | 0 | | 8 | F |
| 1 | 1 | | 9 | 2 |
| 2 | 9 | | A | C |
| 3 | E | | B | 5 |
| **4** | **D** | | C | A |
| 5 | B | | D | 4 |
| 6 | 7 | | E | 3 |
| 7 | 6 | | F | 8 |

**Our case:** Z = 4, so D = 4^(-1) = **D** ✓

### Affine Transform Constant
```
C = 0x63 = 01100011 (binary)
```
This constant is XORed with M × X to produce the final output.

---

## Verification Checklist

When testing your implementation, verify these key checkpoints:

- [ ] Input 0x53 produces intermediate B = 0xAF after isomorphic mapping
- [ ] Squarer produces 0xE from input 0xA
- [ ] Lambda multiplier produces 0x9 from 0xE
- [ ] GF(2^4) multiplier L produces 0xD from (0xA, 0xF)
- [ ] XOR produces 0x4 from (0x9, 0xD)
- [ ] Inverter produces 0xD from 0x4
- [ ] GF(2^4) multiplier TR produces 0xD from (0xD, 0xA)
- [ ] GF(2^4) multiplier BR produces 0xE from (0xD, 0x5)
- [ ] Inverse isomorphic mapping produces 0xFF from 0xDE
- [ ] **Final output is 0x9C** ✓

---

## Important Notes

1. **This is NOT the standard AES S-Box:**
   - Standard AES S-Box: 0x53 → 0xED
   - Your implementation: 0x53 → 0x9C
   - The matrices T, T^(-1), and M are customized for this specific design

2. **All operations are in GF(2):**
   - Addition is XOR
   - No carrying in arithmetic operations

3. **GF(2^4) operations:**
   - Defined by specific polynomial basis
   - Multiplication follows reduction polynomial
   - Inversion uses lookup table

---

**Last Updated:** Based on requirements document images provided
**Test Input:** 0x53
**Expected Output:** 0x9C ✓
