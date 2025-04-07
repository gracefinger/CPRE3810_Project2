library IEEE;
use IEEE.std_logic_1164.all;

entity invg_N is

  port(i_D0          : in std_logic_vector(31 downto 0);
       o_O          : out std_logic_vector(31 downto 0));

end invg_N;

architecture mixed of invg_N is

    component invg is
        port(i_A          : in std_logic;
             o_F          : out std_logic);
    end component;
begin
    G_NBit_invg: for i in 0 to 31 generate
        invgI: invg port map(
            i_A => i_D0(i),
            o_F => o_O(i));
    end generate G_NBit_invg;
  
end mixed;