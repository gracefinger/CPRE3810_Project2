-----------------------------------------------------------------------
-- Grace Finger
-- CPRE 3810 - Spring 2025
-- Projecct 1
-------------------------------------------------------------------------


-- fetch.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains the strucutural vhdl of the fetch unit
-- 
-- 03/26/2025::Design created.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity fetch is
    port(i_PCplus4   : in std_logic_vector(31 downto 0);
         i_j         : in std_logic;
         i_jal       : in std_logic;
         i_jr        : in std_logic;
         i_rs        : in std_logic_vector(31 downto 0);
         i_Zero      : in std_logic;
         i_beq       : in std_logic;
         i_bne       : in std_logic;
         i_instr     : in std_logic_vector(31 downto 0);
         i_ext_imm   : in std_logic_vector(31 downto 0);
         o_branch    : out std_logic;
         o_PCMux     : out std_logic;
         o_nextPC    : out std_logic_vector(31 downto 0);
         o_PCplus4   : out std_logic_vector(31 downto 0));
end fetch;

architecture structural of fetch is

    component mux2t1_N is 
        generic(N : integer := 32);
        port(i_S   : in std_logic;
             i_D0  : in std_logic_vector(31 downto 0);
             i_D1  : in std_logic_vector(31 downto 0);
             o_O   : out std_logic_vector(31 downto 0));
    end component;

    component ripple_carry_adder is
        generic(N : integer := 32);
        port(i_A   : in std_logic_vector(31 downto 0);
             i_B   : in std_logic_vector(31 downto 0);
             C_in  : in std_logic;
             S_out : out std_logic_vector(31 downto 0);
             C_out : out std_logic_vector(31 downto 0));
    end component;

    signal s_takeJumpAddr      : std_logic;
    signal s_takeBranchAddr    : std_logic;
    signal s_beqAndOut         : std_logic;
    signal s_bneAndOut         : std_logic;
    signal s_jumpAddr          : std_logic_vector(31 downto 0);
    signal s_branchAddr        : std_logic_vector(31 downto 0);
    signal s_branchMuxOut      : std_logic_vector(31 downto 0);
    signal s_jrMuxOut          : std_logic_vector(31 downto 0);
    signal s_branchAddCout     : std_logic_vector(31 downto 0);

begin
    
    s_takeJumpAddr        <= i_j or i_jal;
    s_beqAndOut           <= i_Zero and (not i_bne) and i_beq;
    s_bneAndOut           <= (not i_Zero) and i_bne and (not i_beq);
    s_takeBranchAddr      <= s_beqAndOut or s_bneAndOut;
    s_jumpAddr            <= i_PCplus4(31 downto 28) & i_instr(25 downto 0) & "00";

    branchAdder: ripple_carry_adder
    generic map(N => 32)
        port map(i_A   => i_PCplus4,
                 i_B   => i_ext_imm(29 downto 0) & "00",
                 C_in  => '0',
                 S_out => s_branchAddr,
                 C_out => s_branchAddCout);

    branchMux: mux2t1_N
    generic map(N => 32)
        port map(i_S  => s_takeBranchAddr,
                 i_D0 => i_PCplus4,
                 i_D1 => s_branchAddr,
                 o_O  => s_branchMuxOut);

    jrMux: mux2t1_N
    generic map(N => 32)
        port map(i_S  => i_jr,
                 i_D0 => s_branchMuxOut,
                 i_D1 => i_rs,
                 o_O  => s_jrMuxOut);

    jumpMux: mux2t1_N
    generic map(N => 32)
        port map(i_S  => s_takeJumpAddr,
                 i_D0 => s_jrMuxOut,
                 i_D1 => s_jumpAddr,
                 o_O  => o_nextPC);

    o_PCplus4  <= i_PCplus4;
    o_PCMux    <= s_takeJumpAddr or s_takeBranchAddr or i_jr;
    o_branch   <= s_takeBranchAddr;

end structural;