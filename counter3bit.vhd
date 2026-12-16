library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity counter3bit is
    Port ( clk   : in  STD_LOGIC;
           rst   : in  STD_LOGIC;                      
           inc   : in  STD_LOGIC;                      
           count : out STD_LOGIC_VECTOR (2 downto 0));
end counter3bit;

architecture Behavioral of counter3bit is
    signal cnt : unsigned(2 downto 0) := (others => '0');
begin
    process(clk, rst)
    begin
        if rst = '1' then                              
            cnt <= (others => '0');
        elsif rising_edge(clk) then
            if inc = '1' then
                cnt <= cnt + 1;                        
            end if;
        end if;
    end process;

    count <= std_logic_vector(cnt);
end Behavioral;