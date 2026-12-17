library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
    Port ( a, b : in STD_LOGIC_VECTOR (31 downto 0);
           alu_control : in STD_LOGIC_VECTOR (2 downto 0);
           result : out STD_LOGIC_VECTOR (31 downto 0);
           zero : out STD_LOGIC);
end ALU;

architecture Behavioral of ALU is
    signal tmp_res : STD_LOGIC_VECTOR(31 downto 0);
begin
    process(a, b, alu_control) begin
        case alu_control is
            when "010" => tmp_res <= std_logic_vector(unsigned(a) + unsigned(b));
            when "110" => tmp_res <= std_logic_vector(unsigned(a) - unsigned(b)); 
            when "000" => tmp_res <= a and b;
            when "001" => tmp_res <= a or b; 
            when others => tmp_res <= x"00000000";
        end case;
    end process;
    result <= tmp_res;
    zero <= '1' when tmp_res = x"00000000" else '0';
end Behavioral;