library ieee;
use ieee.std_logic_1164.all;
-- Ρολόι και reset της ΚΜΕ στην DE10-Lite (δίνεται έτοιμο)
entity board_clock is
  generic ( DEB_MAX   : integer := 500000;     -- φίλτρο KEY0: 10 ms
            SLOW_HALF : integer := 12500000 ); -- 0,25 s: ρολόι 2 Hz
  port ( clk50    : in  std_logic;   -- MAX10_CLK1_50
         key_step : in  std_logic;   -- KEY0: ένα βήμα (ενεργό στο '0')
         key_rst  : in  std_logic;   -- KEY1: reset (ενεργό στο '0')
         auto     : in  std_logic;   -- '1': αυτόματο ρολόι
         fast     : in  std_logic;   -- '1' μαζί με auto: 25 MHz
         cpu_clk  : out std_logic;   -- ρολόι της ΚΜΕ
         cpu_rst  : out std_logic ); -- reset της ΚΜΕ (ενεργό στο '0')
end board_clock;

architecture arc of board_clock is
  signal key_s, rst_s   : std_logic_vector(1 downto 0) := "11";
  signal auto_s, fast_s : std_logic_vector(1 downto 0) := "00";
  signal step_n   : std_logic := '1';                  -- KEY0 μετά το φίλτρο
    signal deb_cnt  : integer range 0 to DEB_MAX := 0;
  signal slow_cnt : integer range 0 to SLOW_HALF := 0;
  signal por_cnt  : integer range 0 to 15 := 0;  -- reset μετά τη φόρτωση
  signal slow_clk, fast_clk, clk_r : std_logic := '0';
  signal rst_req  : std_logic;
  signal rst_d, rst_r : std_logic := '0';
begin
  rst_req <= '1' when rst_s(1) = '0' or por_cnt /= 15 else '0';

  process(clk50)
  begin
    if rising_edge(clk50) then
      -- Συγχρονισμός των ασύγχρονων εισόδων με δύο flip-flops
      key_s  <= key_s(0)  & key_step;
      rst_s  <= rst_s(0)  & key_rst;
      auto_s <= auto_s(0) & auto;
      fast_s <= fast_s(0) & fast;
      if por_cnt /= 15 then
        por_cnt <= por_cnt + 1;
      end if;
      -- Φίλτρο του KEY0: νέα τιμή μόνο αν μείνει σταθερή για DEB_MAX κύκλους
      if key_s(1) = step_n then
        deb_cnt <= 0;
      elsif deb_cnt = DEB_MAX then
        step_n  <= key_s(1);
        deb_cnt <= 0;
      else
        deb_cnt <= deb_cnt + 1;
      end if;

      -- Αργό ρολόι (2 Hz) και γρήγορο ρολόι (25 MHz)
      if slow_cnt = SLOW_HALF - 1 then
        slow_cnt <= 0;
        slow_clk <= not slow_clk;
      else
        slow_cnt <= slow_cnt + 1;
      end if;
      fast_clk <= not fast_clk;
	        if rst_req = '1' then
        clk_r <= fast_clk;             -- παλμοί και κατά το reset
      elsif auto_s(1) = '1' and fast_s(1) = '1' then
        clk_r <= fast_clk;
      elsif auto_s(1) = '1' then
        clk_r <= slow_clk;
      else
        clk_r <= not step_n;           -- ακμή όταν πατηθεί το KEY0
      end if;
      -- Το reset απελευθερώνεται δύο κύκλους μετά την αλλαγή του ρολογιού
      rst_d <= not rst_req;
      rst_r <= rst_d;
    end if;
  end process;
  cpu_clk <= clk_r;
  cpu_rst <= rst_r;
end arc;