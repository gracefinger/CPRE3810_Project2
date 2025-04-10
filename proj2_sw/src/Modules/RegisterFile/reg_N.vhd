-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Lab 2
-------------------------------------------------------------------------

-- reg_N.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a structural implementation of
-- an N-bit register utilizing N D Flip Flops with parallel
-- access and reset signals.
--
-- NOTES:
-- 02/06/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity reg_N is
    --generic(N : integer := 32);
    port(i_w_en        : in std_logic;                        -- write enable input
         i_reset       : in std_logic;                        -- reset input
         i_clock       : in std_logic;                        -- clock signal
         i_Data        : in std_logic_vector(31 downto 0);   -- data vector input
         o_out         : out std_logic_vector(31 downto 0)); -- data vector output
end reg_N;

architecture mixed of reg_N is 

    -- D Flip Flop
    component dffg is
        port(i_CLK        : in std_logic;     -- Clock input
             i_RST        : in std_logic;     -- Reset input
             i_WE         : in std_logic;     -- Write enable input
             i_D          : in std_logic;     -- Data value input
             o_Q          : out std_logic);   -- Data value output
    end component;

begin

    -- Instantiate N dffg instances.
    G_NBit_DFF: for i in 0 to 31 generate
        DFFI: dffg port map(
            i_CLK       => i_clock,
            i_RST       => i_reset,
            i_WE        => i_w_en,
            i_D         => i_Data(i),
            o_Q         => o_out(i));
    end generate G_NBit_DFF;
  
end mixed;
