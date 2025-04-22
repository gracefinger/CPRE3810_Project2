-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 2
-------------------------------------------------------------------------

-- tb_hw_IF_ID_reg.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a testbench for the IF/ID register.
--
-- NOTES:
-- 04/07/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_hw_IF_ID_reg is
    generic(gCLK_HPER : time := 10 ns;
            DATA_WIDTH : integer := 32);
end tb_hw_IF_ID_reg;

architecture behavior of tb_hw_IF_ID_reg is
    constant cCLK_PER : time := gCLK_HPER * 2;

    component IF_ID_reg_hw is
        port(i_w_en        : in std_logic;
             i_stall       : in std_logic;
             i_flush       : in std_logic;
             i_reset       : in std_logic;
             i_clock       : in std_logic;
             i_PCPlus4     : in std_logic_vector(31 downto 0);
             i_Instr       : in std_logic_vector(31 downto 0);
             o_PCPlus4     : out std_logic_vector(31 downto 0);
             o_Instr       : out std_logic_vector(31 downto 0));
    end component;

    signal CLK, RST        : std_logic := '0';
    signal s_i_w_en        : std_logic;
    signal s_i_stall       : std_logic;
    signal s_i_flush       : std_logic;
    signal s_i_PCPlus4     : std_logic_vector(31 downto 0);
    signal s_i_Instr       : std_logic_vector(31 downto 0);
    signal s_o_PCPlus4     : std_logic_vector(31 downto 0);
    signal s_o_Instr       : std_logic_vector(31 downto 0);

begin

  DUT: IF_ID_reg_hw
  port map(i_w_en     => s_i_w_en,
           i_stall    => s_i_stall,
           i_flush    => s_i_flush,
           i_reset    => RST,
           i_clock    => CLK,
           i_PCPlus4  => s_i_PCPlus4,
           i_Instr    => s_i_Instr,
           o_PCPlus4  => s_o_PCPlus4,
           o_Instr    => s_o_Instr);

  P_CLK: process
  begin
    CLK <= '0';
    wait for gCLK_HPER;
    CLK <= '1';
    wait for gCLK_HPER;
  end process;

  P_TB: process
  begin

    RST <= '1';
    wait for gCLK_HPER;
    RST <= '0';
    wait for gCLK_HPER;

    --Test 1: write disabled
    s_i_w_en      <= '0';
    s_i_stall     <= '0';
    s_i_flush     <= '0';
    s_i_PCPlus4   <= x"DEADBEEF";
    s_i_Instr     <= x"C0FFEEEE";
    wait for cCLK_PER;
    assert(s_o_PCPlus4 = x"00000000")
    report "Test 1 failed: incorrect PC" severity error;
    assert(s_o_Instr = x"00000000")
    report "Test 1 failed: incorrect Instr" severity error;

    --Test 2: write enabled
    s_i_w_en      <= '1';
    s_i_stall     <= '0';
    s_i_PCPlus4   <= x"DEADBEEF";
    s_i_Instr     <= x"C0FFEEEE";
    wait for cCLK_PER;
    assert(s_o_PCPlus4 = x"DEADBEEF")
    report "Test 2 failed: incorrect PC" severity error;
    assert(s_o_Instr = x"C0FFEEEE")
    report "Test 2 failed: incorrect Instr" severity error;

    --Test 3: stall is high
    s_i_w_en      <= '1';
    s_i_stall     <= '1';
    s_i_PCPlus4   <= x"11111111";
    s_i_Instr     <= x"22222222";
    wait for cCLK_PER;
    assert(s_o_PCPlus4 = x"DEADBEEF")
    report "Test 3 failed: incorrect PC" severity error;
    assert(s_o_Instr = x"C0FFEEEE")
    report "Test 3 failed: incorrect Instr" severity error;

    --Test 4: stall is low
    s_i_w_en      <= '1';
    s_i_stall     <= '0';
    s_i_PCPlus4   <= x"11111111";
    s_i_Instr     <= x"22222222";
    wait for cCLK_PER;
    assert(s_o_PCPlus4 = x"11111111")
    report "Test 4 failed: incorrect PC" severity error;
    assert(s_o_Instr = x"22222222")
    report "Test 4 failed: incorrect Instr" severity error;

    --Test 5: flush is high
    s_i_flush     <= '1';
    wait for cCLK_PER;
    assert(s_o_PCPlus4 = x"00000000")
    report "Test 5 failed: incorrect PC" severity error;
    assert(s_o_Instr = x"00000000")
    report "Test 5 failed: incorrect Instr" severity error;

    wait;
  end process;

end behavior;
