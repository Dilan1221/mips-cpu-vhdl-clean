library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity InstructionMem is
    Port ( addr : in STD_LOGIC_VECTOR (31 downto 0);
           instr : out STD_LOGIC_VECTOR (31 downto 0));
end InstructionMem;

architecture Behavioral of InstructionMem is
    type rom_type is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
    signal mem : rom_type := (others => x"00000000");
begin
    instr <= mem(to_integer(unsigned(addr(7 downto 2)))); 
end Behavioral;