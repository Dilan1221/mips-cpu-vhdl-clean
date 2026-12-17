library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ControlUnit is
    Port ( opcode : in STD_LOGIC_VECTOR (5 downto 0);
           RegDst, Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite : out STD_LOGIC;
           ALUOp : out STD_LOGIC_VECTOR (1 downto 0));
end ControlUnit;

architecture Behavioral of ControlUnit is
begin
    process(opcode) begin
        case opcode is
            when "000000" => -- R-Type
                RegDst<='1'; ALUSrc<='0'; MemtoReg<='0'; RegWrite<='1'; MemRead<='0'; MemWrite<='0'; Branch<='0'; ALUOp<="10";
            when "100011" => -- LW
                RegDst<='0'; ALUSrc<='1'; MemtoReg<='1'; RegWrite<='1'; MemRead<='1'; MemWrite<='0'; Branch<='0'; ALUOp<="00";
            when "101011" => -- SW
                RegDst<='X'; ALUSrc<='1'; MemtoReg<='X'; RegWrite<='0'; MemRead<='0'; MemWrite<='1'; Branch<='0'; ALUOp<="00";
            when "000100" => -- BEQ
                        RegDst<='X'; ALUSrc<='0'; MemtoReg<='X'; RegWrite<='0'; MemRead<='0'; MemWrite<='0'; Branch<='1'; ALUOp<="01";
            when others =>
                RegDst<='0'; ALUSrc<='0'; MemtoReg<='0'; RegWrite<='0'; MemRead<='0'; MemWrite<='0'; Branch<='0'; ALUOp<="00";
        end case;
    end process;
end Behavioral;