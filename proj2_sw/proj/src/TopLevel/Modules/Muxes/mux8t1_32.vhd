-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 1
-------------------------------------------------------------------------


-- mux8t1_32.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation for a 32-bit 8:1
-- mux using dataflow VHDL.
--
--
-- NOTES:
-- 03/22/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity mux8t1_32 is 
    port(i_D0     : in std_logic_vector(31 downto 0);
         i_D1     : in std_logic_vector(31 downto 0);
         i_D2     : in std_logic_vector(31 downto 0);
         i_D3     : in std_logic_vector(31 downto 0);
         i_D4     : in std_logic_vector(31 downto 0);
         i_D5     : in std_logic_vector(31 downto 0);
         i_D6     : in std_logic_vector(31 downto 0);
         i_D7     : in std_logic_vector(31 downto 0);
         i_S      : in std_logic_vector(2 downto 0);
         o_O      : out std_logic_vector(31 downto 0));
end mux8t1_32;

architecture dataflow of mux8t1_32 is
begin

    with i_S select
        o_o <= i_D0 when "000",
               i_D1 when "001",
               i_D2 when "010",
               i_D3 when "011",
               i_D4 when "100",
               i_D5 when "101",
               i_D6 when "110",
               i_D7 when "111",
               x"00000000" when others;

end dataflow;