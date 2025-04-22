-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 2
-------------------------------------------------------------------------

-- tb_hw_ID_EX_reg.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a testbench for the ID/EX register.
--
-- NOTES:
-- 04/08/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_hw_ID_EX_reg is
    generic(gCLK_HPER : time := 10 ns;
            DATA_WIDTH : integer := 32);
end tb_hw_ID_EX_reg;

architecture behavior of  tb_hw_ID_EX_reg is
    constant cCLK_PER : time := gCLK_HPER * 2;

    component ID_EX_reg_hw is
        port(i_w_en        : in std_logic;
             i_reset       : in std_logic;
             i_clock       : in std_logic;
             i_stall       : in std_logic;
         
             i_PCPlus4     : in std_logic_vector(31 downto 0);
             i_Instr       : in std_logic_vector(31 downto 0);
             i_RegRead1    : in std_logic_vector(31 downto 0);
             i_RegRead2    : in std_logic_vector(31 downto 0);
             i_Immediate   : in std_logic_vector(31 downto 0);
             i_ALUControl  : in std_logic_vector(3 downto 0);
             i_jal         : in std_logic;
             i_ALUSrc      : in std_logic;
             i_OvflDet     : in std_logic;
             i_ShiftVar    : in std_logic;
             i_Shift       : in std_logic;
             i_SignedLoad  : in std_logic;
             i_lb          : in std_logic;
             i_lh          : in std_logic;
             i_DMemWr      : in std_logic;
             i_MemtoReg    : in std_logic;
             i_RegWr       : in std_logic;
             i_RegWrAddr   : in std_logic_vector(4 downto 0);
             i_ExtenderOut : in std_logic_vector(31 downto 0);
             i_Halt        : in std_logic;
         
             o_PCPlus4     : out std_logic_vector(31 downto 0);
             o_Instr       : out std_logic_vector(31 downto 0);
             o_RegRead1    : out std_logic_vector(31 downto 0);
             o_RegRead2    : out std_logic_vector(31 downto 0);
             o_Immediate   : out std_logic_vector(31 downto 0);
             o_ALUControl  : out std_logic_vector(3 downto 0);
             o_jal         : out std_logic;
             o_ALUSrc      : out std_logic;
             o_OvflDet     : out std_logic;
             o_ShiftVar    : out std_logic;
             o_Shift       : out std_logic;
             o_SignedLoad  : out std_logic;
             o_lb          : out std_logic;
             o_lh          : out std_logic;
             o_DMemWr      : out std_logic;
             o_MemtoReg    : out std_logic;
             o_RegWr       : out std_logic;
             o_RegWrAddr   : out std_logic_vector(4 downto 0);
             o_ExtenderOut : out std_logic_vector(31 downto 0);
             o_Halt        : out std_logic);
    end component;

    signal CLK, RST        : std_logic := '0';
    signal s_i_w_en        : std_logic;
    signal s_i_stall       : std_logic;

    signal s_i_PCPlus4     : std_logic_vector(31 downto 0);
    signal s_i_Instr       : std_logic_vector(31 downto 0);
    signal s_i_RegRead1    : std_logic_vector(31 downto 0);
    signal s_i_RegRead2    : std_logic_vector(31 downto 0);
    signal s_i_Immediate   : std_logic_vector(31 downto 0);
    signal s_i_ALUControl  : std_logic_vector(3 downto 0);
    signal s_i_jal         : std_logic;
    signal s_i_ALUSrc      : std_logic;
    signal s_i_OvflDet     : std_logic;
    signal s_i_ShiftVar    : std_logic;
    signal s_i_Shift       : std_logic;
    signal s_i_SignedLoad  : std_logic;
    signal s_i_lb          : std_logic;
    signal s_i_lh          : std_logic;
    signal s_i_DMemWr      : std_logic;
    signal s_i_MemtoReg    : std_logic;
    signal s_i_RegWr       : std_logic;
    signal s_i_RegWrAddr   : std_logic_vector(4 downto 0);
    signal s_i_ExtenderOut : std_logic_vector(31 downto 0);
    signal s_i_Halt        : std_logic;

    signal s_o_PCPlus4     : std_logic_vector(31 downto 0);
    signal s_o_Instr       : std_logic_vector(31 downto 0);
    signal s_o_RegRead1    : std_logic_vector(31 downto 0);
    signal s_o_RegRead2    : std_logic_vector(31 downto 0);
    signal s_o_Immediate   : std_logic_vector(31 downto 0);
    signal s_o_ALUControl  : std_logic_vector(3 downto 0);
    signal s_o_jal         : std_logic;
    signal s_o_ALUSrc      : std_logic;
    signal s_o_OvflDet     : std_logic;
    signal s_o_ShiftVar    : std_logic;
    signal s_o_Shift       : std_logic;
    signal s_o_SignedLoad  : std_logic;
    signal s_o_lb          : std_logic;
    signal s_o_lh          : std_logic;
    signal s_o_DMemWr      : std_logic;
    signal s_o_MemtoReg    : std_logic;
    signal s_o_RegWr       : std_logic;
    signal s_o_RegWrAddr   : std_logic_vector(4 downto 0);
    signal s_o_ExtenderOut : std_logic_vector(31 downto 0);
    signal s_o_Halt        : std_logic;

begin

  DUT: ID_EX_reg_hw
  port map(i_w_en          => s_i_w_en,
           i_stall         => s_i_stall,
           i_reset         => RST,       
           i_clock         => CLK,       
           i_PCPlus4       => s_i_PCPlus4,
           i_Instr         => s_i_Instr,
           i_RegRead1      => s_i_RegRead1,
           i_RegRead2      => s_i_RegRead2,
           i_Immediate     => s_i_Immediate,
           i_ALUControl    => s_i_ALUControl,
           i_jal           => s_i_jal        ,
           i_ALUSrc        => s_i_ALUSrc,
           i_OvflDet       => s_i_OvflDet,
           i_ShiftVar      => s_i_ShiftVar,
           i_Shift         => s_i_Shift,
           i_SignedLoad    => s_i_SignedLoad,
           i_lb            => s_i_lb,
           i_lh            => s_i_lh,
           i_DMemWr        => s_i_DMemWr,
           i_MemtoReg      => s_i_MemtoReg,
           i_RegWr         => s_i_RegWr,
           i_RegWrAddr     => s_i_RegWrAddr,
           i_ExtenderOut   => s_i_ExtenderOut,
           i_Halt          => s_i_Halt,
           o_PCPlus4       => s_o_PCPlus4,
           o_Instr         => s_o_Instr,
           o_RegRead1      => s_o_RegRead1,
           o_RegRead2      => s_o_RegRead2,
           o_Immediate     => s_o_Immediate,
           o_ALUControl    => s_o_ALUControl,
           o_jal           => s_o_jal        ,
           o_ALUSrc        => s_o_ALUSrc,
           o_OvflDet       => s_o_OvflDet,
           o_ShiftVar      => s_o_ShiftVar,
           o_Shift         => s_o_Shift,
           o_SignedLoad    => s_o_SignedLoad,
           o_lb            => s_o_lb,
           o_lh            => s_o_lh,
           o_DMemWr        => s_o_DMemWr,
           o_MemtoReg      => s_o_MemtoReg,
           o_RegWr         => s_o_RegWr,
           o_RegWrAddr     => s_o_RegWrAddr,
           o_ExtenderOut   => s_o_ExtenderOut,
           o_Halt          => s_o_Halt);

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
    s_i_w_en        <= '0';
    s_i_stall       <= '0';
    s_i_PCPlus4     <= x"DEADBEEF";
    s_i_Instr       <= x"DEADBEEF";
    s_i_RegRead1    <= x"DEADBEEF";
    s_i_RegRead2    <= x"DEADBEEF";
    s_i_Immediate   <= x"DEADBEEF";
    s_i_ALUControl  <= "1111";
    s_i_jal         <= '1';
    s_i_ALUSrc      <= '1';
    s_i_OvflDet     <= '1';
    s_i_ShiftVar    <= '1';
    s_i_Shift       <= '1';
    s_i_SignedLoad  <= '1';
    s_i_lb          <= '1';
    s_i_lh          <= '1';
    s_i_DMemWr      <= '1';
    s_i_MemtoReg    <= '1';
    s_i_RegWr       <= '1';
    s_i_RegWrAddr   <= "11111";
    s_i_ExtenderOut <= x"DEADBEEF";
    s_i_Halt        <= '1';
    wait for cCLK_PER;
    --expect all zeroes
    assert (s_o_PCPlus4 = x"00000000")
    report "failed test 1" severity error;

    --Test 2: write enabled
    s_i_w_en      <= '1';
    wait for cCLK_PER;
    assert (s_o_PCPlus4 = x"DEADBEEF")
    report "failed test 2" severity error;

    --Test 3: stall
    s_i_w_en        <= '1';
    s_i_stall       <= '1';
    s_i_PCPlus4     <= x"C0FFEEEE";
    s_i_Instr       <= x"C0FFEEEE";
    s_i_RegRead1    <= x"C0FFEEEE";
    s_i_RegRead2    <= x"C0FFEEEE";
    s_i_Immediate   <= x"C0FFEEEE";
    s_i_ALUControl  <= "0011";
    s_i_jal         <= '1';
    s_i_ALUSrc      <= '1';
    s_i_OvflDet     <= '1';
    s_i_ShiftVar    <= '1';
    s_i_Shift       <= '1';
    s_i_SignedLoad  <= '1';
    s_i_lb          <= '1';
    s_i_lh          <= '1';
    s_i_DMemWr      <= '1';
    s_i_MemtoReg    <= '1';
    s_i_RegWr       <= '1';
    s_i_RegWrAddr   <= "10101";
    s_i_ExtenderOut <= x"C0FFEEEE";
    s_i_Halt        <= '1';
    wait for cCLK_PER;
    assert (s_o_PCPlus4 = x"00000000")
    report "failed test 3" severity error;

    --Test 4:
    s_i_stall       <= '0';
    wait for cCLK_PER;
    assert (s_o_PCPlus4 = x"C0FFEEEE")
    report "failed test 4" severity error;

    wait;
  end process;

end behavior;
