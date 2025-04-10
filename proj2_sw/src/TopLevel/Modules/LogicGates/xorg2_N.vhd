library IEEE;
use IEEE.std_logic_1164.all;

entity xorg2_N is

  port(i_D0          : in std_logic_vector(31 downto 0);
       i_D1          : in std_logic_vector(31 downto 0);
       o_O          : out std_logic_vector(31 downto 0));

end xorg2_N;

architecture mixed of xorg2_N is

    component xorg2 is
        port(i_A          : in std_logic;
             i_B          : in std_logic;
             o_F          : out std_logic);
    end component;
begin
    G_NBit_xorg2: for i in 0 to 31 generate
        xorg2I: xorg2 port map(
            i_A => i_D0(i),
            i_B => i_D1(i),
            o_F => o_O(i));
    end generate G_NBit_xorg2;
  
end mixed;