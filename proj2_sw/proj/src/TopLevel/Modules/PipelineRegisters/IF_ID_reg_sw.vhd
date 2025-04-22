-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 2
-------------------------------------------------------------------------

-- IF_ID_reg_sw.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a structural implementation of
-- an N-bit register utilizing N D Flip Flops with parallel
-- access and reset signals, this is the IF/ID register specifically.
--
-- NOTES:
-- 04/07/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity IF_ID_reg_sw is
    port(i_w_en        : in std_logic;
         i_reset       : in std_logic;
         i_clock       : in std_logic;
         i_PCPlus4     : in std_logic_vector(31 downto 0);
         i_Instr       : in std_logic_vector(31 downto 0);
         o_PCPlus4     : out std_logic_vector(31 downto 0);
         o_Instr       : out std_logic_vector(31 downto 0));
end IF_ID_reg_sw;

architecture mixed of IF_ID_reg_sw is
    signal s_PCPlus4D    : std_logic_vector(31 downto 0);
    signal s_PCPlus4Q    : std_logic_vector(31 downto 0);

    signal s_InstrD      : std_logic_vector(31 downto 0);
    signal s_InstrQ      : std_logic_vector(31 downto 0);
  
  begin
  
    o_PCPlus4 <= s_PCPlus4Q;
    o_Instr   <= s_InstrQ;
    
    -- Create a multiplexed input to the FF based on i_WE
    with i_w_en select
    s_PCPlus4D <= i_PCPlus4 when '1',
        s_PCPlus4Q when others;

    with i_w_en select
    s_InstrD <= i_Instr when '1',
        s_InstrQ when others;
    
    -- This process handles the asyncrhonous reset and
    -- synchronous write. We want to be able to reset 
    -- our processor's registers so that we minimize
    -- glitchy behavior on startup.
    process (i_clock, i_reset)
    begin
      if (i_reset = '1') then
        s_PCPlus4Q <= x"00000000";
        s_InstrQ   <= x"00000000";
      elsif (rising_edge(i_clock)) then
        s_PCPlus4Q <= s_PCPlus4D;
        s_InstrQ   <= s_InstrD;
      end if;
  
    end process;
    
  end mixed;
