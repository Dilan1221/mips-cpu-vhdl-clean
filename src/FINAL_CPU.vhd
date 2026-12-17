library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity MIPS_Processor is
    Port ( 
        clk            : in  STD_LOGIC;
        reset          : in  STD_LOGIC;
        OUT_PC         : out STD_LOGIC_VECTOR(31 downto 0);
        OUT_Instruction: out STD_LOGIC_VECTOR(31 downto 0);
        OUT_ALU_Result : out STD_LOGIC_VECTOR(31 downto 0);
        OUT_ReadData1  : out STD_LOGIC_VECTOR(31 downto 0);
        OUT_ReadData2  : out STD_LOGIC_VECTOR(31 downto 0);
        OUT_Mux_ALUSrc : out STD_LOGIC_VECTOR(31 downto 0); 
        OUT_Mux_RegDst : out STD_LOGIC_VECTOR(4 downto 0); 
        OUT_Mux_MemToReg: out STD_LOGIC_VECTOR(31 downto 0);
        OUT_Adder_PC4  : out STD_LOGIC_VECTOR(31 downto 0); 
        OUT_Zero       : out STD_LOGIC                     
    );
end MIPS_Processor;

architecture Structural of MIPS_Processor is
    signal pc_current, pc_next, pc_plus4, instr : STD_LOGIC_VECTOR(31 downto 0);
    signal reg_dst_out : STD_LOGIC_VECTOR(4 downto 0);
    signal read_data1, read_data2, write_data_reg : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_src_b, alu_result, mem_read_data, sign_ext_out, shift_out, branch_addr : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_ctrl : STD_LOGIC_VECTOR(2 downto 0);
    signal RegDst, Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite, zero_flag, pc_src : STD_LOGIC;
    signal ALUOp : STD_LOGIC_VECTOR(1 downto 0);
begin
    PC_Reg: entity work.PC port map(clk, pc_next, pc_current);
    PC_Add: entity work.Adder port map(pc_current, x"00000004", pc_plus4);
    IM: entity work.InstructionMem port map(pc_current, instr);
    CU: entity work.ControlUnit port map(instr(31 downto 26), RegDst, Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite, ALUOp);
    MUX_RD: entity work.Mux2to1 generic map(5) port map(instr(20 downto 16), instr(15 downto 11), RegDst, reg_dst_out);
    RF: entity work.RegisterFile port map(clk, RegWrite, instr(25 downto 21), instr(20 downto 16), reg_dst_out, write_data_reg, read_data1, read_data2);
    SE: entity work.SignExtend port map(instr(15 downto 0), sign_ext_out);
    SL: entity work.ShiftLeft2 port map(sign_ext_out, shift_out);
    BA: entity work.Adder port map(pc_plus4, shift_out, branch_addr);
    AC: entity work.ALUControl port map(ALUOp, instr(5 downto 0), alu_ctrl);
    MUX_AS: entity work.Mux2to1 port map(read_data2, sign_ext_out, ALUSrc, alu_src_b);
    Main_ALU: entity work.ALU port map(read_data1, alu_src_b, alu_ctrl, alu_result, zero_flag);
    pc_src <= Branch and zero_flag;
    MUX_PC: entity work.Mux2to1 port map(pc_plus4, branch_addr, pc_src, pc_next);
    DM: entity work.DataMem port map(clk, MemWrite, MemRead, alu_result, read_data2, mem_read_data);
    MUX_MR: entity work.Mux2to1 port map(alu_result, mem_read_data, MemtoReg, write_data_reg);

    OUT_PC          <= pc_current;
    OUT_Instruction <= instr;
    OUT_ALU_Result  <= alu_result;
    OUT_ReadData1   <= read_data1;
    OUT_ReadData2   <= read_data2;
    OUT_Mux_ALUSrc  <= alu_src_b;
    OUT_Mux_RegDst  <= reg_dst_out;
    OUT_Mux_MemToReg<= write_data_reg;
    OUT_Adder_PC4   <= pc_plus4;
    OUT_Zero        <= zero_flag;
end Structural;