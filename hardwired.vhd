library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
library lpm;
use lpm.lpm_components.all;
use work.hardwiredlib.all;

entity hardwired is
    port(
        ir            : in  std_logic_vector(3 downto 0);
        clock, reset  : in  std_logic;
        z             : in  std_logic;
        mOPs          : out std_logic_vector(26 downto 0);
        tstate        : out std_logic_vector(2 downto 0)
    );
end hardwired;

architecture arc of hardwired is

    signal instr : std_logic_vector(15 downto 0);
    signal tdec  : std_logic_vector(7 downto 0);
    signal count : std_logic_vector(2 downto 0);
    signal clr, inc : std_logic;
    signal last_state : std_logic;

    -- Καταστάσεις μικροεντολών
    signal FETCH1, FETCH2, FETCH3 : std_logic;
    signal NOP1 : std_logic;
    signal LDAC1, LDAC2, LDAC3, LDAC4, LDAC5 : std_logic;
    signal STAC1, STAC2, STAC3, STAC4, STAC5 : std_logic;
    signal MVAC1, MOVR1 : std_logic;
    signal JUMP1, JUMP2, JUMP3 : std_logic;
    signal JMPZY1, JMPZY2, JMPZY3 : std_logic;
    signal JMPZN1, JMPZN2 : std_logic;
    signal JPNZY1, JPNZY2, JPNZY3 : std_logic;
    signal JPNZN1, JPNZN2 : std_logic;
    signal ADD1, SUB1, INAC1, CLAC1, AND1, OR1, XOR1, NOT1 : std_logic;

begin

    dec_instr : decoder4to16 port map (Din => ir, Dout => instr);
    dec_state : decoder3to8 port map (Din => count, Dout => tdec);
    cnt : counter3bit 
	 port map (clk => clock, rst => clr, inc => inc, count => count);

    tstate <= count;

    -- Παραγωγή επιμέρους καταστάσεων (Πίνακας 1)
    FETCH1 <= tdec(0);
    FETCH2 <= tdec(1);
    FETCH3 <= tdec(2);

    NOP1   <= instr(0) and tdec(3);

    LDAC1  <= instr(1) and tdec(3);
    LDAC2  <= instr(1) and tdec(4);
    LDAC3  <= instr(1) and tdec(5);
    LDAC4  <= instr(1) and tdec(6);
    LDAC5  <= instr(1) and tdec(7);

    STAC1  <= instr(2) and tdec(3);
    STAC2  <= instr(2) and tdec(4);
    STAC3  <= instr(2) and tdec(5);
    STAC4  <= instr(2) and tdec(6);
    STAC5  <= instr(2) and tdec(7);

    MVAC1  <= instr(3) and tdec(3);
    MOVR1  <= instr(4) and tdec(3);

    JUMP1  <= instr(5) and tdec(3);
    JUMP2  <= instr(5) and tdec(4);
    JUMP3  <= instr(5) and tdec(5);

    -- IJMPZ: άλμα όταν z = '1' (Y), όχι όταν z = '0' (N)
    JMPZY1 <= instr(6) and z and tdec(3);
    JMPZY2 <= instr(6) and z and tdec(4);
    JMPZY3 <= instr(6) and z and tdec(5);
    JMPZN1 <= instr(6) and (not z) and tdec(3);
    JMPZN2 <= instr(6) and (not z) and tdec(4);

    -- IJPNZ: άλμα όταν z = '0' (Y), όχι όταν z = '1' (N)
    JPNZY1 <= instr(7) and (not z) and tdec(3);
    JPNZY2 <= instr(7) and (not z) and tdec(4);
    JPNZY3 <= instr(7) and (not z) and tdec(5);
    JPNZN1 <= instr(7) and z and tdec(3);
    JPNZN2 <= instr(7) and z and tdec(4);

    ADD1   <= instr(8)  and tdec(3);
    SUB1   <= instr(9)  and tdec(3);
    INAC1  <= instr(10) and tdec(3);
    CLAC1  <= instr(11) and tdec(3);
    AND1   <= instr(12) and tdec(3);
    OR1    <= instr(13) and tdec(3);
    XOR1   <= instr(14) and tdec(3);
    NOT1   <= instr(15) and tdec(3);

    -- Τελευταία κατάσταση κάθε εντολής
    last_state <= NOP1 or LDAC5 or STAC5 or MVAC1 or MOVR1 or
                  JUMP3 or JMPZY3 or JMPZN2 or JPNZY3 or JPNZN2 or
                  ADD1 or SUB1 or INAC1 or CLAC1 or AND1 or OR1 or XOR1 or NOT1;

    -- Είσοδος clear του απαριθμητή: ενεργό reset (reset='0') ή τελευταία κατάσταση
    clr <= (not reset) or last_state;

    -- Ο απαριθμητής αυξάνει σε κάθε άλλη κατάσταση
    inc <= not clr;

    -- Παραγωγή σημάτων ελέγχου mOPs (Πίνακας 2)
    -- Αντιστοίχιση: mOPs(0)=ARLOAD ... mOPs(26)=MINUS
    mOPs(0)  <= FETCH1 or FETCH3 or LDAC3 or STAC3;                           -- ARLOAD
    mOPs(1)  <= LDAC1 or STAC1 or JUMP1 or JMPZY1 or JPNZY1;                 -- ARINC
    mOPs(2)  <= JUMP3 or JMPZY3 or JPNZY3;                                   -- PCLOAD
    mOPs(3)  <= FETCH2 or LDAC1 or LDAC2 or STAC1 or STAC2 or
                JMPZN1 or JMPZN2 or JPNZN1 or JPNZN2;                        -- PCINC
    mOPs(4)  <= FETCH2 or LDAC1 or LDAC2 or LDAC4 or STAC1 or STAC2 or STAC4 or
                JUMP1 or JUMP2 or JMPZY1 or JMPZY2 or JPNZY1 or JPNZY2;      -- DRLOAD
    mOPs(5)  <= LDAC2 or STAC2 or JUMP2 or JMPZY2 or JPNZY2;                 -- TRLOAD
    mOPs(6)  <= FETCH3;                                                      -- IRLOAD
    mOPs(7)  <= MVAC1;                                                       -- RLOAD
    mOPs(8)  <= LDAC5 or MOVR1 or ADD1 or SUB1 or INAC1 or CLAC1 or
                AND1 or OR1 or XOR1 or NOT1;                                 -- ACLOAD
    mOPs(9)  <= LDAC5 or MOVR1 or ADD1 or SUB1 or INAC1 or CLAC1 or
                AND1 or OR1 or XOR1 or NOT1;                                 -- ZLOAD
    mOPs(10) <= FETCH2 or LDAC1 or LDAC2 or LDAC4 or STAC1 or STAC2 or
                JUMP1 or JUMP2 or JMPZY1 or JMPZY2 or JPNZY1 or JPNZY2;      -- READ
    mOPs(11) <= STAC5;                                                       -- WRITE
    mOPs(12) <= FETCH2 or LDAC1 or LDAC2 or LDAC4 or STAC1 or STAC2 or
                JUMP1 or JUMP2 or JMPZY1 or JMPZY2 or JPNZY1 or JPNZY2;      -- MEMBUS
    mOPs(13) <= STAC5;                                                       -- BUSMEM
    mOPs(14) <= FETCH1 or FETCH3;                                            -- PCBUS
    mOPs(15) <= LDAC2 or LDAC3 or LDAC5 or STAC2 or STAC3 or STAC5 or
                JUMP2 or JUMP3 or JMPZY2 or JMPZY3 or JPNZY2 or JPNZY3;      -- DRBUS
    mOPs(16) <= LDAC3 or STAC3 or JUMP3 or JMPZY3 or JPNZY3;                 -- TRBUS
    mOPs(17) <= MOVR1 or ADD1 or SUB1 or AND1 or OR1 or XOR1;                -- RBUS
    mOPs(18) <= STAC4 or MVAC1;                                              -- ACBUS
    mOPs(19) <= AND1;                                                        -- ANDOP
    mOPs(20) <= OR1;                                                         -- OROP
    mOPs(21) <= XOR1;                                                        -- XOROP
    mOPs(22) <= NOT1;                                                        -- NOTOP
    mOPs(23) <= INAC1;                                                       -- ACINC
    mOPs(24) <= CLAC1;                                                       -- ACZERO
    mOPs(25) <= ADD1;                                                        -- PLUS
    mOPs(26) <= SUB1;                                                        -- MINUS
end arc;