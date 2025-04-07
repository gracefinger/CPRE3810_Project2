-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Lab 1
-------------------------------------------------------------------------


-- mux2t1.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of a 2:1
-- mux using structural VHDL.
--
--
-- NOTES:
-- 1/26/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

-- Create mux entity with port mappings
entity mux2t1 is

    port(i_S                : in std_logic;
         i_D0               : in std_logic;
         i_D1               : in std_logic;
         o_O                : out std_logic);

end mux2t1;

-- Declare mux entity architecture components and signals
architecture structure of mux2t1 is

    -- NOT gate
    component invg is 
        port (i_A           : in std_logic;
              o_F           : out std_logic);
    end component;

    -- AND gate
    component andg2 is
        port(i_A            : in std_logic;
             i_B            : in std_logic;
             o_F            : out std_logic);
    end component;

    -- OR gate
    component org2 is
        port(i_A            : in std_logic;
             i_B            : in std_logic;
             o_F            : out std_logic);
    end component;

    -- signal to carry inverted select bit from n
    signal inv_out          : std_logic;
    -- signal to carry and1 result
    signal a1_out           : std_logic;
    -- signal to carry and2 result
    signal a2_out           : std_logic;

begin

    -- Invert select bit, output to inv_out signal
    n: invg 
        port map(i_A        => i_S,
                 o_F        => inv_out);

    and1: andg2
        port map(i_A        => inv_out,
                 i_B        => i_D0,
                 o_F        => a1_out);

    and2: andg2
        port map(i_A        => i_S,
                 i_B        => i_D1,
                 o_F        => a2_out);

    o: org2
        port map(i_A        => a1_out,
                 i_B        => a2_out,
                 o_F        => o_O);

end structure;