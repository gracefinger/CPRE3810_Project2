-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Lab 1
-------------------------------------------------------------------------
-- ripple_carry_adder.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of an N-bit  
-- ripple carry adder using structural VHDL.
--
--
-- NOTES:
-- 01/31/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

-- Create ripple_carry_adder entity with port mappings
entity ripple_carry_adder is
    generic(N : integer := 32);
    port(i_A               : in std_logic_vector(N-1 downto 0);
         i_B               : in std_logic_vector(N-1 downto 0);
         C_in              : in std_logic;
         S_out             : out std_logic_vector(N-1 downto 0);
         C_out             : out std_logic_vector(N-1 downto 0));
end ripple_carry_adder;

-- Declare ripple_carry_adder entity architecture components and signals
architecture structure of ripple_carry_adder is

    -- Full Adder
    component structural_full_adder is
        port(i_0            : in std_logic;
             i_1            : in std_logic;
             i_C            : in std_logic;
             o_S            : out std_logic;
             o_C            : out std_logic);
    end component;

    signal s_C_out : std_logic_vector(N-1 downto 0);

begin

    C_out  <=  s_C_out;

    -- Instantiate one adder with C_in input.
    first_adder: structural_full_adder port map(
                i_0    => i_A(0),
                i_1    => i_B(0),
                i_C    => C_in,
                o_S    => S_out(0),
                o_C    => s_C_out(0));

    -- Instantiate N adder instances after initial instantiation.
    G_NBit_ADDER: for i in 1 to N-1 generate
      ADDERI: structural_full_adder port map(
                i_0     => i_A(i),
                i_1     => i_B(i),
                i_C     => s_C_out(i-1),
                o_S     => S_out(i),
                o_C     => s_C_out(i));
    end generate G_NBit_ADDER;
    
  end structure;