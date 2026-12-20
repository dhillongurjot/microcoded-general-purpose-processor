library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sequence_tb is end entity;

architecture test of sequence_tb is
    signal clk, resetn : std_logic := '0';
    signal state, digit : std_logic_vector(3 downto 0);
    signal decoded : std_logic_vector(0 to 15);
    signal op : unsigned(15 downto 0);
    signal qa, qb : std_logic_vector(7 downto 0);
    signal high_digit, low_digit, yn : unsigned(3 downto 0);
    signal result : unsigned(7 downto 0);
    type results is array (0 to 8) of unsigned(7 downto 0);
    constant expected : results := (x"3E", x"CC", x"7A", x"7E", x"42", x"81", x"3C", x"BD", x"C3");
begin
    control: entity work.fsm_lab6_2 port map(clk, resetn, state, digit);
    decode: entity work.decoder_3 port map(state, '1', decoded);
    -- VHDL positional assignment maps decoded(15) to op(0).
    op <= unsigned(decoded);
    ra: entity work.register8 port map(x"85", resetn, clk, qa);
    rb: entity work.register8 port map(x"B9", resetn, clk, qb);
    core: entity work.alu port map(clk, unsigned(qa), unsigned(qb), op, open, low_digit, high_digit);
    compare: entity work.alu3 port map(clk, unsigned(qa), unsigned(qb), op, unsigned(digit), yn);
    result <= high_digit & low_digit;

    process
        variable prev : natural;
    begin
        wait for 5 ns;
        assert state = x"0" and digit = x"1" and qa = x"00" and qb = x"00" severity failure;
        resetn <= '1';
        for edge in 1 to 19 loop
            wait for 5 ns;
            prev := (edge-1) mod 9;
            assert unsigned(state) = prev and op = 2**prev and unsigned(digit) = prev+1 severity failure;
            clk <= '1';
            wait for 5 ns;
            assert unsigned(state) = edge mod 9 and qa = x"85" and qb = x"B9" severity failure;
            if edge = 1 then
                assert result = 0 and yn = 1 report "First edge must sample cleared registers" severity failure;
            else
                assert result = expected(prev) report "Result mismatch at edge " & integer'image(edge) severity failure;
                assert yn = boolean'pos(prev+1 > 5) report "Reference mismatch" severity failure;
            end if;
            clk <= '0';
        end loop;
        wait for 2 ns;
        resetn <= '0';
        wait for 1 ns;
        assert state = x"0" and digit = x"1" and qa = x"00" and qb = x"00" severity failure;
        assert result = x"3E" report "ALU has no asynchronous reset" severity failure;
        report "PASS sequence: 19 rising edges, two wraps and asynchronous reset";
        wait;
    end process;
end architecture;
