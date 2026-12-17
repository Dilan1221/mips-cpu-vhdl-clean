library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity PC is
    Port ( clk : in STD_LOGIC;
           address_in : in STD_LOGIC_VECTOR (31 downto 0);
           address_out : out STD_LOGIC_VECTOR (31 downto 0));
end PC;

architecture Behavioral of PC is
begin
    process(clk) begin
        if rising_edge(clk) then
            address_out <= address_in;
        end if;
    end process;
end Behavioral;