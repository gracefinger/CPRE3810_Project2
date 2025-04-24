library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_hazardDetectionUnit is
    generic(gCLK_HPER : time := 10 ns;
            DATA_WIDTH : integer := 32);
end tb_hazardDetectionUnit;

architecture behavior of tb_hazardDetectionUnit is
    constant cCLK_PER : time := gCLK_HPER * 2;

    component hazardDetectionUnit is
        port(
            i_opcode        : in std_logic_vector(5 downto 0);
            i_funct         : in std_logic_vector(5 downto 0);
            i_rsAddress     : in std_logic_vector(4 downto 0);
            i_rtAddress     : in std_logic_vector(4 downto 0);
            i_EX_RegWrAddr  : in std_logic_vector(4 downto 0); --address of instruction in EX
            i_EX_RegWr      : in std_logic;
            i_MEM_RegWrAddr : in std_logic_vector(4 downto 0);
            i_MEM_RegWr     : in std_logic;
            i_branch        : in std_logic;
            i_lw_stall      : in std_logic;
            i_EX_halt       : in std_logic;
            i_MEM_halt      : in std_logic;
            o_IF_ID_stall   : out std_logic;
            o_ID_EX_stall   : out std_logic; --always 0
            o_EX_MEM_stall  : out std_logic; --always 0
            o_MEM_WB_stall  : out std_logic; --always 0
            o_PC_stall      : out std_logic;
            o_IF_ID_flush   : out std_logic;
            o_ID_EX_flush   : out std_logic;
            o_EX_MEM_flush  : out std_logic; --always 0
            o_MEM_WB_flush  : out std_logic);
    end component;

    signal s_opcode        : std_logic_vector(5 downto 0);
    signal s_funct         : std_logic_vector(5 downto 0);
    signal s_rsAddress     : std_logic_vector(4 downto 0);
    signal s_rtAddress     : std_logic_vector(4 downto 0);
    signal s_EX_RegWrAddr  : std_logic_vector(4 downto 0); --address of instruction in EX
    signal s_EX_RegWr      : std_logic;
    signal s_MEM_RegWrAddr : std_logic_vector(4 downto 0);
    signal s_MEM_RegWr     : std_logic;
    signal s_branch        : std_logic;
    signal s_lw_stall      : std_logic;
    signal s_EX_halt       : std_logic;
    signal s_MEM_halt      : std_logic;
    signal s_IF_ID_stall   : std_logic;
    signal s_ID_EX_stall   : std_logic; --always 0
    signal s_EX_MEM_stall  : std_logic; --always 0
    signal s_MEM_WB_stall  : std_logic; --always 0
    signal s_PC_stall      : std_logic;
    signal s_IF_ID_flush   : std_logic;
    signal s_ID_EX_flush   : std_logic;
    signal s_EX_MEM_flush  : std_logic; --always 0
    signal s_MEM_WB_flush  : std_logic;

begin 

    DUT: hazardDetectionUnit
    port map(
        i_opcode        => s_opcode,
        i_funct         => s_funct, 
        i_rsAddress     => s_rsAddress,
        i_rtAddress     => s_rtAddress,
        i_EX_RegWrAddr  => s_EX_RegWrAddr,
        i_EX_RegWr      => s_EX_RegWr,
        i_MEM_RegWrAddr => s_MEM_RegWrAddr,
        i_MEM_RegWr     => s_MEM_RegWr,
        i_branch        => s_branch,
        i_lw_stall      => s_lw_stall,
        i_EX_halt       => s_EX_halt,
        i_MEM_halt      => s_MEM_halt,
        o_IF_ID_stall   => s_IF_ID_stall,
        o_ID_EX_stall   => s_ID_EX_stall,
        o_EX_MEM_stall  => s_EX_MEM_stall,
        o_MEM_WB_stall  => s_MEM_WB_stall,
        o_PC_stall      => s_PC_stall,
        o_IF_ID_flush   => s_IF_ID_flush,
        o_ID_EX_flush   => s_ID_EX_flush,
        o_EX_MEM_flush  => s_EX_MEM_flush,
        o_MEM_WB_flush  => s_MEM_WB_flush);

    P_CLK: process
    begin
        CLK <= '0';
        wait for gCLK_HPER;
        CLK <= '1';
        wait for gCLK_HPER;
    end process;
    
    P_TB: process
    begin
    
        RST <= '1';
        wait for cCLK_PER;
        RST <= '0';

        --Test 1
        s_opcode        <= "000000"; --add instruction
        s_funct         <= "100000"; --add instruction
        s_rsAddress     <= "10000";
        s_rtAddress     <= "10004";
        s_EX_RegWrAddr  <=
        s_EX_RegWr      <=
        s_MEM_RegWrAddr <=
        s_MEM_RegWr     <=
        s_branch        <=
        s_lw_stall      <=
        s_EX_halt       <=
        s_MEM_halt      <=
        wait for cCLK_PER;
        assert(s_IF_ID_stall = '0')
        report "Test 1 failed: incorrect s_IF_ID_stall" severity error;
        assert(s_ID_EX_stall = '0')
        report "Test 1 failed: incorrect s_ID_EX_stall" severity error;
        assert(s_EX_MEM_stall = '0')
        report "Test 1 failed: incorrect s_EX_MEM_stall" severity error;
        assert(s_MEM_WB_stall = '0')
        report "Test 1 failed: incorrect s_MEM_WB_stall" severity error;
        assert(s_IF_ID_flush = '0')
        report "Test 1 failed: incorrect s_IF_ID_flush" severity error;