-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 2
-------------------------------------------------------------------------

-- tb_hw_stall_flush.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a testbench for the stall and flush
-- functionalities of the pipeline registers.
--
-- NOTES:
-- 04/22/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_hw_stall_flush is
    generic(gCLK_HPER : time := 10 ns;
            DATA_WIDTH : integer := 32);
end tb_hw_stall_flush;

architecture behavior of  tb_hw_stall_flush is
    constant cCLK_PER : time := gCLK_HPER * 2;

    component PC is
        port(i_w_en        : in std_logic;                    
             --i_stall       : in std_logic;                    
             i_reset       : in std_logic;                    
             i_clock       : in std_logic;                    
             i_Data        : in std_logic_vector(31 downto 0);
             o_out         : out std_logic_vector(31 downto 0));
    end component;
    -- PC signals
    signal s_PC_i_w_en : std_logic := '1';
    --signal s_PC_i_stall  : std_logic;
    signal s_PC_i_Data, s_PC_o_out    : std_logic_vector(31 downto 0);

    component IF_ID_reg_hw is
        port(i_w_en   : in std_logic;
             i_stall  : in std_logic;           
             i_flush  : in std_logic;
             i_reset  : in std_logic;
             i_clock  : in std_logic;
             i_PCPlus4: in std_logic_vector(31 downto 0);
             i_Instr  : in std_logic_vector(31 downto 0);
             o_PCPlus4: out std_logic_vector(31 downto 0);
             o_Instr  : out std_logic_vector(31 downto 0));
    end component;
    -- IF/ID signals
    signal s_IFID_i_w_en : std_logic := '1';
    signal s_IFID_i_stall, s_IFID_i_flush  : std_logic := '0';
    signal s_IFID_i_PCPlus4, s_IFID_i_Instr, s_IFID_o_PCPlus4, s_IFID_o_Instr  : std_logic_vector(31 downto 0);

    component ID_EX_reg_hw is
        port(i_w_en        : in std_logic;
             i_stall       : in std_logic;
             i_reset       : in std_logic;
             i_clock       : in std_logic;
             i_RegRead1    : in std_logic_vector(31 downto 0);
             i_RegRead2    : in std_logic_vector(31 downto 0);
             i_Immediate   : in std_logic_vector(31 downto 0);
             i_ALUControl  : in std_logic_vector(3 downto 0);
             i_ALUSrc      : in std_logic;
             i_OvflDet     : in std_logic;
             i_ShiftVar    : in std_logic;
             i_Shift       : in std_logic;
             i_SignedLoad  : in std_logic;
             i_lb          : in std_logic;
             i_lh          : in std_logic;
             i_DMemWr      : in std_logic;
             i_MemtoReg    : in std_logic;
             i_RegWr       : in std_logic;
             i_RegWrAddr   : in std_logic_vector(4 downto 0);
             i_Halt        : in std_logic;
             i_jal         : in std_logic;
             i_PCPlus4     : in std_logic_vector(31 downto 0);
             i_ExtenderOut : in std_logic_vector(31 downto 0);
             i_Instr       : in std_logic_vector(31 downto 0);
             o_RegRead1    : out std_logic_vector(31 downto 0);
             o_RegRead2    : out std_logic_vector(31 downto 0);
             o_Immediate   : out std_logic_vector(31 downto 0);
             o_ALUControl  : out std_logic_vector(3 downto 0);
             o_ALUSrc      : out std_logic;
             o_OvflDet     : out std_logic;
             o_ShiftVar    : out std_logic;
             o_Shift       : out std_logic;
             o_SignedLoad  : out std_logic;
             o_lb          : out std_logic;
             o_lh          : out std_logic;
             o_DMemWr      : out std_logic;
             o_MemtoReg    : out std_logic;
             o_RegWr       : out std_logic;
             o_RegWrAddr   : out std_logic_vector(4 downto 0);
             o_Halt        : out std_logic;
             o_jal         : out std_logic;
             o_PCPlus4     : out std_logic_vector(31 downto 0);
             o_ExtenderOut : out std_logic_vector(31 downto 0);
             o_Instr       : out std_logic_vector(31 downto 0));
    end component;
    -- ID/EX signals
    signal s_IDEX_i_w_en : std_logic := '1';
    signal s_IDEX_i_stall, s_IDEX_i_ALUSrc, s_IDEX_i_OvflDet, s_IDEX_i_ShiftVar, s_IDEX_i_Shift, s_IDEX_i_SignedLoad, s_IDEX_i_lb, s_IDEX_i_lh, s_IDEX_i_DMemWr, s_IDEX_i_MemtoReg, s_IDEX_i_RegWr, s_IDEX_i_Halt, s_IDEX_i_jal : std_logic;
    signal s_IDEX_o_ALUSrc, s_IDEX_o_OvflDet, s_IDEX_o_ShiftVar, s_IDEX_o_Shift, s_IDEX_o_SignedLoad, s_IDEX_o_lb, s_IDEX_o_lh, s_IDEX_o_DMemWr, s_IDEX_o_MemtoReg, s_IDEX_o_RegWr, s_IDEX_o_Halt, s_IDEX_o_jal : std_logic;
    signal s_IDEX_i_ALUControl, s_IDEX_o_ALUControl  : std_logic_vector(3 downto 0);
    signal s_IDEX_i_RegWrAddr, s_IDEX_o_RegWrAddr : std_logic_vector(4 downto 0);
    signal s_IDEX_i_RegRead1, s_IDEX_i_RegRead2, s_IDEX_i_Immediate, s_IDEX_i_PCPlus4, s_IDEX_i_ExtenderOut, s_IDEX_i_Instr  : std_logic_vector(31 downto 0);
    signal s_IDEX_o_RegRead1, s_IDEX_o_RegRead2, s_IDEX_o_Immediate, s_IDEX_o_PCPlus4, s_IDEX_o_ExtenderOut, s_IDEX_o_Instr  : std_logic_vector(31 downto 0);


    component EX_MEM_reg_hw is
        port(i_w_en        : in std_logic;
             i_reset       : in std_logic;
             i_clock       : in std_logic;
             i_SignedLoad  : in std_logic;
             i_lb          : in std_logic;
             i_lh          : in std_logic;
             i_DMemWr      : in std_logic;
             i_MemtoReg    : in std_logic;
             i_RegWr       : in std_logic;
             i_RegWrAddr   : in std_logic_vector(4 downto 0);
             i_Halt        : in std_logic;
             i_ALUOut      : in std_logic_vector(31 downto 0);
             i_ALUInputB   : in std_logic_vector(31 downto 0);
             i_jal         : in std_logic;
             i_PCPlus4     : in std_logic_vector(31 downto 0);
             o_SignedLoad  : out std_logic;
             o_lb          : out std_logic;
             o_lh          : out std_logic;
             o_DMemWr      : out std_logic;
             o_MemtoReg    : out std_logic;
             o_RegWr       : out std_logic;
             o_RegWrAddr   : out std_logic_vector(4 downto 0);
             o_Halt        : out std_logic;
             o_ALUOut      : out std_logic_vector(31 downto 0);
             o_ALUInputB   : out std_logic_vector(31 downto 0);
             o_jal         : out std_logic;
             o_PCPlus4     : out std_logic_vector(31 downto 0));
    end component;
    -- EX/MEM signals
    signal s_EXMEM_i_w_en : std_logic := '1';
    signal s_EXMEM_i_SignedLoad, s_EXMEM_i_lb, s_EXMEM_i_lh, s_EXMEM_i_DMemWr, s_EXMEM_i_MemtoReg, s_EXMEM_i_RegWr, s_EXMEM_i_Halt, s_EXMEM_i_jal  : std_logic;
    signal s_EXMEM_o_SignedLoad, s_EXMEM_o_lb, s_EXMEM_o_lh, s_EXMEM_o_DMemWr, s_EXMEM_o_MemtoReg, s_EXMEM_o_RegWr, s_EXMEM_o_Halt, s_EXMEM_o_jal  : std_logic;
    signal s_EXMEM_i_RegWrAddr, s_EXMEM_o_RegWrAddr  : std_logic_vector(4 downto 0);
    signal s_EXMEM_i_ALUOut, s_EXMEM_i_ALUInputB, s_EXMEM_i_PCPlus4, s_EXMEM_o_ALUOut, s_EXMEM_o_ALUInputB, s_EXMEM_o_PCPlus4  : std_logic_vector(31 downto 0);

    component MEM_WB_reg_hw is 
        port(i_w_en        : in std_logic;
             i_reset       : in std_logic;
             i_clock       : in std_logic;
             i_SignedLoad  : in std_logic;
             i_lb          : in std_logic;
             i_lh          : in std_logic;
             i_MemtoReg    : in std_logic;
             i_RegWr       : in std_logic;
             i_RegWrAddr   : in std_logic_vector(4 downto 0);
             i_Halt        : in std_logic;
             i_DMemAddr    : in std_logic_vector(31 downto 0);
             i_DMemOut     : in std_logic_vector(31 downto 0);
             i_jal         : in std_logic;
             i_PCPlus4     : in std_logic_vector(31 downto 0);
             o_SignedLoad  : out std_logic;
             o_lb          : out std_logic;
             o_lh          : out std_logic;
             o_MemtoReg    : out std_logic;
             o_RegWr       : out std_logic;
             o_RegWrAddr   : out std_logic_vector(4 downto 0);
             o_Halt        : out std_logic;
             o_DMemAddr    : out std_logic_vector(31 downto 0);
             o_DMemOut     : out std_logic_vector(31 downto 0);
             o_jal         : out std_logic;
             o_PCPlus4     : out std_logic_vector(31 downto 0));
    end component;
    -- MEM/WB signals
    signal s_MEMWB_i_w_en : std_logic := '1';
    signal s_MEMWB_i_SignedLoad, s_MEMWB_i_lb, s_MEMWB_i_lh, s_MEMWB_i_MemtoReg, s_MEMWB_i_RegWr, s_MEMWB_i_Halt, s_MEMWB_i_jal  : std_logic;
    signal s_MEMWB_o_SignedLoad, s_MEMWB_o_lb, s_MEMWB_o_lh, s_MEMWB_o_MemtoReg, s_MEMWB_o_RegWr, s_MEMWB_o_Halt, s_MEMWB_o_jal  : std_logic;
    signal s_MEMWB_i_RegWrAddr, s_MEMWB_o_RegWrAddr  : std_logic_vector(4 downto 0);
    signal s_MEMWB_i_DMemAddr, s_MEMWB_i_DMemOut, s_MEMWB_i_PCPlus4, s_MEMWB_o_DMemAddr, s_MEMWB_o_DMemOut, s_MEMWB_o_PCPlus4  : std_logic_vector(31 downto 0);

    signal CLK, RST        : std_logic := '0';

begin

    TestPC: PC
    port map(i_w_en  => s_PC_i_w_en,
             --i_stall => s_PC_i_stall,
             i_reset => RST,
             i_clock => CLK,
             i_Data  => s_PC_i_Data,
             o_out   => s_PC_o_out);

    TestIFID: IF_ID_reg_hw
    port map(i_w_en    => s_IFID_i_w_en,
             i_stall   => s_IFID_i_stall,
             i_flush   => s_IFID_i_flush,
             i_reset   => RST,
             i_clock   => CLK,
             i_PCPlus4 => s_IFID_i_PCPlus4,
             i_Instr   => s_IFID_i_Instr,
             o_PCPlus4 => s_IFID_o_PCPlus4,
             o_Instr   => s_IFID_o_Instr);

    TestIDEX: ID_EX_reg_hw
    port map(i_w_en         => s_IDEX_i_w_en,        
             i_stall        => s_IDEX_i_stall,       
             i_reset        => RST,       
             i_clock        => CLK,       
             i_RegRead1     => s_IDEX_i_RegRead1,    
             i_RegRead2     => s_IDEX_i_RegRead2,    
             i_Immediate    => s_IDEX_i_Immediate,   
             i_ALUControl   => s_IDEX_i_ALUControl,  
             i_ALUSrc       => s_IDEX_i_ALUSrc,      
             i_OvflDet      => s_IDEX_i_OvflDet,     
             i_ShiftVar     => s_IDEX_i_ShiftVar,    
             i_Shift        => s_IDEX_i_Shift,       
             i_SignedLoad   => s_IDEX_i_SignedLoad,  
             i_lb           => s_IDEX_i_lb,          
             i_lh           => s_IDEX_i_lh,          
             i_DMemWr       => s_IDEX_i_DMemWr,      
             i_MemtoReg     => s_IDEX_i_MemtoReg,    
             i_RegWr        => s_IDEX_i_RegWr,       
             i_RegWrAddr    => s_IDEX_i_RegWrAddr,   
             i_Halt         => s_IDEX_i_Halt,       
             i_jal          => s_IDEX_i_jal,         
             i_PCPlus4      => s_IDEX_i_PCPlus4,     
             i_ExtenderOut  => s_IDEX_i_ExtenderOut, 
             i_Instr        => s_IDEX_i_Instr,      
             o_RegRead1     => s_IDEX_o_RegRead1,    
             o_RegRead2     => s_IDEX_o_RegRead2,    
             o_Immediate    => s_IDEX_o_Immediate,   
             o_ALUControl   => s_IDEX_o_ALUControl,  
             o_ALUSrc       => s_IDEX_o_ALUSrc,      
             o_OvflDet      => s_IDEX_o_OvflDet,     
             o_ShiftVar     => s_IDEX_o_ShiftVar,    
             o_Shift        => s_IDEX_o_Shift,       
             o_SignedLoad   => s_IDEX_o_SignedLoad,  
             o_lb           => s_IDEX_o_lb,          
             o_lh           => s_IDEX_o_lh,          
             o_DMemWr       => s_IDEX_o_DMemWr,      
             o_MemtoReg     => s_IDEX_o_MemtoReg,    
             o_RegWr        => s_IDEX_o_RegWr,       
             o_RegWrAddr    => s_IDEX_o_RegWrAddr,   
             o_Halt         => s_IDEX_o_Halt,        
             o_jal          => s_IDEX_o_jal,         
             o_PCPlus4      => s_IDEX_o_PCPlus4,     
             o_ExtenderOut  => s_IDEX_o_ExtenderOut, 
             o_Instr        => s_IDEX_o_Instr);

    TestEXMEM: EX_MEM_reg_hw
    port map(i_w_en        => s_EXMEM_i_w_en,     
             i_reset       => RST,      
             i_clock       => CLK,     
             i_SignedLoad  => s_EXMEM_i_SignedLoad,
             i_lb          => s_EXMEM_i_lb,        
             i_lh          => s_EXMEM_i_lh,        
             i_DMemWr      => s_EXMEM_i_DMemWr,    
             i_MemtoReg    => s_EXMEM_i_MemtoReg,  
             i_RegWr       => s_EXMEM_i_RegWr,     
             i_RegWrAddr   => s_EXMEM_i_RegWrAddr, 
             i_Halt        => s_EXMEM_i_Halt,      
             i_ALUOut      => s_EXMEM_i_ALUOut,    
             i_ALUInputB   => s_EXMEM_i_ALUInputB, 
             i_jal         => s_EXMEM_i_jal,       
             i_PCPlus4     => s_EXMEM_i_PCPlus4,   
             o_SignedLoad  => s_EXMEM_o_SignedLoad,
             o_lb          => s_EXMEM_o_lb,        
             o_lh          => s_EXMEM_o_lh,        
             o_DMemWr      => s_EXMEM_o_DMemWr,    
             o_MemtoReg    => s_EXMEM_o_MemtoReg,  
             o_RegWr       => s_EXMEM_o_RegWr,     
             o_RegWrAddr   => s_EXMEM_o_RegWrAddr, 
             o_Halt        => s_EXMEM_o_Halt,      
             o_ALUOut      => s_EXMEM_o_ALUOut,    
             o_ALUInputB   => s_EXMEM_o_ALUInputB, 
             o_jal         => s_EXMEM_o_jal,       
             o_PCPlus4     => s_EXMEM_o_PCPlus4);

    TestMEMWB: MEM_WB_reg_hw
    port map(i_w_en        => s_MEMWB_i_w_en,      
             i_reset       => RST,     
             i_clock       => CLK,     
             i_SignedLoad  => s_MEMWB_i_SignedLoad,
             i_lb          => s_MEMWB_i_lb,        
             i_lh          => s_MEMWB_i_lh,        
             i_MemtoReg    => s_MEMWB_i_MemtoReg,  
             i_RegWr       => s_MEMWB_i_RegWr,     
             i_RegWrAddr   => s_MEMWB_i_RegWrAddr, 
             i_Halt        => s_MEMWB_i_Halt,      
             i_DMemAddr    => s_MEMWB_i_DMemAddr,  
             i_DMemOut     => s_MEMWB_i_DMemOut,   
             i_jal         => s_MEMWB_i_jal,       
             i_PCPlus4     => s_MEMWB_i_PCPlus4,   
             o_SignedLoad  => s_MEMWB_o_SignedLoad,
             o_lb          => s_MEMWB_o_lb,        
             o_lh          => s_MEMWB_o_lh,        
             o_MemtoReg    => s_MEMWB_o_MemtoReg,  
             o_RegWr       => s_MEMWB_o_RegWr,     
             o_RegWrAddr   => s_MEMWB_o_RegWrAddr, 
             o_Halt        => s_MEMWB_o_Halt,      
             o_DMemAddr    => s_MEMWB_o_DMemAddr,  
             o_DMemOut     => s_MEMWB_o_DMemOut,   
             o_jal         => s_MEMWB_o_jal,       
             o_PCPlus4     => s_MEMWB_o_PCPlus4);

  P_CLK: process
  begin
    CLK <= '0';
    wait for gCLK_HPER;
    CLK <= '1';
    wait for gCLK_HPER;
  end process;

  P_TB: process
  begin

    wait for gCLK_HPER/2;
    RST <= '1';
    wait for gCLK_HPER/2;
    RST <= '0';
    wait for gCLK_HPER;

    -- Testbench Model MIPS Program:
        -- addiu $1, $0, 1
        -- bne $1, $0, elsewhere:
        -- addi $1, $1, 1
        -- elsewhere:
        -- halt

    -- Cycle 1: -----------------------------------
    --s_PC_i_stall            <= '0';
    s_PC_i_Data             <= x"00400000";
        -- addiu is in fetch
    s_IFID_i_flush          <= '0';
    s_IFID_i_Instr          <= x"24010001";
    s_IFID_i_PCPlus4        <= x"00400004";
    s_IFID_i_stall          <= '0';
    wait for cCLK_PER;

    -- Cycle 2: -----------------------------------
    --s_PC_i_stall            <= '0';
    s_PC_i_Data             <= x"00400004";
        -- bne is in fetch
    s_IFID_i_flush          <= '0';
    s_IFID_i_Instr          <= x"14200001";
    s_IFID_i_PCPlus4        <= x"00400008";
    s_IFID_i_stall          <= '0';
        -- addiu is in decode
    s_IDEX_i_stall          <= '0';
    s_IDEX_i_RegRead1       <= x"00000000";
    s_IDEX_i_RegRead2       <= x"00000000";
    s_IDEX_i_Immediate      <= x"00000001";
    s_IDEX_i_ALUControl     <= "0100";
    s_IDEX_i_ALUSrc         <= '1';
    s_IDEX_i_OvflDet        <= '0';
    s_IDEX_i_ShiftVar       <= '0';
    s_IDEX_i_Shift          <= '0';
    s_IDEX_i_SignedLoad     <= '0';
    s_IDEX_i_lb             <= '0';
    s_IDEX_i_lh             <= '0';
    s_IDEX_i_DMemWr         <= '0';
    s_IDEX_i_MemtoReg       <= '0';
    s_IDEX_i_RegWr          <= '1';
    s_IDEX_i_RegWrAddr      <= "00001";
    s_IDEX_i_Halt           <= '0';
    s_IDEX_i_jal            <= '0';
    s_IDEX_i_PCPlus4        <= s_IFID_o_PCPlus4;
    s_IDEX_i_ExtenderOut    <= x"00000001";  -- i think this is the same as i_Immediate, oops. should fix that at some point. or we can leave it lol
    s_IDEX_i_Instr          <= s_IFID_o_Instr;
    wait for cCLK_PER;

    -- Cycle 3: data dependency hazard is detected here, stall
    --s_PC_i_stall            <= '0';
    s_PC_i_Data             <= x"00400008";
        -- addi is in fetch   
    s_IFID_i_flush          <= '0';
    s_IFID_i_Instr          <= x"20210001";
    s_IFID_i_PCPlus4        <= x"0040000C";
    s_IFID_i_stall          <= '1';
        -- bne is in decode   
    s_IDEX_i_stall          <= '1';
    s_IDEX_i_RegRead1       <= x"00000000";
    s_IDEX_i_RegRead2       <= x"00000001";
    s_IDEX_i_Immediate      <= x"00000001";
    s_IDEX_i_ALUControl     <= "0100";
    s_IDEX_i_ALUSrc         <= '1';
    s_IDEX_i_OvflDet        <= '1';
    s_IDEX_i_ShiftVar       <= '0';
    s_IDEX_i_Shift          <= '0';
    s_IDEX_i_SignedLoad     <= '0';
    s_IDEX_i_lb             <= '0';
    s_IDEX_i_lh             <= '0';
    s_IDEX_i_DMemWr         <= '0';
    s_IDEX_i_MemtoReg       <= '0';
    s_IDEX_i_RegWr          <= '0';
    s_IDEX_i_RegWrAddr      <= "00000";
    s_IDEX_i_Halt           <= '0';
    s_IDEX_i_jal            <= '0';
    s_IDEX_i_PCPlus4        <= s_IFID_o_PCPlus4;
    s_IDEX_i_ExtenderOut    <= x"00000001";
    s_IDEX_i_Instr          <= s_IFID_o_Instr;
        -- addiu is in execute
    s_EXMEM_i_SignedLoad    <= s_IDEX_o_SignedLoad;
    s_EXMEM_i_lb            <= s_IDEX_o_lb;
    s_EXMEM_i_lh            <= s_IDEX_o_lh;
    s_EXMEM_i_DMemWr        <= s_IDEX_o_DMemWr;
    s_EXMEM_i_MemtoReg      <= s_IDEX_o_MemtoReg;
    s_EXMEM_i_RegWr         <= s_IDEX_o_RegWr;
    s_EXMEM_i_RegWrAddr     <= s_IDEX_o_RegWrAddr;
    s_EXMEM_i_Halt          <= s_IDEX_o_Halt;
    s_EXMEM_i_ALUOut        <= x"00000000";
    s_EXMEM_i_ALUInputB     <= x"00000000";
    s_EXMEM_i_jal           <= s_IDEX_o_jal;
    s_EXMEM_i_PCPlus4       <= s_IDEX_o_PCPlus4;
    wait for cCLK_PER;

    -- Cycle 4: data dependency hazard is detected here, stall
    s_PC_i_w_en            <= '0';
    s_PC_i_Data             <= x"00400008";
        -- addi is in fetch again
    s_IFID_i_flush          <= '0';
    s_IFID_i_Instr          <= x"20210001";
    s_IFID_i_PCPlus4        <= x"0040000C";
    s_IFID_i_stall          <= '1';
        -- bne is in decode again
    s_IDEX_i_stall          <= '1';
    s_IDEX_i_RegRead1       <= x"00000000";
    s_IDEX_i_RegRead2       <= x"00000001";
    s_IDEX_i_Immediate      <= x"00000001";
    s_IDEX_i_ALUControl     <= "0100";
    s_IDEX_i_ALUSrc         <= '1';
    s_IDEX_i_OvflDet        <= '1';
    s_IDEX_i_ShiftVar       <= '0';
    s_IDEX_i_Shift          <= '0';
    s_IDEX_i_SignedLoad     <= '0';
    s_IDEX_i_lb             <= '0';
    s_IDEX_i_lh             <= '0';
    s_IDEX_i_DMemWr         <= '0';
    s_IDEX_i_MemtoReg       <= '0';
    s_IDEX_i_RegWr          <= '0';
    s_IDEX_i_RegWrAddr      <= "00000";
    s_IDEX_i_Halt           <= '0';
    s_IDEX_i_jal            <= '0';
    s_IDEX_i_PCPlus4        <= s_IFID_o_PCPlus4;
    s_IDEX_i_ExtenderOut    <= x"00000001";
    s_IDEX_i_Instr          <= s_IFID_o_Instr;
        -- bubble is in execute
    s_EXMEM_i_SignedLoad    <= s_IDEX_o_SignedLoad;
    s_EXMEM_i_lb            <= s_IDEX_o_lb;
    s_EXMEM_i_lh            <= s_IDEX_o_lh;
    s_EXMEM_i_DMemWr        <= s_IDEX_o_DMemWr;
    s_EXMEM_i_MemtoReg      <= s_IDEX_o_MemtoReg;
    s_EXMEM_i_RegWr         <= s_IDEX_o_RegWr;
    s_EXMEM_i_RegWrAddr     <= s_IDEX_o_RegWrAddr;
    s_EXMEM_i_Halt          <= s_IDEX_o_Halt;
    s_EXMEM_i_ALUOut        <= x"00000000";
    s_EXMEM_i_ALUInputB     <= x"00000000";
    s_EXMEM_i_jal           <= s_IDEX_o_jal;
    s_EXMEM_i_PCPlus4       <= s_IDEX_o_PCPlus4;
        -- addiu is in memory
    s_MEMWB_i_SignedLoad    <= s_EXMEM_o_SignedLoad;  
    s_MEMWB_i_lb            <= s_EXMEM_o_lb;          
    s_MEMWB_i_lh            <= s_EXMEM_o_lh;          
    s_MEMWB_i_MemtoReg      <= s_EXMEM_o_MemtoReg;
    s_MEMWB_i_RegWr         <= s_EXMEM_o_RegWr;
    s_MEMWB_i_RegWrAddr     <= s_EXMEM_o_RegWrAddr;
    s_MEMWB_i_Halt          <= s_EXMEM_o_Halt;
    s_MEMWB_i_DMemAddr      <= s_EXMEM_o_ALUOut;
    s_MEMWB_i_DMemOut       <= x"00000000";
    s_MEMWB_i_jal           <= s_EXMEM_o_jal;
    s_MEMWB_i_PCPlus4       <= s_EXMEM_o_PCPlus4;
    wait for cCLK_PER;
      
    -- Cycle 5: branch false prediction hazard is detected here, flush
    s_PC_i_w_en            <= '0';
    s_PC_i_Data             <= x"00400008";
        -- addi is in fetch again
    s_IFID_i_flush          <= '1';
    s_IFID_i_Instr          <= x"20210001";
    s_IFID_i_PCPlus4        <= x"0040000C";
    s_IFID_i_stall          <= '0';
        -- bne is in decode again
    s_IDEX_i_stall          <= '0';
    s_IDEX_i_RegRead1       <= x"00000000";
    s_IDEX_i_RegRead2       <= x"00000001";
    s_IDEX_i_Immediate      <= x"00000001";
    s_IDEX_i_ALUControl     <= "0100";
    s_IDEX_i_ALUSrc         <= '1';
    s_IDEX_i_OvflDet        <= '1';
    s_IDEX_i_ShiftVar       <= '0';
    s_IDEX_i_Shift          <= '0';
    s_IDEX_i_SignedLoad     <= '0';
    s_IDEX_i_lb             <= '0';
    s_IDEX_i_lh             <= '0';
    s_IDEX_i_DMemWr         <= '0';
    s_IDEX_i_MemtoReg       <= '0';
    s_IDEX_i_RegWr          <= '0';
    s_IDEX_i_RegWrAddr      <= "00000";
    s_IDEX_i_Halt           <= '0';
    s_IDEX_i_jal            <= '0';
    s_IDEX_i_PCPlus4        <= s_IFID_o_PCPlus4;
    s_IDEX_i_ExtenderOut    <= x"00000001";
    s_IDEX_i_Instr          <= s_IFID_o_Instr;
        -- bubble is in execute
    s_EXMEM_i_SignedLoad    <= s_IDEX_o_SignedLoad;
    s_EXMEM_i_lb            <= s_IDEX_o_lb;
    s_EXMEM_i_lh            <= s_IDEX_o_lh;
    s_EXMEM_i_DMemWr        <= s_IDEX_o_DMemWr;
    s_EXMEM_i_MemtoReg      <= s_IDEX_o_MemtoReg;
    s_EXMEM_i_RegWr         <= s_IDEX_o_RegWr;
    s_EXMEM_i_RegWrAddr     <= s_IDEX_o_RegWrAddr;
    s_EXMEM_i_Halt          <= s_IDEX_o_Halt;
    s_EXMEM_i_ALUOut        <= x"00000000";
    s_EXMEM_i_ALUInputB     <= x"00000000";
    s_EXMEM_i_jal           <= s_IDEX_o_jal;
    s_EXMEM_i_PCPlus4       <= s_IDEX_o_PCPlus4;
        -- bubble is in memory
    s_MEMWB_i_SignedLoad    <= s_EXMEM_o_SignedLoad; 
    s_MEMWB_i_lb            <= s_EXMEM_o_lb;         
    s_MEMWB_i_lh            <= s_EXMEM_o_lh;         
    s_MEMWB_i_MemtoReg      <= s_EXMEM_o_MemtoReg;
    s_MEMWB_i_RegWr         <= s_EXMEM_o_RegWr;
    s_MEMWB_i_RegWrAddr     <= s_EXMEM_o_RegWrAddr;
    s_MEMWB_i_Halt          <= s_EXMEM_o_Halt;
    s_MEMWB_i_DMemAddr      <= s_EXMEM_o_ALUOut;
    s_MEMWB_i_DMemOut       <= x"00000000";
    s_MEMWB_i_jal           <= s_EXMEM_o_jal;
    s_MEMWB_i_PCPlus4       <= s_EXMEM_o_PCPlus4;
        -- addiu is in writeback
    wait for cCLK_PER;

    -- Cycle 6: PC fetches correct instruction, IFID outputs all zeroes (nop) 
    s_PC_i_w_en            <= '1';
    s_PC_i_Data             <= x"0040000C";
        -- halt is in fetch
    s_IFID_i_flush          <= '0';
    s_IFID_i_Instr          <= x"00000000";
    s_IFID_i_PCPlus4        <= x"00400010";
    s_IFID_i_stall          <= '0';
        -- NOP is in decode
    s_IDEX_i_stall          <= '0';
    s_IDEX_i_RegRead1       <= x"00000000";
    s_IDEX_i_RegRead2       <= x"00000001";
    s_IDEX_i_Immediate      <= x"00000001";
    s_IDEX_i_ALUControl     <= "0100";
    s_IDEX_i_ALUSrc         <= '1';
    s_IDEX_i_OvflDet        <= '1';
    s_IDEX_i_ShiftVar       <= '0';
    s_IDEX_i_Shift          <= '0';
    s_IDEX_i_SignedLoad     <= '0';
    s_IDEX_i_lb             <= '0';
    s_IDEX_i_lh             <= '0';
    s_IDEX_i_DMemWr         <= '0';
    s_IDEX_i_MemtoReg       <= '0';
    s_IDEX_i_RegWr          <= '0';
    s_IDEX_i_RegWrAddr      <= "00000";
    s_IDEX_i_Halt           <= '0';
    s_IDEX_i_jal            <= '0';
    s_IDEX_i_PCPlus4        <= s_IFID_o_PCPlus4;
    s_IDEX_i_ExtenderOut    <= x"00000001";
    s_IDEX_i_Instr          <= s_IFID_o_Instr; 
        -- bne is in execute
    s_EXMEM_i_SignedLoad    <= s_IDEX_o_SignedLoad;
    s_EXMEM_i_lb            <= s_IDEX_o_lb;
    s_EXMEM_i_lh            <= s_IDEX_o_lh;
    s_EXMEM_i_DMemWr        <= s_IDEX_o_DMemWr;
    s_EXMEM_i_MemtoReg      <= s_IDEX_o_MemtoReg;
    s_EXMEM_i_RegWr         <= s_IDEX_o_RegWr;
    s_EXMEM_i_RegWrAddr     <= s_IDEX_o_RegWrAddr;
    s_EXMEM_i_Halt          <= s_IDEX_o_Halt;
    s_EXMEM_i_ALUOut        <= x"00000000";
    s_EXMEM_i_ALUInputB     <= x"00000000";
    s_EXMEM_i_jal           <= s_IDEX_o_jal;
    s_EXMEM_i_PCPlus4       <= s_IDEX_o_PCPlus4;
        -- bubble is in memory
    s_MEMWB_i_SignedLoad    <= s_EXMEM_o_SignedLoad; 
    s_MEMWB_i_lb            <= s_EXMEM_o_lb;         
    s_MEMWB_i_lh            <= s_EXMEM_o_lh;         
    s_MEMWB_i_MemtoReg      <= s_EXMEM_o_MemtoReg;
    s_MEMWB_i_RegWr         <= s_EXMEM_o_RegWr;
    s_MEMWB_i_RegWrAddr     <= s_EXMEM_o_RegWrAddr;
    s_MEMWB_i_Halt          <= s_EXMEM_o_Halt;
    s_MEMWB_i_DMemAddr      <= s_EXMEM_o_ALUOut;
    s_MEMWB_i_DMemOut       <= x"00000000";
    s_MEMWB_i_jal           <= s_EXMEM_o_jal;
    s_MEMWB_i_PCPlus4       <= s_EXMEM_o_PCPlus4;
        -- bubble is in writeback
    wait for cCLK_PER;

    -- Cycle 7: ----------------------------------------------------
            -- halt is in decode 
        s_IDEX_i_stall          <= '0';
        s_IDEX_i_RegRead1       <= x"00000000";
        s_IDEX_i_RegRead2       <= x"00000000";
        s_IDEX_i_Immediate      <= x"00000000";
        s_IDEX_i_ALUControl     <= "1111";
        s_IDEX_i_ALUSrc         <= '0';
        s_IDEX_i_OvflDet        <= '0';
        s_IDEX_i_ShiftVar       <= '0';
        s_IDEX_i_Shift          <= '0';
        s_IDEX_i_SignedLoad     <= '0';
        s_IDEX_i_lb             <= '0';
        s_IDEX_i_lh             <= '0';
        s_IDEX_i_DMemWr         <= '0';
        s_IDEX_i_MemtoReg       <= '0';
        s_IDEX_i_RegWr          <= '0';
        s_IDEX_i_RegWrAddr      <= "00000";
        s_IDEX_i_Halt           <= '1';
        s_IDEX_i_jal            <= '0';
        s_IDEX_i_PCPlus4        <= s_IFID_o_PCPlus4;
        s_IDEX_i_ExtenderOut    <= x"00000000";
        s_IDEX_i_Instr          <= s_IFID_o_Instr; 
            -- NOP is in execute
        s_EXMEM_i_SignedLoad    <= s_IDEX_o_SignedLoad;
        s_EXMEM_i_lb            <= s_IDEX_o_lb;
        s_EXMEM_i_lh            <= s_IDEX_o_lh;
        s_EXMEM_i_DMemWr        <= s_IDEX_o_DMemWr;
        s_EXMEM_i_MemtoReg      <= s_IDEX_o_MemtoReg;
        s_EXMEM_i_RegWr         <= s_IDEX_o_RegWr;
        s_EXMEM_i_RegWrAddr     <= s_IDEX_o_RegWrAddr;
        s_EXMEM_i_Halt          <= s_IDEX_o_Halt;
        s_EXMEM_i_ALUOut        <= x"00000000";
        s_EXMEM_i_ALUInputB     <= x"00000000";
        s_EXMEM_i_jal           <= s_IDEX_o_jal;
        s_EXMEM_i_PCPlus4       <= s_IDEX_o_PCPlus4;
            -- bne is in memory
        s_MEMWB_i_SignedLoad    <= s_EXMEM_o_SignedLoad; 
        s_MEMWB_i_lb            <= s_EXMEM_o_lb;         
        s_MEMWB_i_lh            <= s_EXMEM_o_lh;         
        s_MEMWB_i_MemtoReg      <= s_EXMEM_o_MemtoReg;
        s_MEMWB_i_RegWr         <= s_EXMEM_o_RegWr;
        s_MEMWB_i_RegWrAddr     <= s_EXMEM_o_RegWrAddr;
        s_MEMWB_i_Halt          <= s_EXMEM_o_Halt;
        s_MEMWB_i_DMemAddr      <= s_EXMEM_o_ALUOut;
        s_MEMWB_i_DMemOut       <= x"00000000";
        s_MEMWB_i_jal           <= s_EXMEM_o_jal;
        s_MEMWB_i_PCPlus4       <= s_EXMEM_o_PCPlus4;
            -- bubble is in writeback
        wait for cCLK_PER;

    -- Cycle 8: ----------------------------------------------------
            -- halt is in execute
        s_EXMEM_i_SignedLoad    <= s_IDEX_o_SignedLoad;
        s_EXMEM_i_lb            <= s_IDEX_o_lb;
        s_EXMEM_i_lh            <= s_IDEX_o_lh;
        s_EXMEM_i_DMemWr        <= s_IDEX_o_DMemWr;
        s_EXMEM_i_MemtoReg      <= s_IDEX_o_MemtoReg;
        s_EXMEM_i_RegWr         <= s_IDEX_o_RegWr;
        s_EXMEM_i_RegWrAddr     <= s_IDEX_o_RegWrAddr;
        s_EXMEM_i_Halt          <= s_IDEX_o_Halt;
        s_EXMEM_i_ALUOut        <= x"00000000";
        s_EXMEM_i_ALUInputB     <= x"00000000";
        s_EXMEM_i_jal           <= s_IDEX_o_jal;
        s_EXMEM_i_PCPlus4       <= s_IDEX_o_PCPlus4;
            -- NOP is in memory
        s_MEMWB_i_SignedLoad    <= s_EXMEM_o_SignedLoad; 
        s_MEMWB_i_lb            <= s_EXMEM_o_lb;         
        s_MEMWB_i_lh            <= s_EXMEM_o_lh;         
        s_MEMWB_i_MemtoReg      <= s_EXMEM_o_MemtoReg;
        s_MEMWB_i_RegWr         <= s_EXMEM_o_RegWr;
        s_MEMWB_i_RegWrAddr     <= s_EXMEM_o_RegWrAddr;
        s_MEMWB_i_Halt          <= s_EXMEM_o_Halt;
        s_MEMWB_i_DMemAddr      <= s_EXMEM_o_ALUOut;
        s_MEMWB_i_DMemOut       <= x"00000000";
        s_MEMWB_i_jal           <= s_EXMEM_o_jal;
        s_MEMWB_i_PCPlus4       <= s_EXMEM_o_PCPlus4;
            -- bne is in writeback
        wait for cCLK_PER;

    -- Cycle 9: ----------------------------------------------------
            -- halt is in memory
        s_MEMWB_i_SignedLoad    <= s_EXMEM_o_SignedLoad; 
        s_MEMWB_i_lb            <= s_EXMEM_o_lb;         
        s_MEMWB_i_lh            <= s_EXMEM_o_lh;         
        s_MEMWB_i_MemtoReg      <= s_EXMEM_o_MemtoReg;
        s_MEMWB_i_RegWr         <= s_EXMEM_o_RegWr;
        s_MEMWB_i_RegWrAddr     <= s_EXMEM_o_RegWrAddr;
        s_MEMWB_i_Halt          <= s_EXMEM_o_Halt;
        s_MEMWB_i_DMemAddr      <= s_EXMEM_o_ALUOut;
        s_MEMWB_i_DMemOut       <= x"00000000";
        s_MEMWB_i_jal           <= s_EXMEM_o_jal;
        s_MEMWB_i_PCPlus4       <= s_EXMEM_o_PCPlus4;
            -- NOP is in writeback
        wait for cCLK_PER;

    -- Cycle 10: ---------------------------------------------------
        -- halt is in writeback 
        wait for cCLK_PER;

    wait;
  end process;

end behavior;
