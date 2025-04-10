-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 1
-------------------------------------------------------------------------
--
-- equalDetection.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a 32-bit zero detection VHDL file.
--
-- NOTES:
-- 03/22/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity equalDetection is 
    port(i_A           : in std_logic_vector(31 downto 0);
         i_B           : in std_logic_vector(31 downto 0);
         o_isZero      : out std_logic);
end equalDetection;

architecture structural of equalDetection is

    component addSubUnit is 
    port(i_inputA   : in std_logic_vector(31 downto 0);
         i_inputB   : in std_logic_vector(31 downto 0);
         i_S        : in std_logic; --0 for add, 1 for sub
         o_output   : out std_logic_vector(31 downto 0);
         o_overflow : out std_logic_vector(31 downto 0));
    end component;

    signal s_result : std_logic_vector(31 downto 0);
    signal s_ovfl   : std_logic_vector(31 downto 0);

    signal or1   : std_logic;
    signal or2   : std_logic;
    signal or3   : std_logic;
    signal or4   : std_logic;
    signal or5   : std_logic;
    signal or6   : std_logic;
    signal or7   : std_logic;
    signal or8   : std_logic;
    signal or9   : std_logic;
    signal or10  : std_logic;
    signal or11  : std_logic;
    signal or12  : std_logic;
    signal or13  : std_logic;
    signal or14  : std_logic;
    signal or15  : std_logic;
    signal or16  : std_logic;
    signal or17  : std_logic;
    signal or18  : std_logic;
    signal or19  : std_logic;
    signal or20  : std_logic;
    signal or21  : std_logic;
    signal or22  : std_logic;
    signal or23  : std_logic;
    signal or24  : std_logic;
    signal or25  : std_logic;
    signal or26  : std_logic;
    signal or27  : std_logic;
    signal or28  : std_logic;
    signal or29  : std_logic;
    signal or30  : std_logic;
    signal or31  : std_logic;
    signal o_z   : std_logic;

begin

    Sub: addSubUnit
    port map(i_inputA     => i_A;
             i_inputB     => i_B;
             i_S          => '1';
             o_output     => s_result;
             o_overflow   => s_ovfl);

    or1   <=  s_result(31) or s_result(30);
    or2   <=  s_result(29) or s_result(28);
    or3   <=  s_result(27) or s_result(26);
    or4   <=  s_result(25) or s_result(24);
    or5   <=  s_result(23) or s_result(22);
    or6   <=  s_result(21) or s_result(20);
    or7   <=  s_result(19) or s_result(18);
    or8   <=  s_result(17) or s_result(16);
    or9   <=  s_result(15) or s_result(14);
    or10  <=  s_result(13) or s_result(12);
    or11  <=  s_result(11) or s_result(10);
    or12  <=  s_result(9) or s_result(8);
    or13  <=  s_result(7) or s_result(6);
    or14  <=  s_result(5) or s_result(4);
    or15  <=  s_result(3) or s_result(2);
    or16  <=  s_result(1) or s_result(0);
    or17  <=  or1 or or2;
    or18  <=  or3 or or4;
    or19  <=  or5 or or6;
    or20  <=  or7 or or8;
    or21  <=  or9 or or10;
    or22  <=  or11 or or12;
    or23  <=  or13 or or14;
    or24  <=  or15 or or16;
    or25  <=  or17 or or18;
    or26  <=  or19 or or20;
    or27  <=  or21 or or22;
    or28  <=  or23 or or24;
    or29  <=  or25 or or26;
    or30  <=  or27 or or28;
    or31  <=  or29 or or30;

    o_z   <= not or31;

    o_isZero <= o_z;

end structural;