-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 1
-------------------------------------------------------------------------

-- stackPointer.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a structural implementation of
-- an N-bit register utilizing N D Flip Flops with parallel
-- access and reset signals, this is the stack pointer specifically.
--
-- NOTES:
-- 04/02/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity stackPointer is
    port(i_w_en        : in std_logic;                        -- write enable input
         i_reset       : in std_logic;                        -- reset input
         i_clock       : in std_logic;                        -- clock signal
         i_Data        : in std_logic_vector(31 downto 0);   -- data vector input
         o_out         : out std_logic_vector(31 downto 0)); -- data vector output
end stackPointer;

architecture mixed of stackPointer is
    signal s_D    : std_logic_vector(31 downto 0);
    signal s_Q    : std_logic_vector(31 downto 0);
  
  begin
  
    o_out <= s_Q;
    
    -- Create a multiplexed input to the FF based on i_WE
    with i_w_en select
      s_D <= i_Data when '1',
             s_Q when others;
    
    -- This process handles the asyncrhonous reset and
    -- synchronous write. We want to be able to reset 
    -- our processor's registers so that we minimize
    -- glitchy behavior on startup.
    process (i_clock, i_reset)
    begin
      if (i_reset = '1') then
        s_Q <= x"00000000";--x"7FFFEFFC";
      elsif (rising_edge(i_clock)) then
        s_Q <= s_D;
      end if;
  
    end process;
    
  end mixed;
