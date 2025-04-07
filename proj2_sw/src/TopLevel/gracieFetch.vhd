-----------------------------------------------------------------------
-- Grace Finger
-- CPRE 3810 - Spring 2025
-- Projecct 1
-------------------------------------------------------------------------


-- gracieFetch.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains the strucutural vhdl of the fetch unit
-- 
-- 03/26/2025::Design created.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity gracieFetch is
    port(i_PC        : in std_logic_vector(31 downto 0);
         i_j         : in std_logic;
         i_jal       : in std_logic;
         i_jr        : in std_logic;
         i_branch    : in std_logic;
         i_ALUBranch : in std_logic;
         i_rs        : in std_logic_vector(31 downto 0);
         i_instr     : in std_logic_vector(31 downto 0);
         i_ext_imm   : in std_logic_vector(31 downto 0);
         o_nextPC    : out std_logic_vector(31 downto 0);
         o_PCplus4   : out std_logic_vector(31 downto 0));
end gracieFetch;

architecture structural of gracieFetch is

    component mux2t1_N is 
        generic(N : integer := 32);
        port(i_S : in std_logic;
             i_D0 : in std_logic_vector(31 downto 0);
             i_D1 : in std_logic_vector(31 downto 0);
             o_O : out std_logic_vector(31 downto 0));
    end component;

    component ripple_carry_adder is
        generic(N : integer := 32);
        port(i_A : in std_logic_vector(31 downto 0);
             i_B : in std_logic_vector(31 downto 0);
             C_in : in std_logic;
             S_out : out std_logic_vector(31 downto 0);
             C_out : out std_logic_vector(31 downto 0));
    end component;

    signal s_take_jAddr     : std_logic;
    signal s_take_bAddr     : std_logic;
    signal s_jAddr          : std_logic_vector(31 downto 0);
    signal s_bAddr          : std_logic_vector(31 downto 0);
    signal s_PCplus4        : std_logic_vector(31 downto 0);
    signal s_mux1           : std_logic_vector(31 downto 0);
    signal s_mux2           : std_logic_vector(31 downto 0);
    signal s_pcAddCout      : std_logic_vector(31 downto 0);
    signal s_branchAddCout  : std_logic_vector(31 downto 0);

begin
    
    s_take_jAddr  <= i_j or i_jal;
    s_take_bAddr  <= i_branch and i_ALUBranch;

    pcAdder: ripple_carry_adder
    generic map(N => 32)
        port map(i_A   => i_PC,
                 i_B   => x"00000004",
                 C_in  => '0',
                 S_out => s_PCplus4,
                 C_out => s_pcAddCout);

    s_jAddr  <= s_PCplus4(31 downto 28) & i_instr(25 downto 0) & "00";

    branchAdder: ripple_carry_adder
    generic map(N => 32)
        port map(i_A   => s_PCplus4,
                 i_B   => i_ext_imm(29 downto 0) & "00",
                 C_in  => '0',
                 S_out => s_bAddr,
                 C_out => s_branchAddCout);

    mux1: mux2t1_N
    generic map(N => 32)
        port map(i_S  => s_take_bAddr,
                 i_D0 => s_PCplus4,
                 i_D1 => s_bAddr,
                 o_O  => s_mux1);

    mux2: mux2t1_N
    generic map(N => 32)
        port map(i_S  => i_jr,
                 i_D0 => s_mux1,
                 i_D1 => i_rs,
                 o_O  => s_mux2);

    mux3: mux2t1_N
    generic map(N => 32)
        port map(i_S  => s_take_jAddr,
                 i_D0 => s_mux2,
                 i_D1 => s_jAddr,
                 o_O  => o_nextPC);

    o_PCplus4  <= s_PCplus4;

end structural;