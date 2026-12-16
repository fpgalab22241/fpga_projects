library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package hardwiredlib is
    component counter3bit
        Port ( clk   : in  STD_LOGIC;
               rst   : in  STD_LOGIC;
               inc   : in  STD_LOGIC;
               count : out STD_LOGIC_VECTOR (2 downto 0));
    end component;
	
    component decoder3to8
        Port ( Din  : in  STD_LOGIC_VECTOR (2 downto 0);
               Dout : out STD_LOGIC_VECTOR (7 downto 0));
    end component;

    component decoder4to16
        Port ( Din  : in  STD_LOGIC_VECTOR (3 downto 0);
               Dout : out STD_LOGIC_VECTOR (15 downto 0));
    end component;
end package hardwiredlib;