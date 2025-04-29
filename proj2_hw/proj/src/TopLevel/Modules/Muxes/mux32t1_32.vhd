-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Lab 2
-------------------------------------------------------------------------


-- mux32t1_32.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation for a 32-bit 32:1
-- mux using dataflow VHDL.
--
--
-- NOTES:
-- 02/13/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
library work;
use work.MIPS_types.all;


entity mux32t1_32 is 
    port(i_D      : in t_bus_32x32;
         i_S      : in std_logic_vector(4 downto 0);
         o_O      : out std_logic_vector(31 downto 0));
end mux32t1_32;

architecture dataflow of mux32t1_32 is
begin

    o_O <= i_D(to_integer(unsigned(i_S)));

end dataflow;