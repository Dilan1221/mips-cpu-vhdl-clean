library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_MIPS_All is
end tb_MIPS_All;

architecture sim of tb_MIPS_All is

    signal clk : STD_LOGIC := '0';

    signal pc_in, pc_out : STD_LOGIC_VECTOR(31 downto 0);

    signal instr : STD_LOGIC_VECTOR(31 downto 0);

    signal RegDst, Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite : STD_LOGIC;
    signal ALUOp : STD_LOGIC_VECTOR(1 downto 0);

    signal rd1, rd2, wd : STD_LOGIC_VECTOR(31 downto 0);
    signal wr : STD_LOGIC_VECTOR(4 downto 0);

    signal sign_ext : STD_LOGIC_VECTOR(31 downto 0);

    signal alu_b, alu_res : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_ctrl : STD_LOGIC_VECTOR(2 downto 0);
    signal zero : STD_LOGIC;

    signal mem_out : STD_LOGIC_VECTOR(31 downto 0);

begin

    clk <= not clk after 5 ns;

    PC_U: entity work.PC
        port map(clk => clk, address_in => pc_in, address_out => pc_out);

    CU: entity work.ControlUnit
        port map(
            opcode => instr(31 downto 26),
            RegDst => RegDst,
            Branch => Branch,
            MemRead => MemRead,
            MemtoReg => MemtoReg,
            MemWrite => MemWrite,
            ALUSrc => ALUSrc,
            RegWrite => RegWrite,
            ALUOp => ALUOp
        );

    RF: entity work.RegisterFile
        port map(
            clk => clk,
            reg_write => RegWrite,
            read_reg1 => instr(25 downto 21),
            read_reg2 => instr(20 downto 16),
            write_reg => wr,
            write_data => wd,
            read_data1 => rd1,
            read_data2 => rd2
        );

    SE: entity work.SignExtend
        port map(instr(15 downto 0), sign_ext);

    AC: entity work.ALUControl
        port map(ALUOp, instr(5 downto 0), alu_ctrl);

    alu_b <= rd2 when ALUSrc='0' else sign_ext;

    ALU_U: entity work.ALU
        port map(rd1, alu_b, alu_ctrl, alu_res, zero);

    DM: entity work.DataMem
        port map(clk, MemWrite, MemRead, alu_res, rd2, mem_out);

    wd <= alu_res when MemtoReg='0' else mem_out;
    wr <= instr(20 downto 16) when RegDst='0' else instr(15 downto 11);

    process
    begin
        pc_in <= x"00000000";

        instr <= "000000" &  
                 "00001" &  
                 "00010" &   
                 "00011" &   
                 "00000" &
                 "100000";  

        wait for 20 ns;

        instr <= "100011" & 
                 "00001" &
                 "00010" &
                 x"0004";

        wait for 20 ns;

        instr <= "000100" &
                 "00001" &
                 "00001" &
                 x"0002";

        wait for 20 ns;

        wait;
    end process;

end sim;