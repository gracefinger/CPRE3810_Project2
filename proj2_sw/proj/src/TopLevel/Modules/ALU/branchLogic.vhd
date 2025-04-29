library IEEE;
use IEEE.std_logic_1164.all;

entity branchLogic is
    port(
        i_adderOutput : in std_logic_vector(31 downto 0);
        i_beq : in std_logic;
        i_bne : in std_logic;
        o_branch : out std_logic);
end branchLogic;

architecture behavioral of branchLogic is

    component zeroDetection is
    port(i_Data        : in std_logic_vector(31 downto 0);
         o_isZero      : out std_logic);
    end component;

    signal s_isZero  : std_logic;

begin
    
    ZD: zeroDetection
    port map(i_Data    => i_adderOutput,
             o_isZero  => s_isZero);

    o_branch  <= (s_isZero and (not i_bne) and i_beq) or ((not s_isZero) and i_bne and (not i_beq));

end behavioral;