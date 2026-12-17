library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mux2to1 is
    generic (WIDTH : integer := 32); 
    Port ( In0 : in STD_LOGIC_VECTOR (WIDTH-1 downto 0);
           In1 : in STD_LOGIC_VECTOR (WIDTH-1 downto 0);
           Sel : in STD_LOGIC;
           Mux_Out : out STD_LOGIC_VECTOR (WIDTH-1 downto 0));
end Mux2to1;

architecture Behavioral of Mux2to1 is
begin
    Mux_Out <= In0 when Sel = '0' else In1;
end Behavioral;