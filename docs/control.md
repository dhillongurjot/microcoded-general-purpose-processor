# Control words and implementation notes

The table uses hexadecimal values at the ALU input. Both arithmetic builds operate on unsigned 8-bit words. Results wrap modulo 256, and both sign outputs remain low.

| State | OP | ALU 1 | ALU 2 |
| ---: | ---: | --- | --- |
| 0 | 0001 | A + B | A + 2 |
| 1 | 0002 | A − B | Logical right shift B by 2 |
| 2 | 0004 | NOT A | Shift A right by 4 and fill the upper nibble with ones |
| 3 | 0008 | A NAND B | Smaller of A and B |
| 4 | 0010 | A NOR B | Rotate A right by 2 |
| 5 | 0020 | A AND B | Reverse the eight bits of B |
| 6 | 0040 | A XOR B | A XOR B |
| 7 | 0080 | A OR B | A + B − 4 |
| 8 | 0100 | A XNOR B | 0xFF |

All other OP values produce zero in both arithmetic builds. The decoder output uses ascending indices 0 to 15. The ALUs use descending indices 15 to 0. The VHDL testbench connects the vectors by position, so decoder index 15 drives ALU bit 0.

## Register timing

The [operand registers](../src/register8.vhd) and controller have asynchronous active-low reset. The ALU result has no reset input. On the first rising edge after reset release the registers capture A and B while ALU 1 adds the cleared operands. The test checks this initial zero separately.

For the example in the README, 0x85 XOR 0xB9 gives 0x3C. Inverting all eight bits gives 0xC3. The next operation adds the same inputs and retains the low byte of 0x13E.

## Building in Quartus

Use a Quartus installation with Cyclone II support for the original DE2. Create a project for the board device and select one row below. Add the listed files from [src](../src/) along with the common components. Set the top-level entity to the BDF stem.

Common sources are register8.vhd, fsm_lab6_2.vhd, decoder_3.vhd and seg7.vhd.

| Top level | Additional sources |
| --- | --- |
| lab6 | lab6.bdf, alu.vhd |
| lab6_2 | lab6_2.bdf, alu2.vhd |
| lab6_3 | lab6_3.bdf, alu3.vhd, sseg3.vhd |

The archive contains schematics and individual components. Project settings, board pin assignments and timing constraints must be supplied separately. Confirm the decoder bus direction in the compiled design. The GHDL testbench models the intended connection and does not elaborate the BDF wiring.

## Earlier components

The project retains intermediate designs. In particular, fsm_lab6.vhd has ten states. All three top-level BDF files instantiate fsm_lab6_2, which has nine states per sequence. The standalone dec4to16.vhd uses a different bit order from decoder_3. Its case choices were corrected to five bits to match the enable bit plus the four-bit selector.

The public reference sequence differs from the original board data. The simulated operands are an example chosen to reproduce the displayed result. The photo alone does not establish the original switch settings.
