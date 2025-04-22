-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Lab 1
-------------------------------------------------------------------------
-- ones_comp.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of an N-bit wide 
-- one's complementer. It takes a single N-bit input, negates each
-- individual bit, and outputs a single N-bit signal.
--
-- NOTES:
-- 01/30/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity ones_comp is
  generic(N : integer := 16); -- Generic of type integer for input/output data width.
  port(i_n       : in std_logic_vector(N-1 downto 0);
       o_n       : out std_logic_vector(N-1 downto 0));
end ones_comp;

architecture structural of ones_comp is

  component invg is
    port(i_A          : in std_logic;
         o_F          : out std_logic);
  end component;

begin

  -- Instantiate N NOT gate instances.
  G_NBit_NOT: for i in 0 to N-1 generate
    NOTI: invg port map(
            i_A       =>    i_n(i), 
            o_F       =>    o_n(i)); 
  end generate G_NBit_NOT;
  
end structural;
