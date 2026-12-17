library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DataMem is
    Port ( clk, mem_write, mem_read : in STD_LOGIC;
           addr, write_data : in STD_LOGIC_VECTOR (31 downto 0);
           read_data : out STD_LOGIC_VECTOR (31 downto 0));
end DataMem;

architecture Behavioral of DataMem is
    type ram_type is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
    signal mem : ram_type := (others => x"00000000");
begin
    process(clk) begin
        if rising_edge(clk) then
            if mem_write = '1' then
                mem(to_integer(unsigned(addr(7 downto 2)))) <= write_data;
            end if;
        end if;
    end process;
    read_data <= mem(to_integer(unsigned(addr(7 downto 2)))) when mem_read = '1' else x"00000000";
end Behavioral;