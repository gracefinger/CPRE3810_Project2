------------------------------------------------------------------------
-- Grace Finger
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------
-- graciebarrelShifter.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains the strucutural vhdl of the barrel
-- shifter for the ALU.
--
-- 03/04/2025::Design created.
-------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;

library work;
use work.MIPS_types.all;

entity graciebarrelShifter is
    port(i_data   : in std_logic_vector(31 downto 0);
         i_right  : in std_logic;
         i_arith  : in std_logic;
         i_shamt  : in std_logic_vector(4 downto 0);
         o_data   : out std_logic_vector(31 downto 0));
end graciebarrelShifter;

architecture structural of graciebarrelShifter is
    component mux32t1_32 is 
        port(i_D      : in t_bus_32x32;
             i_S      : in std_logic_vector(4 downto 0);
             o_O      : out std_logic_vector(31 downto 0));
    end component;

    component mux4t1_32 is
        port(i_D0     : in std_logic_vector(31 downto 0);
             i_D1     : in std_logic_vector(31 downto 0);
             i_D2     : in std_logic_vector(31 downto 0);
             i_D3     : in std_logic_vector(31 downto 0);
             i_S      : in std_logic_vector(1 downto 0);
             o_O      : out std_logic_vector(31 downto 0));
    end component;

    -- mega mux signal
    signal s_i_32x32Mux  : t_bus_32x32;

begin 

    mux0 : mux4t1_32
    port map(i_D0  => i_data(31 downto 0),
             i_D1  => i_data(31 downto 0),
             i_D2  => i_data(31 downto 0),
             i_D3  => i_data(31 downto 0),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(0));
    
    mux1 : mux4t1_32
    port map(i_D0  => i_data(30 downto 0) & '0',
             i_D1  => i_data(30 downto 0) & '0',
             i_D2  => '0' & i_data(31 downto 1),
             i_D3  => i_data(31) & i_data(31 downto 1),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(1));

    mux2 : mux4t1_32
    port map(i_D0  => i_data(29 downto 0) & "00",
             i_D1  => i_data(29 downto 0) & "00",
             i_D2  => "00" & i_data(31 downto 2),
             i_D3  => i_data(31) & i_data(31) & i_data(31 downto 2),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(2));

    mux3 : mux4t1_32
    port map(i_D0  => i_data(28 downto 0) & "000",
             i_D1  => i_data(28 downto 0) & "000",
             i_D2  => "000" & i_data(31 downto 3),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 3),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(3));

    mux4 : mux4t1_32
    port map(i_D0  => i_data(27 downto 0) & "0000",
             i_D1  => i_data(27 downto 0) & "0000",
             i_D2  => "0000" & i_data(31 downto 4),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 4),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(4));

    mux5 : mux4t1_32
    port map(i_D0  => i_data(26 downto 0) & "00000",
             i_D1  => i_data(26 downto 0) & "00000",
             i_D2  => "00000" & i_data(31 downto 5),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 5),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(5));

    mux6 : mux4t1_32
    port map(i_D0  => i_data(25 downto 0) & "000000",
             i_D1  => i_data(25 downto 0) & "000000",
             i_D2  => "000000" & i_data(31 downto 6),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 6),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(6));

    mux7 : mux4t1_32
    port map(i_D0  => i_data(24 downto 0) & "0000000",
             i_D1  => i_data(24 downto 0) & "0000000",
             i_D2  => "0000000" & i_data(31 downto 7),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 7),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(7));

    mux8 : mux4t1_32
    port map(i_D0  => i_data(23 downto 0) & "00000000",
             i_D1  => i_data(23 downto 0) & "00000000",
             i_D2  => "00000000" & i_data(31 downto 8),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 8),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(8));

    mux9 : mux4t1_32
    port map(i_D0  => i_data(22 downto 0) & "000000000",
             i_D1  => i_data(22 downto 0) & "000000000",
             i_D2  => "000000000" & i_data(31 downto 9),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 9),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(9));

    mux10 : mux4t1_32
    port map(i_D0  => i_data(21 downto 0) & "0000000000",
             i_D1  => i_data(21 downto 0) & "0000000000",
             i_D2  => "0000000000" & i_data(31 downto 10),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 10),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(10));

    mux11 : mux4t1_32
    port map(i_D0  => i_data(20 downto 0) & "00000000000",
             i_D1  => i_data(20 downto 0) & "00000000000",
             i_D2  => "00000000000" & i_data(31 downto 11),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 11),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(11));

    mux12 : mux4t1_32
    port map(i_D0  => i_data(19 downto 0) & "000000000000",
             i_D1  => i_data(19 downto 0) & "000000000000",
             i_D2  => "000000000000" & i_data(31 downto 12),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 12),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(12));

    mux13 : mux4t1_32
    port map(i_D0  => i_data(18 downto 0) & "0000000000000",
             i_D1  => i_data(18 downto 0) & "0000000000000",
             i_D2  => "0000000000000" & i_data(31 downto 13),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 13),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(13));

    mux14 : mux4t1_32
    port map(i_D0  => i_data(17 downto 0) & "00000000000000",
             i_D1  => i_data(17 downto 0) & "00000000000000",
             i_D2  => "00000000000000" & i_data(31 downto 14),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 14),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(14));

    mux15 : mux4t1_32
    port map(i_D0  => i_data(16 downto 0) & "000000000000000",
             i_D1  => i_data(16 downto 0) & "000000000000000",
             i_D2  => "000000000000000" & i_data(31 downto 15),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 15),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(15));

    mux16 : mux4t1_32
    port map(i_D0  => i_data(15 downto 0) & "0000000000000000",
             i_D1  => i_data(15 downto 0) & "0000000000000000",
             i_D2  => "0000000000000000" & i_data(31 downto 16),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 16),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(16));

    mux17 : mux4t1_32
    port map(i_D0  => i_data(14 downto 0) & "00000000000000000",
             i_D1  => i_data(14 downto 0) & "00000000000000000",
             i_D2  => "00000000000000000" & i_data(31 downto 17),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 17),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(17));

    mux18 : mux4t1_32
    port map(i_D0  => i_data(13 downto 0) & "000000000000000000",
             i_D1  => i_data(13 downto 0) & "000000000000000000",
             i_D2  => "000000000000000000" & i_data(31 downto 18),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 18),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(18));

    mux19 : mux4t1_32
    port map(i_D0  => i_data(12 downto 0) & "0000000000000000000",
             i_D1  => i_data(12 downto 0) & "0000000000000000000",
             i_D2  => "0000000000000000000" & i_data(31 downto 19),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 19),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(19));

    mux20 : mux4t1_32
    port map(i_D0  => i_data(11 downto 0) & "00000000000000000000",
             i_D1  => i_data(11 downto 0) & "00000000000000000000",
             i_D2  => "00000000000000000000" & i_data(31 downto 20),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 20),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(20));

    mux21 : mux4t1_32
    port map(i_D0  => i_data(10 downto 0) & "000000000000000000000",
             i_D1  => i_data(10 downto 0) & "000000000000000000000",
             i_D2  => "000000000000000000000" & i_data(31 downto 21),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 21),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(21));

    mux22 : mux4t1_32
    port map(i_D0  => i_data(9 downto 0) & "0000000000000000000000",
             i_D1  => i_data(9 downto 0) & "0000000000000000000000",
             i_D2  => "0000000000000000000000" & i_data(31 downto 22),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 22),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(22));

    mux23 : mux4t1_32
    port map(i_D0  => i_data(8 downto 0) & "00000000000000000000000",
             i_D1  => i_data(8 downto 0) & "00000000000000000000000",
             i_D2  => "00000000000000000000000" & i_data(31 downto 23),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 23),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(23));

    mux24 : mux4t1_32
    port map(i_D0  => i_data(7 downto 0) & "000000000000000000000000",
             i_D1  => i_data(7 downto 0) & "000000000000000000000000",
             i_D2  => "000000000000000000000000" & i_data(31 downto 24),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 24),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(24));

    mux25 : mux4t1_32
    port map(i_D0  => i_data(6 downto 0) & "0000000000000000000000000",
             i_D1  => i_data(6 downto 0) & "0000000000000000000000000",
             i_D2  => "0000000000000000000000000" & i_data(31 downto 25),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 25),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(25));

    mux26 : mux4t1_32
    port map(i_D0  => i_data(5 downto 0) & "00000000000000000000000000",
             i_D1  => i_data(5 downto 0) & "00000000000000000000000000",
             i_D2  => "00000000000000000000000000" & i_data(31 downto 26),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 26),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(26));

    mux27 : mux4t1_32
    port map(i_D0  => i_data(4 downto 0) & "000000000000000000000000000",
             i_D1  => i_data(4 downto 0) & "000000000000000000000000000",
             i_D2  => "000000000000000000000000000" & i_data(31 downto 27),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 27),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(27));

    mux28 : mux4t1_32
    port map(i_D0  => i_data(3 downto 0) & "0000000000000000000000000000",
             i_D1  => i_data(3 downto 0) & "0000000000000000000000000000",
             i_D2  => "0000000000000000000000000000" & i_data(31 downto 28),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 28),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(28));

    mux29 : mux4t1_32
    port map(i_D0  => i_data(2 downto 0) & "00000000000000000000000000000",
             i_D1  => i_data(2 downto 0) & "00000000000000000000000000000",
             i_D2  => "00000000000000000000000000000" & i_data(31 downto 29),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 29),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(29));

    mux30 : mux4t1_32
    port map(i_D0  => i_data(1 downto 0) & "000000000000000000000000000000",
             i_D1  => i_data(1 downto 0) & "000000000000000000000000000000",
             i_D2  => "000000000000000000000000000000" & i_data(31 downto 30),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31 downto 30),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(30));

    mux31 : mux4t1_32
    port map(i_D0  => i_data(0) & "0000000000000000000000000000000",
             i_D1  => i_data(0) & "0000000000000000000000000000000",
             i_D2  => "0000000000000000000000000000000" & i_data(31),
             i_D3  => i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31) & i_data(31),
             i_S   => i_right & i_arith,
             o_O   => s_i_32x32Mux(31));

    megamux : mux32t1_32
    port map(i_D   => s_i_32x32Mux,
             i_S   => i_shamt,
             o_O   => o_data);

end structural;