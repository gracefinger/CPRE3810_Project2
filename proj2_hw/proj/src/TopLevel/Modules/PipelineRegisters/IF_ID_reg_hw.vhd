-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 2
-------------------------------------------------------------------------
-- IF_ID_reg_hw.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a structural implementation of
-- an N-bit register utilizing N D Flip Flops with parallel
-- access and reset signals, this is the IF/ID register specifically.
--
-- NOTES:
-- 04/07/25 - Created
-- 04/22/25 - Modified to support pipeline stalling
-------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;

entity IF_ID_reg_hw is
    port(i_w_en   : in std_logic;
         i_stall  : in std_logic;           
         i_flush  : in std_logic;
         i_reset  : in std_logic;
         i_clock  : in std_logic;
         i_PCPlus4: in std_logic_vector(31 downto 0);
         i_Instr  : in std_logic_vector(31 downto 0);
         o_PCPlus4: out std_logic_vector(31 downto 0);
         o_Instr  : out std_logic_vector(31 downto 0));
end IF_ID_reg_hw;

architecture mixed of IF_ID_reg_hw is
    signal s_PCPlus4D : std_logic_vector(31 downto 0);
    signal s_PCPlus4Q : std_logic_vector(31 downto 0);
    signal s_InstrD   : std_logic_vector(31 downto 0);
    signal s_InstrQ   : std_logic_vector(31 downto 0);
    signal s_ToFlushOrNotToFlush    : std_logic_vector(31 downto 0);
    
    -- Combined write enable that considers both normal write enable and stall
    signal s_effective_w_en  : std_logic;
    signal s_effective_reset : std_logic;

    component mux2t1_N is
        generic(N : integer := 32); 
        port(i_S          : in std_logic;
             i_D0         : in std_logic_vector(N-1 downto 0);
             i_D1         : in std_logic_vector(N-1 downto 0);
             o_O          : out std_logic_vector(N-1 downto 0));
      end component;
    
begin
    -- Output assignments
    o_PCPlus4 <= s_PCPlus4Q;
    o_Instr <= s_InstrQ;
    
    -- Calculate effective write enable (disable writes when stalled)
    s_effective_w_en <= i_w_en and (not i_stall);

    PCMux: mux2t1_N
    generic map(N => 32)
    port map(i_S          => i_flush,
             i_D0         => i_Instr,
             i_D1         => x"00000000",
             o_O          => s_ToFlushOrNotToFlush);

    -- Calculate effective reset signal (resets on flush)
    s_effective_reset <= i_reset; --or i_flush;
    
    -- Create a multiplexed input to the FF based on effective write enable
    with s_effective_w_en select
        s_PCPlus4D <= i_PCPlus4 when '1',
                      s_PCPlus4Q when others;
    
    with s_effective_w_en select
        s_InstrD <= s_ToFlushOrNotToFlush when '1',
                    s_InstrQ when others;
    
    -- This process handles the asynchronous reset and
    -- synchronous write. We want to be able to reset
    -- our processor's registers so that we minimize
    -- glitchy behavior on startup.
    process (i_clock, s_effective_reset)
    begin
        if (s_effective_reset = '1') then
            s_PCPlus4Q <= x"00000000";
            s_InstrQ <= x"00000000";
        elsif (rising_edge(i_clock)) then
            s_PCPlus4Q <= s_PCPlus4D;
            s_InstrQ <= s_InstrD;
        end if;
    end process;
end mixed;
