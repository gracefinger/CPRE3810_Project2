-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Lab 2
-------------------------------------------------------------------------

-- regFile.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of a MIPS register
-- file with 32 registers, each with a width of 32 bits.
--
-- NOTES:
-- 02/13/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
--use work.mux_bus.all;
use work.MIPS_types.all;

entity regFile is 
    port(i_data : in std_logic_vector(31 downto 0);
         rd     : in std_logic_vector(4 downto 0);
         rs     : in std_logic_vector(4 downto 0);
         rt     : in std_logic_vector(4 downto 0);
         w_en   : in std_logic;
         RST    : in std_logic;
         CLK    : in std_logic;
         out_1  : out std_logic_vector(31 downto 0);
         out_2  : out std_logic_vector(31 downto 0));
end regFile;

architecture structural of regFile is
    -- COMPONENTS
    -- decoder
    component decoder5t32 is 
        port(D_IN       : in std_logic_vector(4 downto 0);
             i_w_en     : in std_logic;
             F_OUT      : out std_logic_vector(31 downto 0));
    end component;

    -- register
    component reg_N is
        port(i_w_en        : in std_logic;                        
             i_reset       : in std_logic;                        
             i_clock       : in std_logic;                        
             i_Data        : in std_logic_vector(31 downto 0);   
             o_out         : out std_logic_vector(31 downto 0)); 
    end component;

    -- stack pointer reg
    component stackPointer is 
        port(i_w_en        : in std_logic;                        -- write enable input
             i_reset       : in std_logic;                        -- reset input
             i_clock       : in std_logic;                        -- clock signal
             i_Data        : in std_logic_vector(31 downto 0);   -- data vector input
             o_out         : out std_logic_vector(31 downto 0)); -- data vector output
    end component;

    -- mux
    component mux32t1_32 is
        port(i_D      : in t_bus_32x32;
             i_S      : in std_logic_vector(4 downto 0);
             o_O      : out std_logic_vector(31 downto 0));
    end component;

    -- SIGNALS
    -- decoder output vector
    signal s_dec     : std_logic_vector(31 downto 0);

    -- register output 2D array
    signal s_out_bus : t_bus_32x32;

begin

    -- decoder
    decoder: decoder5t32
    port MAP(D_IN   => rd,
             i_w_en => w_en,
             F_OUT  => s_dec);

    -- set $zero to 0
    zeroReg: reg_N
    port MAP(i_w_en   => s_dec(0),
             i_reset  => '1',
             i_clock  => CLK,
             i_Data   => i_data,
             o_out    => s_out_bus(0));

    -- instantiate remaining 31 registers
    G_32_REG: for i in 1 to 28 generate
        REGI: reg_N port map(
            i_w_en   => s_dec(i),
            i_reset  => RST,
            i_clock  => CLK,
            i_Data   => i_data,
            o_out    => s_out_bus(i));
    end generate G_32_REG;

    -- set $sp (29)
    spReg: stackPointer
    port MAP(i_w_en   => s_dec(29),
             i_reset  => RST,
             i_clock  => CLK,
             i_Data   => i_data,
             o_out    => s_out_bus(29));

    -- instantiate remaining 31 registers
    G_32_REGLAST: for i in 30 to 31 generate
        REGI: reg_N port map(
            i_w_en   => s_dec(i),
            i_reset  => RST,
            i_clock  => CLK,
            i_Data   => i_data,
            o_out    => s_out_bus(i));
    end generate G_32_REGLAST;

    -- mux 1 for out_1 (rs)
    mux1: mux32t1_32
    port MAP(i_D    => s_out_bus,
             i_S    => rs,
             o_O    => out_1);

    -- mux 2 for out_2 (rt)
    mux2: mux32t1_32
    port MAP(i_D    => s_out_bus,
             i_S    => rt,
             o_O    => out_2);

end structural;