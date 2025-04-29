-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 1
-------------------------------------------------------------------------


-- zeroDetection.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a 32-bit zero detection VHDL file.
--
--
-- NOTES:
-- 03/22/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity zeroDetection is 
    port(i_Data        : in std_logic_vector(31 downto 0);
         o_isZero      : out std_logic);
end zeroDetection;

architecture structural of zeroDetection is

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

    or1   <=  i_Data(31) or i_Data(30);
    or2   <=  i_Data(29) or i_Data(28);
    or3   <=  i_Data(27) or i_Data(26);
    or4   <=  i_Data(25) or i_Data(24);
    or5   <=  i_Data(23) or i_Data(22);
    or6   <=  i_Data(21) or i_Data(20);
    or7   <=  i_Data(19) or i_Data(18);
    or8   <=  i_Data(17) or i_Data(16);
    or9   <=  i_Data(15) or i_Data(14);
    or10  <=  i_Data(13) or i_Data(12);
    or11  <=  i_Data(11) or i_Data(10);
    or12  <=  i_Data(9) or i_Data(8);
    or13  <=  i_Data(7) or i_Data(6);
    or14  <=  i_Data(5) or i_Data(4);
    or15  <=  i_Data(3) or i_Data(2);
    or16  <=  i_Data(1) or i_Data(0);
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