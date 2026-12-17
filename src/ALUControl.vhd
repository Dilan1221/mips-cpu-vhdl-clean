library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ALUControl is
    Port ( ALUOp : in STD_LOGIC_VECTOR (1 downto 0);
           Funct : in STD_LOGIC_VECTOR (5 downto 0);
           ALU_Ctrl_Out : out STD_LOGIC_VECTOR (2 downto 0));
end ALUControl;

architecture Behavioral of ALUControl is
begin
    process(ALUOp, Funct) begin
        case ALUOp is
            when "00" => ALU_Ctrl_Out <= "010";
            when "01" => ALU_Ctrl_Out <= "110"; 
            when "10" => 
                case Funct is
                    when "100000" => ALU_Ctrl_Out <= "010"; 
                    when "100010" => ALU_Ctrl_Out <= "110";
                    when "100100" => ALU_Ctrl_Out <= "000"; 
                    when "100101" => ALU_Ctrl_Out <= "001"; 
                    when others   => ALU_Ctrl_Out <= "010";
                end case;
            when others => ALU_Ctrl_Out <= "010";
        end case;
    end process;
end Behavioral;