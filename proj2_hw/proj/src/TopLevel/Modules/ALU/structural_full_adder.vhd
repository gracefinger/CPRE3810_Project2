-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Lab 1
-------------------------------------------------------------------------
-- structural_full_adder.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of a full 
-- structural_full_adder using structural VHDL.
--
--
-- NOTES:
-- 01/30/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

-- Create structural_full_adder entity with port mappings
entity structural_full_adder is
    port(i_0            : in std_logic;
         i_1            : in std_logic;
         i_C            : in std_logic;
         o_S            : out std_logic;
         o_C            : out std_logic);
end structural_full_adder;

-- Declare structural_full_adder entity architecture components and signals
architecture structure of structural_full_adder is

    -- XOR gate
    component xorg2 is 
        port (i_A           : in std_logic;
              i_B           : in std_logic;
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

    -- signal to carry result from first XOR
    signal xor_1        : std_logic;
    -- signal to carry result from first AND
    signal and_1        : std_logic;
    -- signal to carry result from second AND
    signal and_2        : std_logic;
    -- signal to carry result from third AND
    signal and_3        : std_logic;
    -- signal to carry result from first OR
    signal or_1         : std_logic;

begin

    -- XOR i_0 and i_1, output to xor_1 signal
    xor1: xorg2
        port map(i_A    => i_0,
                 i_B    => i_1,
                 o_F    => xor_1);

    -- XOR xor_1 and i_C, output to o_S output
    xor2: xorg2
        port map(i_A    => xor_1,
                 i_B    => i_C,
                 o_F    => o_S);

    -- AND i_0 and i_1, output to and_1 signal
    and1: andg2
        port map(i_A    => i_0,
                 i_B    => i_1,
                 o_F    => and_1);

    -- AND i_1 and i_C, output to and_2 signal
    and2: andg2
        port map(i_A    => i_1,
                 i_B    => i_C,
                 o_F    => and_2);

    -- AND i_0 and i_C, output to and_3 signal
    and3: andg2
        port map(i_A    => i_0,
                 i_B    => i_C,
                 o_F    => and_3);

    -- OR and_1 and and-2, output to or_1 signal
    or1: org2
        port map(i_A    => and_1,
                 i_B    => and_2,
                 o_F    => or_1);

    -- OR or_1 and and_3, output to o_C output
    or2: org2
        port map(i_A    => or_1,
                 i_B    => and_3,
                 o_F    => o_C);

end structure;