------------------------------------------------------------------------
-- Emmett Cortese
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------
-- ALU.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains the strucutural vhdl of the ALU
--
-- 03/18/2025::Design created.
-------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;

entity ALU is
    port(
        i_inputA : in std_logic_vector(31 downto 0);
        i_inputB : in std_logic_vector(31 downto 0);
        i_and : in std_logic; --second input of first mux
        i_or  : in std_logic; --second input of second mux
        i_nor : in std_logic; --second input of fourth mux
        i_xor : in std_logic; --second input of third mux
        i_add : in std_logic; --first input of first mux
        i_sub : in std_logic; --first input of first mux
        i_sll : in std_logic; --second input of fifth mux
        i_srl : in std_logic; --second input of fifth mux
        i_sra : in std_logic; --second input of fifth mux
        i_slt : in std_logic; --first input of first mux
        i_beq : in std_logic; --first input of first mux
        i_bne : in std_logic; --first input of first mux
        i_lui : in std_logic; --second input of fifth mux
        i_default : in std_logic; --second input of sixth mux
        i_overflow : in std_logic;
        i_shamt : in std_logic_vector(4 downto 0);
        o_overflowOut : out std_logic;
        o_branchFlag : out std_logic;
        o_output : out std_logic_vector(31 downto 0)
    );
end ALU;

architecture structural of ALU is

    component andg2 is
      port(i_A          : in std_logic;
           i_B          : in std_logic;
           o_F          : out std_logic);
    end component;

    component norg2 is
      port(i_A          : in std_logic;
             i_B          : in std_logic;
             o_F          : out std_logic);
    end component;

    component org2 is 
        port(i_A : in std_logic;
             i_B : in std_logic;
             o_F : out std_logic);
    end component;

    component invg is
        port(
            i_A : in std_logic;
            o_F : out std_logic);
    end component;

    component xorg2 is
        port(
            i_A : in std_logic;
            i_B : in std_logic;
            o_F : out std_logic);
    end component;

    component mux2t1 is
        port(
            i_S : in std_logic;
            i_D0 : in std_logic;
            i_D1 : in std_logic;
            o_O : out std_logic);
    end component;

    component andg2_N is
        port(i_D0 : in std_logic_vector(31 downto 0);
             i_D1 : in std_logic_vector(31 downto 0);
             o_O : out std_logic_vector(31 downto 0));
    end component;

    component org2_N is
        port(i_D0 : in std_logic_vector(31 downto 0);
             i_D1 : in std_logic_vector(31 downto 0);
             o_O : out std_logic_vector(31 downto 0));
    end component;

    component xorg2_N is
        port(i_D0 : in std_logic_vector(31 downto 0);
             i_D1 : in std_logic_vector(31 downto 0);
             o_O : out std_logic_vector(31 downto 0));
    end component;

    component norg2_N is
        port(i_D0 : in std_logic_vector(31 downto 0);
             i_D1 : in std_logic_vector(31 downto 0);
             o_O : out std_logic_vector(31 downto 0));
    end component;
    
    component mux2t1_N is
      generic(N : integer);
      port(i_S          : in std_logic;
           i_D0         : in std_logic_vector(N-1 downto 0);
           i_D1         : in std_logic_vector(N-1 downto 0);
           o_O          : out std_logic_vector(N-1 downto 0));
    end component;

    component addSubUnit is
        port(
            i_inputA : in std_logic_vector(31 downto 0);
            i_inputB : in std_logic_vector(31 downto 0);
            i_S : in std_logic; --0 for add, 1 for sub
            o_output : out std_logic_vector(31 downto 0);
            o_overflow : out std_logic_vector(31 downto 0));
    end component;

    component graciebarrelShifter is
        port(i_data   : in std_logic_vector(31 downto 0);
             i_right  : in std_logic;
             i_arith  : in std_logic;
             i_shamt  : in std_logic_vector(4 downto 0);
             o_data   : out std_logic_vector(31 downto 0));
    end component;

    component branchLogic is
        port(
            i_adderOutput : in std_logic_vector(31 downto 0);
            i_beq : in std_logic;
            i_bne : in std_logic;
            o_branch : out std_logic);
    end component;

    signal s_invAdd : std_logic;
    signal s_addSubOutput : std_logic_vector(31 downto 0);
    signal s_addSubOverflow : std_logic_vector(31 downto 0);
    signal s_AND : std_logic_vector(31 downto 0);
    signal s_OR : std_logic_vector(31 downto 0);
    signal s_XOR : std_logic_vector(31 downto 0);
    signal s_NOR : std_logic_vector(31 downto 0);
    signal s_mux1Out : std_logic_vector(31 downto 0);
    signal s_mux2Out : std_logic_vector(31 downto 0);
    signal s_mux3Out : std_logic_vector(31 downto 0);
    signal s_mux4Out : std_logic_vector(31 downto 0);
    signal s_mux5Out : std_logic_vector(31 downto 0);
    signal s_mux6Out : std_logic_vector(31 downto 0);
    signal s_shiftR : std_logic;
    signal s_shifterOutput : std_logic_vector(31 downto 0);
    signal s_shift : std_logic;
    signal s_shamt : std_logic_vector(4 downto 0);
    signal s_bShiftInput : std_logic_vector(31 downto 0);
    signal s_xor1Out : std_logic;

    signal s_sltMuxOut : std_logic;
begin

    or1 : org2
        port map(
            i_A => i_srl,
            i_B => i_sra,
            o_F => s_shiftR);

    or2 : org2
    port map(
            i_A => s_shiftR,
            i_B => i_sll,
            o_F => s_shift);    

    --invert add signal so if you need to add it sends 0 signal to addSubUnit
    notGate : invg
        port map(
            i_A => i_add,
            o_F => s_invAdd);

    adder : addSubUnit
        port map(
            i_inputA => i_inputA,
            i_inputB => i_inputB,
            i_S => i_sub or i_slt or i_bne or i_beq,
            o_output => s_addSubOutput,
            o_overflow => s_addSubOverflow);

    bLogic: branchLogic
        port map(
            i_adderOutput => s_addSubOutput,
            i_beq => i_beq,
            i_bne => i_bne,
            o_branch => o_branchFlag);

    xor1: xorg2
        port map(
            i_A => s_addSubOverflow(31),
            i_B => s_addSubOverflow(30),
            o_F => s_xor1Out);

    and1: andg2
        port map(
            i_A => i_overflow,
            i_B => s_xor1Out,
            o_F => o_overflowOut);

    and0: andg2_N
        port map(
            i_D0 => i_inputA,
            i_D1 => i_inputB,
            o_O => s_AND);

    or0 : org2_N
        port map(
            i_D0 => i_inputA,
            i_D1 => i_inputB,
            o_O => s_OR);

    xor0 : xorg2_N
        port map(
            i_D0 => i_inputA,
            i_D1 => i_inputB,
            o_O => s_XOR);

    nor0 : norg2_N
        port map(
            i_D0 => i_inputA,
            i_D1 => i_inputB,
            o_O => s_NOR);

    muxShift : mux2t1_N
        generic map(N => 5)
        port map(
            i_S => i_lui,
            i_D0 => i_shamt,
            i_D1 => "10000",
            o_O => s_shamt);

    mux0 : mux2t1_N
        generic map(N => 32)
        port map(
            i_S => i_lui,
            i_D0 => i_inputA,
            i_D1 => i_inputB,
            o_O => s_bShiftInput);

    bShift : graciebarrelShifter
        port map(
            i_data   => s_bShiftInput,
            i_right  => s_shiftR,
            i_arith  => i_sra,
            i_shamt  => s_shamt,
            o_data   => s_shifterOutput);

    mux1 : mux2t1_N
        generic map(N => 32)
        port map(
            i_S => i_and,
            i_D0 => s_addSubOutput,
            i_D1 => s_AND,
            o_O => s_mux1Out);

    mux2 : mux2t1_N
        generic map(N => 32)
        port map(
            i_S => i_or,
            i_D0 => s_mux1Out,
            i_D1 => s_OR,
            o_O => s_mux2Out);

    mux3 : mux2t1_N
        generic map(N => 32)
        port map(
            i_S => i_xor,
            i_D0 => s_mux2Out,
            i_D1 => s_XOR,
            o_O => s_mux3Out);

    mux4 : mux2t1_N
        generic map(N => 32)
        port map(
            i_S => i_nor,
            i_D0 => s_mux3Out,
            i_D1 => s_NOR,
            o_O => s_mux4Out);
    
    mux5 : mux2t1_N
        generic map(N => 32)
        port map(
            i_S => s_shift or i_lui,
            i_D0 => s_mux4Out,
            i_D1 => s_shifterOutput,
            o_O => s_mux5Out);
    
    mux6 : mux2t1_N
        generic map(N => 32)
        port map(
            i_S => i_default,
            i_D0 => s_mux5Out,
            i_D1 => x"00000000",
            o_O => s_mux6Out);

    --this mux outputs the slt bit 0 output according to this truth table
    --todo add truth table
    slt_Mux : mux2t1
    port map(i_S       => i_inputA(31) xor i_inputB(31),
         i_D0      => s_addSubOutput(31),
         i_D1      => s_addSubOutput(31) xor s_xor1Out,
         o_O       => s_sltMuxOut);

    mux7: mux2t1_N
    generic map(N => 32)
        port map(
            i_S => i_slt,
            i_D0 => s_mux6Out,
            i_D1 => "0000000000000000000000000000000" & s_sltMuxOut,
            o_O => o_output);

end structural;

    