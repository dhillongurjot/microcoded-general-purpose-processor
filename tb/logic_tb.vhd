library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity logic_tb is end entity;

architecture test of logic_tb is
    signal clk, en : std_logic := '0';
    signal sel : std_logic_vector(3 downto 0);
    signal active, legacy : std_logic_vector(0 to 15);
    signal a, b : unsigned(7 downto 0);
    signal op : unsigned(15 downto 0);
    signal lo, hi, lo2, hi2, digit, yn : unsigned(3 downto 0);
    signal neg, neg2 : std_logic;
begin
    dec: entity work.decoder_3 port map(sel, en, active);
    old_dec: entity work.dec4to16 port map(sel, en, legacy);
    first: entity work.alu port map(clk, a, b, op, neg, lo, hi);
    second: entity work.alu2 port map(clk, a, b, op, neg2, lo2, hi2);
    third: entity work.alu3 port map(clk, a, b, op, digit, yn);

    process
        variable x, y, combined : natural;
        variable rev : natural;
        variable want1, want2 : integer;
        variable mask : unsigned(15 downto 0);
        procedure tick is
        begin
            wait for 1 ns;
            clk <= '1'; wait for 1 ns;
            clk <= '0';
        end procedure;
    begin
        for e in 0 to 1 loop
            if e = 1 then en <= '1'; end if;
            for i in 0 to 15 loop
                sel <= std_logic_vector(to_unsigned(i, 4));
                wait for 1 ns;
                mask := to_unsigned(e * 2**i, 16);
                if i > 8 then mask := x"0000"; end if;
                assert unsigned(active) = mask report "decoder_3 select " & integer'image(i) severity failure;
                assert unsigned(legacy) = e * 2**(15-i) report "dec4to16 select " & integer'image(i) severity failure;
            end loop;
        end loop;
        report "PASS both decoders: 32 enable/select combinations each";

        digit <= x"0";
        for av in 0 to 255 loop
            x := av;
            a <= to_unsigned(x, 8);
            for bv in 0 to 255 loop
                y := bv;
                b <= to_unsigned(y, 8);
                rev := 0;
                combined := 0;
                for k in 0 to 7 loop
                    rev := 2*rev + (y / 2**k) mod 2;
                    combined := combined + ((x / 2**k) mod 2) * ((y / 2**k) mod 2) * 2**k;
                end loop;
                for i in 0 to 8 loop
                    op <= to_unsigned(2**i, 16);
                    case i is
                        when 0 => want1 := x+y; want2 := x+2;
                        when 1 => want1 := x-y; want2 := y/4;
                        when 2 => want1 := 255-x; want2 := 240+x/16;
                        when 3 =>
                            want1 := 255-combined;
                            if x < y then want2 := x; else want2 := y; end if;
                        when 4 => want1 := 255-(x+y-combined); want2 := 64*(x mod 4)+x/4;
                        when 5 => want1 := combined; want2 := rev;
                        when 6 => want1 := x+y-2*combined; want2 := want1;
                        when 7 => want1 := x+y-combined; want2 := x+y-4;
                        when 8 => want1 := 255-(x+y-2*combined); want2 := 255;
                    end case;
                    tick;
                    assert (hi & lo) = (want1 mod 256) and neg = '0'
                        report "ALU1 A,B,state:" & integer'image(x) & "," & integer'image(y) & "," & integer'image(i) severity failure;
                    assert (hi2 & lo2) = (want2 mod 256) and neg2 = '0'
                        report "ALU2 A,B,state:" & integer'image(x) & "," & integer'image(y) & "," & integer'image(i) severity failure;
                end loop;
            end loop;
        end loop;
        report "PASS ALU1 and ALU2: 589824 active cases each";
        for i in 0 to 2 loop
            case i is
                when 0 => op <= x"0000";
                when 1 => op <= x"0003";
                when 2 => op <= x"8000";
            end case;
            tick;
            assert (hi & lo) = 0 and (hi2 & lo2) = 0 report "Inactive operation" severity failure;
        end loop;
        for av in 0 to 255 loop
            a <= to_unsigned(av, 8);
            for d in 0 to 15 loop
                digit <= to_unsigned(d, 4);
                tick;
                if av/16 >= d and av mod 16 >= d then
                    assert yn = 0 report "Expected N" severity failure;
                else
                    assert yn = 1 report "Expected Y" severity failure;
                end if;
            end loop;
        end loop;
        report "PASS ALU3: 4096 A/digit pairs";
        wait;
    end process;
end architecture;
