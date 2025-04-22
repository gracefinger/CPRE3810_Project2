------------------------------------------------------------------------
-- Emmett Cortese
-- CPR E 3810 - Spring 2025
-- Project 1
-------------------------------------------------------------------------

-- signExtender_N.vhd

-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of a MIPS N bit to
-- 32 bit sign extender
--
-- NOTES:
-- 03/06/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity signExtender_N is
    --generic(N : integer := 32);
    port(imm      : in std_logic_vector(15 downto 0);
         ctrl     : in std_logic;
         ext_imm  : out std_logic_vector(31 downto 0));
end signExtender_N;

architecture mixed of signExtender_N is

signal s_out    : std_logic_vector(31 downto 0);
signal s_msb    : std_logic;
signal s_ctrl   : std_logic;
 
begin

    s_out(15 downto 0)  <= imm(15 downto 0);
    s_msb  <= imm(15);
    s_ctrl <= ctrl;

    with s_msb AND s_ctrl select
        s_out(31 downto 16) <= x"FFFF" when '1',
                               x"0000" when others;

    ext_imm  <= s_out;

end mixed;