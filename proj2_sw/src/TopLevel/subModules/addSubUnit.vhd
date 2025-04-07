library IEEE;
use IEEE.std_logic_1164.all;

entity addSubUnit is 
    port(
        i_inputA : in std_logic_vector(31 downto 0);
        i_inputB : in std_logic_vector(31 downto 0);
        i_S : in std_logic; --0 for add, 1 for sub
        o_output : out std_logic_vector(31 downto 0);
        o_overflow : out std_logic_vector(31 downto 0));
end addSubUnit;

architecture structural of addSubUnit is

    component invg_N is
        port(i_D0 : in std_logic_vector(31 downto 0);
             o_O : out std_logic_vector(31 downto 0));
    end component;

    component ripple_carry_adder is
        generic(N : integer := 32);
        port(i_A               : in std_logic_vector(N-1 downto 0);
             i_B               : in std_logic_vector(N-1 downto 0);
             C_in              : in std_logic;
             S_out             : out std_logic_vector(N-1 downto 0);
             C_out             : out std_logic_vector(N-1 downto 0));
    end component;

    component mux2t1_N is
        generic(N : integer := 32); -- Generic of type integer for input/output data width. Default value is 32.
        port(i_S          : in std_logic;
             i_D0         : in std_logic_vector(N-1 downto 0);
             i_D1         : in std_logic_vector(N-1 downto 0);
             o_O          : out std_logic_vector(N-1 downto 0));
      
    end component;

    signal invertB : std_logic_vector(31 downto 0);
    signal twoCompB : std_logic_vector(31 downto 0);
    signal adder1Cout : std_logic_vector(31 downto 0);
    signal muxOut : std_logic_vector(31 downto 0);

begin
    
    notg : invg_N
        port map(
            i_D0 => i_inputB,
            o_O => invertB);

    --adder1 : ripple_carry_adder
    --    port map(
    --        i_A => invertB,
    --        i_B => x"00000001",
    --        C_in => '0',
    --        S_out => twoCompB,
    --        C_out => adder1Cout);

    mux1 : mux2t1_N
        port map(
            i_S => i_S,
            i_D0 => i_inputB,
            i_D1 => invertB,
            o_O => muxOut);

    adder2 : ripple_carry_adder
        port map(
            i_A => i_inputA,
            i_B => muxOut,
            C_in => i_S,
            S_out => o_output,
            C_out => o_overflow);
            
end structural;