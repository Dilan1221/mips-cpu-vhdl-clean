library ieee;
use ieee.std_logic_1164.all;

entity TopCPU_tb is
end TopCPU_tb;

architecture sim of TopCPU_tb is

    component TopCPU
        port(
            clk   : in std_logic;
            instr : in std_logic_vector(31 downto 0)
        );
    end component;

    signal clk   : std_logic := '0';
    signal instr : std_logic_vector(31 downto 0);

    constant clk_period : time := 10 ns;

begin

    DUT: TopCPU
        port map(
            clk   => clk,
            instr => instr
        );


    clk_process : process
    begin
        while true loop
            clk <= '0';
            wait for clk_period/2;
            clk <= '1';
            wait for clk_period/2;
        end loop;
    end process;


    stim_proc : process
    begin

        instr <= "00000001001010100100000000100000";
        wait for 20 ns;


        instr <= "00000001001010100100000000100010";
        wait for 20 ns;


        instr <= "00000001001010100100000000100100";
        wait for 20 ns;

        wait;
    end process;

end sim;
