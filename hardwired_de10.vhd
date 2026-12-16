library ieee;
use ieee.std_logic_1164.all;

-- Top-level για τον έλεγχο της hardwired μονάδας ελέγχου στην DE10-Lite
entity hardwired_de10 is
  port ( MAX10_CLK1_50 : in  std_logic;
         KEY  : in  std_logic_vector(1 downto 0);
         SW   : in  std_logic_vector(9 downto 0);
         LEDR : out std_logic_vector(9 downto 0);
         HEX0, HEX1, HEX2 : out std_logic_vector(7 downto 0);
         HEX3, HEX4, HEX5 : out std_logic_vector(7 downto 0) );
end hardwired_de10;

architecture arc of hardwired_de10 is
  signal cpu_clk, cpu_rst : std_logic;
  signal mops   : std_logic_vector(26 downto 0);
  signal tstate : std_logic_vector(2 downto 0);
  signal d0, d2, d4, d5 : std_logic_vector(3 downto 0);  -- ψηφία οθονών
begin
  -- Ρολόι και reset: KEY0 = βήμα, KEY1 = reset, SW9 = αυτόματο ρολόι 2 Hz
  clk_i : entity work.board_clock
          port map (clk50 => MAX10_CLK1_50, key_step => KEY(0),
		                      key_rst => KEY(1), auto => SW(9), fast => '0',
                    cpu_clk => cpu_clk, cpu_rst => cpu_rst);

  -- Μονάδα ελέγχου: ir από τα SW3..SW0, z από το SW8
  cu : entity work.hardwired
       port map (ir => SW(3 downto 0), clock => cpu_clk, reset => cpu_rst,
                 z => SW(8), mOPs => mops, tstate => tstate);

  -- LEDR9..LEDR0: ομάδα σημάτων ελέγχου που επιλέγεται με τα SW5..SW4
  with SW(5 downto 4) select
    LEDR <= mops(26 downto 17)       when "00",    -- ARLOAD ... ZLOAD
            mops(16 downto 7)        when "01",    -- READ ... ANDOP
            "000" & mops(6 downto 0) when "10",    -- OROP ... MINUS
            (others => '0')          when others;

  -- Οθόνες: HEX0 = κατάσταση T, HEX2 = opcode, HEX4 = z, HEX5 = ομάδα LEDs
  d0 <= '0' & tstate;
  d2 <= SW(3 downto 0);
  d4 <= "000" & SW(8);
  d5 <= "00" & SW(5 downto 4);
  h0 : entity work.hex7seg port map (d0, HEX0(6 downto 0));
  h2 : entity work.hex7seg port map (d2, HEX2(6 downto 0));
  h4 : entity work.hex7seg port map (d4, HEX4(6 downto 0));
  h5 : entity work.hex7seg port map (d5, HEX5(6 downto 0));
  HEX0(7) <= '1';  HEX2(7) <= '1';                    -- σβηστά DP
  HEX4(7) <= '1';  HEX5(7) <= '1';
  HEX1 <= (others => '1');  HEX3 <= (others => '1');  -- σβηστές οθόνες
end arc;