-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Lab 2
-------------------------------------------------------------------------

-- PC.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a structural implementation of
-- an N-bit register utilizing N D Flip Flops with parallel
-- access and reset signals, this is the PC specifically.
--
-- NOTES:
-- 03/26/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity PC is
    port(i_w_en        : in std_logic;                        -- write enable input
         i_stall       : in std_logic;                        -- stall signal
         i_reset       : in std_logic;                        -- reset input
         i_clock       : in std_logic;                        -- clock signal
         i_Data        : in std_logic_vector(31 downto 0);   -- data vector input
         o_out         : out std_logic_vector(31 downto 0)); -- data vector output
end PC;

architecture mixed of PC is
    signal s_D    : std_logic_vector(31 downto 0);
    signal s_Q    : std_logic_vector(31 downto 0);

    -- Combined write enable that considers both normal write enable and stall
    signal s_effective_w_en : std_logic;
  
  begin
  
    o_out <= s_Q;

    -- Calculate effective write enable (disable writes when stalled)
    s_effective_w_en <= i_w_en and (not i_stall);
    
    -- Create a multiplexed input to the FF based on i_WE
    with s_effective_w_en select
      s_D <= i_Data when '1',
             s_Q when others;
    
    -- This process handles the asyncrhonous reset and
    -- synchronous write. We want to be able to reset 
    -- our processor's registers so that we minimize
    -- glitchy behavior on startup.
    process (i_clock, i_reset)
    begin
      if (i_reset = '1') then
        s_Q <= x"00400000";
      elsif (rising_edge(i_clock)) then
        s_Q <= s_D;
      end if;
  
    end process;
    
  end mixed;
