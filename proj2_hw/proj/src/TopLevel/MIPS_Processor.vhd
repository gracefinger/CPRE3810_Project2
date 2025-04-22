-------------------------------------------------------------------------
-- Henry Duwe
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- MIPS_Processor.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a skeleton of a MIPS_Processor  
-- implementation.

-- 01/29/2019 by H3::Design created.
-------------------------------------------------------------------------


library IEEE;
use IEEE.std_logic_1164.all;

library work;
use work.MIPS_types.all;

entity MIPS_Processor is
  generic(N : integer := DATA_WIDTH);
  port(iCLK            : in std_logic;
       iRST            : in std_logic;
       iInstLd         : in std_logic;
       iInstAddr       : in std_logic_vector(N-1 downto 0);
       iInstExt        : in std_logic_vector(N-1 downto 0);
       oALUOut         : out std_logic_vector(N-1 downto 0)); -- Hook this up to the output of the ALU. It is important for synthesis that you have this output that can effectively be impacted by all other components so they are not optimized away.

end  MIPS_Processor;


architecture structure of MIPS_Processor is

  -- Required data memory signals
  signal s_DMemWr       : std_logic;                          -- use this signal as the final active high data memory write enable signal
  signal s_DMemAddr     : std_logic_vector(N-1 downto 0);     -- use this signal as the final data memory address input
  signal s_DMemData     : std_logic_vector(N-1 downto 0);     -- use this signal as the final data memory data input
  signal s_DMemOut      : std_logic_vector(N-1 downto 0);     -- use this signal as the data memory output
    
  -- Required register file signals     
  signal s_RegWr        : std_logic;                          -- use this signal as the final active high write enable input to the register file
  signal s_RegWrAddr    : std_logic_vector(4 downto 0);       -- use this signal as the final destination register address input
  signal s_RegWrData    : std_logic_vector(N-1 downto 0);     -- use this signal as the final data memory data input
    
  -- Required instruction memory signals    
  signal s_IMemAddr     : std_logic_vector(N-1 downto 0);     -- Do not assign this signal, assign to s_NextInstAddr instead
  signal s_NextInstAddr : std_logic_vector(N-1 downto 0);     -- use this signal as your intended final instruction memory address input.
  signal s_Inst         : std_logic_vector(N-1 downto 0);     -- use this signal as the instruction signal 
    
  -- Required halt signal -- for simulation    
  signal s_Halt         : std_logic;                          -- this signal indicates to the simulation that intended program execution has completed. (Opcode: 01 0100)

  -- Required overflow signal -- for overflow exception detection
  signal s_Ovfl         : std_logic;                          -- this signal indicates an overflow exception would have been initiated

  -- Additional Control signals
  signal s_ALUControl     : std_logic_vector(3 downto 0);
  signal s_ALUSrc         : std_logic;
  signal s_MemtoReg       : std_logic; 
  signal s_DMemRead       : std_logic; 
  signal s_RegDst         : std_logic; 
  signal s_ControlRegWr   : std_logic;
  signal s_Overflow       : std_logic;     
  signal s_ExtImm         : std_logic; 
  signal s_JumpAndLink    : std_logic; 
  signal s_Jump           : std_logic; 
  signal s_JumpReg        : std_logic; 
  signal s_Beq            : std_logic; 
  signal s_Bne            : std_logic;
  signal s_Shift          : std_logic; 
  signal s_ShiftVar       : std_logic; 
  signal s_Signed         : std_logic;
  signal s_lb             : std_logic;
  signal s_lh             : std_logic;
  signal s_ControlHalt       : std_logic;

  -- Fetch stage
  signal s_PCplus4        : std_logic_vector(31 downto 0);
  signal s_PCAdderCOut    : std_logic_vector(31 downto 0);
  signal s_PCMux          : std_logic := '0';

  signal s_MuxedPC        : std_logic_vector(31 downto 0);

  -- lb and lh signals
  signal s_lb_out         : std_logic_vector(31 downto 0);
  signal s_lh_out         : std_logic_vector(31 downto 0);
  signal s_lb_mux_out     : std_logic_vector(31 downto 0);
  signal s_lh_mux_out     : std_logic_vector(31 downto 0);

  -- Fetch out
  signal s_NextPC       : std_logic_vector(31 downto 0);
  signal s_PC4Const     : std_logic_vector(31 downto 0);

  --Decode
  signal s_DecodeRegWrAddr : std_logic_vector(4 downto 0);

  -- Register File out
  signal s_RegRead1        : std_logic_vector(31 downto 0);
  signal s_RegRead2        : std_logic_vector(31 downto 0); -- DMemData

  -- Extender out
  signal s_ExtenderOut    : std_logic_vector(31 downto 0);

  -- ALU out
  signal s_ALUOut         : std_logic_vector(31 downto 0); -- DMemAddr
  -- unused but leave for now:
  signal s_ALUBranch      : std_logic;

  -- Equal Detection Out
  signal s_Zero           : std_logic;

  -- Mux outputs
  signal s_Mux1Out        : std_logic_vector(4 downto 0);
  signal s_Mux4Out        : std_logic_vector(31 downto 0);
  signal s_Mux5Out        : std_logic_vector(31 downto 0);
  signal s_Mux6Out        : std_logic_vector(4 downto 0);
  signal s_Mux7Out        : std_logic_vector(31 downto 0);

  -- ALU Signal Decoder outputs
  signal s_o_AND          : std_logic;
  signal s_o_OR           : std_logic;
  signal s_o_NOR          : std_logic;
  signal s_o_XOR          : std_logic;
  signal s_o_Add          : std_logic;
  signal s_o_Sub          : std_logic;
  signal s_o_sll          : std_logic;
  signal s_o_srl          : std_logic;
  signal s_o_sra          : std_logic;
  signal s_o_slt          : std_logic;
  signal s_o_beq          : std_logic;
  signal s_o_bne          : std_logic;
  signal s_o_lui          : std_logic;
  signal s_o_default      : std_logic;

  -- IF/ID outputs
  signal s_IF_ID_PCPlus4  : std_logic_vector(31 downto 0);
  signal s_IF_ID_Instr    : std_logic_vector(31 downto 0);

  -- ID/EX outputs
  signal s_ID_EX_RegRead1    : std_logic_vector(31 downto 0);
  signal s_ID_EX_RegRead2    : std_logic_vector(31 downto 0);
  signal s_ID_EX_Immediate   : std_logic_vector(31 downto 0);
  signal s_ID_EX_ALUControl  : std_logic_vector(3 downto 0);
  signal s_ID_EX_ALUSrc      : std_logic;
  signal s_ID_EX_OvflDet     : std_logic;
  signal s_ID_EX_ShiftVar    : std_logic;
  signal s_ID_EX_Shift       : std_logic;
  signal s_ID_EX_SignedLoad  : std_logic;
  signal s_ID_EX_lb          : std_logic;
  signal s_ID_EX_lh          : std_logic;
  signal s_ID_EX_DMemWr      : std_logic;
  signal s_ID_EX_MemtoReg    : std_logic;
  signal s_ID_EX_RegWr       : std_logic;
  signal s_ID_EX_RegWrAddr   : std_logic_vector(4 downto 0);
  --signal s_ID_EX_RegWrData   : std_logic_vector(31 downto 0);
  signal s_ID_EX_Halt        : std_logic;
  signal s_ID_EX_jal         : std_logic;
  signal s_ID_EX_PCPlus4     : std_logic_vector(31 downto 0);
  signal s_ID_EX_ExtenderOut : std_logic_vector(31 downto 0);
  signal s_ID_EX_Instr       : std_logic_vector(31 downto 0);

  -- EX/MEM outputs
  signal s_EX_MEM_DMemWr     : std_logic;
  signal s_EX_MEM_MemtoReg   : std_logic;
  signal s_EX_MEM_RegWr      : std_logic;
  signal s_EX_MEM_RegWrAddr  : std_logic_vector(4 downto 0);
  --signal s_EX_MEM_RegWrData  : std_logic_vector(31 downto 0);
  signal s_EX_MEM_SignedLoad : std_logic;
  signal s_EX_MEM_lb         : std_logic;
  signal s_EX_MEM_lh         : std_logic;
  signal s_EX_MEM_Halt       : std_logic;  
  signal s_EX_MEM_ALUOut     : std_logic_vector(31 downto 0);
  signal s_EX_MEM_ALUInputB  : std_logic_vector(31 downto 0);
  signal s_EX_MEM_jal        : std_logic;
  signal s_EX_MEM_PCPlus4    : std_logic_vector(31 downto 0);

  -- MEM/WB outputs
  signal s_MEM_WB_MemtoReg   : std_logic;
  signal s_MEM_WB_RegWr      : std_logic;
  signal s_MEM_WB_RegWrAddr  : std_logic_vector(4 downto 0);
  --signal s_MEM_WB_RegWrData  : std_logic_vector(31 downto 0);
  signal s_MEM_WB_SignedLoad : std_logic;
  signal s_MEM_WB_lb         : std_logic;
  signal s_MEM_WB_lh         : std_logic;
  signal s_MEM_WB_Halt       : std_logic; 
  signal s_MEM_WB_DMemAddr   : std_logic_vector(31 downto 0);
  signal s_MEM_WB_DMemOut    : std_logic_vector(31 downto 0);
  signal s_MEM_WB_jal        : std_logic;
  signal s_MEM_WB_PCPlus4    : std_logic_vector(31 downto 0);

  -- lb and lh mux signals
  signal s_lbMux_d0    : std_logic_vector(31 downto 0);
  signal s_lbMux_d1    : std_logic_vector(31 downto 0);
  signal s_lbMux_d2    : std_logic_vector(31 downto 0);
  signal s_lbMux_d3    : std_logic_vector(31 downto 0);
  signal s_lbMux_d4    : std_logic_vector(31 downto 0);
  signal s_lbMux_d5    : std_logic_vector(31 downto 0);
  signal s_lbMux_d6    : std_logic_vector(31 downto 0);
  signal s_lbMux_d7    : std_logic_vector(31 downto 0);
  signal s_lbMux_sel   : std_logic_vector(2 downto 0);

  signal s_lhMux_d0    : std_logic_vector(31 downto 0);
  signal s_lhMux_d1    : std_logic_vector(31 downto 0);
  signal s_lhMux_d2    : std_logic_vector(31 downto 0);
  signal s_lhMux_d3    : std_logic_vector(31 downto 0);
  signal s_lhMux_sel   : std_logic_vector(1 downto 0);

  --output signals for hazard detection
  signal s_IF_ID_stall    : std_logic;
  signal s_ID_EX_stall    : std_logic;
  signal s_EX_MEM_stall   : std_logic;
  signal s_MEM_WB_stall   : std_logic;
  signal s_PC_stall       : std_logic;
  signal s_IF_ID_flush    : std_logic;
  signal s_ID_EX_flush    : std_logic;
  signal s_EX_MEM_flush   : std_logic;
  signal s_MEM_WB_flush   : std_logic;

  signal s_DecodeDMemWr : std_logic;
  signal s_fetchBranch : std_logic; --signal out of fetch that tells HDU whether or not instruction in ID is branching
  signal s_lw_stall     : std_logic; --dummy signal for now TODO 

  component mem is
    generic(ADDR_WIDTH : integer;
            DATA_WIDTH : integer);
    port(clk          : in std_logic;
         addr         : in std_logic_vector((ADDR_WIDTH-1) downto 0);
         data         : in std_logic_vector((DATA_WIDTH-1) downto 0);
         we           : in std_logic := '1';
         q            : out std_logic_vector((DATA_WIDTH -1) downto 0));
    end component;

  component PC is
      port(i_w_en        : in std_logic;                      
           i_reset       : in std_logic;                      
           i_clock       : in std_logic;                      
           i_Data        : in std_logic_vector(31 downto 0);  
           o_out         : out std_logic_vector(31 downto 0));
  end component;

  component controlUnit is
    port(i_opcode       : in std_logic_vector(5 downto 0);
         i_funct        : in std_logic_vector(5 downto 0);
         o_ALUControl   : out std_logic_vector(3 downto 0);
         o_ALUSrc       : out std_logic;
         o_MemtoReg     : out std_logic;
         o_DMemWr       : out std_logic;
         o_DMemRead     : out std_logic;
         o_RegWr        : out std_logic;
         o_RegDst       : out std_logic;
         o_Overflow     : out std_logic;
         o_ExtImm       : out std_logic;
         o_JumpAndLink  : out std_logic;
         o_Jump         : out std_logic;
         o_JumpReg      : out std_logic;
         o_Halt         : out std_logic;
         o_Beq          : out std_logic;
         o_Bne          : out std_logic;
         o_ShiftVar     : out std_logic;
         o_Shift        : out std_logic;
         o_Signed       : out std_logic;
         o_lb           : out std_logic;
         o_lh           : out std_logic);
  end component;

  component fetch is
    port(i_PCplus4   : in std_logic_vector(31 downto 0);
         i_j         : in std_logic;
         i_jal       : in std_logic;
         i_jr        : in std_logic;
         i_rs        : in std_logic_vector(31 downto 0);
         i_Zero      : in std_logic;
         i_beq       : in std_logic;
         i_bne       : in std_logic;
         i_instr     : in std_logic_vector(31 downto 0);
         i_ext_imm   : in std_logic_vector(31 downto 0);
         o_branch    : out std_logic;
         o_PCMux     : out std_logic;
         o_nextPC    : out std_logic_vector(31 downto 0);
         o_PCplus4   : out std_logic_vector(31 downto 0));
  end component;

  component ALU is
    port(i_inputA      : in std_logic_vector(31 downto 0);
         i_inputB      : in std_logic_vector(31 downto 0);
         i_and         : in std_logic; 
         i_or          : in std_logic; 
         i_nor         : in std_logic; 
         i_xor         : in std_logic; 
         i_add         : in std_logic; 
         i_sub         : in std_logic; 
         i_sll         : in std_logic; 
         i_srl         : in std_logic; 
         i_sra         : in std_logic; 
         i_slt         : in std_logic; 
         i_beq         : in std_logic; 
         i_bne         : in std_logic; 
         i_lui         : in std_logic; 
         i_default     : in std_logic; 
         i_overflow    : in std_logic;
         i_shamt       : in std_logic_vector(4 downto 0);
         o_overflowOut : out std_logic;
         o_branchFlag      : out std_logic;
         o_output      : out std_logic_vector(31 downto 0));
  end component;

  component signExtender_N is
    port(imm      : in std_logic_vector(15 downto 0);
         ctrl     : in std_logic;
         ext_imm  : out std_logic_vector(31 downto 0));
  end component;

  component regFile is
    port(i_data : in std_logic_vector(31 downto 0);
         rd     : in std_logic_vector(4 downto 0);
         rs     : in std_logic_vector(4 downto 0);
         rt     : in std_logic_vector(4 downto 0);
         w_en   : in std_logic;
         RST    : in std_logic;
         CLK    : in std_logic;
         out_1  : out std_logic_vector(31 downto 0);
         out_2  : out std_logic_vector(31 downto 0));
  end component;

  component mux2t1_N is
    generic(N : integer := 32); 
    port(i_S          : in std_logic;
         i_D0         : in std_logic_vector(N-1 downto 0);
         i_D1         : in std_logic_vector(N-1 downto 0);
         o_O          : out std_logic_vector(N-1 downto 0));
  end component;

  component mux8t1_32 is
    port(i_D0     : in std_logic_vector(31 downto 0);
         i_D1     : in std_logic_vector(31 downto 0);
         i_D2     : in std_logic_vector(31 downto 0);
         i_D3     : in std_logic_vector(31 downto 0);
         i_D4     : in std_logic_vector(31 downto 0);
         i_D5     : in std_logic_vector(31 downto 0);
         i_D6     : in std_logic_vector(31 downto 0);
         i_D7     : in std_logic_vector(31 downto 0);
         i_S      : in std_logic_vector(2 downto 0);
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

  component ALUSignalDecoder is
    port(i_ALUControl  : in std_logic_vector(3 downto 0);
         o_AND         : out std_logic;
         o_OR          : out std_logic;
         o_NOR         : out std_logic;
         o_XOR         : out std_logic;
         o_Add         : out std_logic;
         o_Sub         : out std_logic;
         o_sll         : out std_logic;
         o_srl         : out std_logic;
         o_sra         : out std_logic;
         o_slt         : out std_logic;
         o_beq         : out std_logic;
         o_bne         : out std_logic;
         o_lui         : out std_logic;
         o_lb          : out std_logic;
         o_lh          : out std_logic;
         o_default     : out std_logic);
  end component;

  component addSubUnit is 
    port(i_inputA   : in std_logic_vector(31 downto 0);
         i_inputB   : in std_logic_vector(31 downto 0);
         i_S        : in std_logic; --0 for add, 1 for sub
         o_output   : out std_logic_vector(31 downto 0);
         o_overflow : out std_logic_vector(31 downto 0));
  end component;

  -- PIPELINE REGISTERS
  component IF_ID_reg is 
    port(i_w_en        : in std_logic;
         i_reset       : in std_logic;
         i_clock       : in std_logic;
         i_PCPlus4     : in std_logic_vector(31 downto 0);
         i_Instr       : in std_logic_vector(31 downto 0);
         o_PCPlus4     : out std_logic_vector(31 downto 0);
         o_Instr       : out std_logic_vector(31 downto 0));
  end component;

  component ID_EX_reg is
    port(i_w_en        : in std_logic;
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
         --i_RegWrData   : in std_logic_vector(31 downto 0);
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
         --o_RegWrData   : out std_logic_vector(31 downto 0);
         o_Halt        : out std_logic;
         o_jal         : out std_logic;
         o_PCPlus4     : out std_logic_vector(31 downto 0);
         o_ExtenderOut : out std_logic_vector(31 downto 0);
         o_Instr       : out std_logic_vector(31 downto 0));
  end component;

  component EX_MEM_reg is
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
         --i_RegWrData   : in std_logic_vector(31 downto 0);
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
         --o_RegWrData   : out std_logic_vector(31 downto 0);
         o_Halt        : out std_logic;
         o_ALUOut      : out std_logic_vector(31 downto 0);
         o_ALUInputB   : out std_logic_vector(31 downto 0);
         o_jal         : out std_logic;
         o_PCPlus4     : out std_logic_vector(31 downto 0));
  end component;

  component MEM_WB_reg is
    port(i_w_en        : in std_logic;
         i_reset       : in std_logic;
         i_clock       : in std_logic;
       
         i_MemtoReg    : in std_logic;
         i_RegWr       : in std_logic;
         i_RegWrAddr   : in std_logic_vector(4 downto 0);
         --i_RegWrData   : in std_logic_vector(31 downto 0);
         i_SignedLoad  : in std_logic;
         i_lb          : in std_logic;
         i_lh          : in std_logic;
         i_Halt        : in std_logic;
       
         i_DMemAddr    : in std_logic_vector(31 downto 0);
         i_DMemOut     : in std_logic_vector(31 downto 0);

         i_jal         : in std_logic;
         i_PCPlus4     : in std_logic_vector(31 downto 0);
       
         o_MemtoReg    : out std_logic;
         o_RegWr       : out std_logic;
         o_RegWrAddr   : out std_logic_vector(4 downto 0);
         --o_RegWrData   : out std_logic_vector(31 downto 0);
         o_SignedLoad  : out std_logic;
         o_lb          : out std_logic;
         o_lh          : out std_logic;
         o_Halt        : out std_logic;
         
         o_DMemAddr    : out std_logic_vector(31 downto 0);
         o_DMemOut     : out std_logic_vector(31 downto 0);
         o_jal         : out std_logic;
         o_PCPlus4     : out std_logic_vector(31 downto 0));
  end component;

  -- Equal Detection
  component equalDetection is 
    port(i_A           : in std_logic_vector(31 downto 0);
         i_B           : in std_logic_vector(31 downto 0);
         o_isZero      : out std_logic);
  end component;

  component hazardDetectionUnit is
    port(
        i_opcode        : in std_logic_vector(5 downto 0);
        i_funct         : in std_logic_vector(5 downto 0);
        i_rsAddress     : in std_logic_vector(4 downto 0);
        i_rtAddress     : in std_logic_vector(4 downto 0);
        i_EX_RegWrAddr  : in std_logic_vector(4 downto 0);
        i_EX_RegWr      : in std_logic;
        i_MEM_RegWrAddr : in std_logic_vector(4 downto 0);
        i_MEM_RegWr     : in std_logic;
        i_branch        : in std_logic;
        i_lw_stall      : in std_logic;
        i_EX_halt       : in std_logic;
        i_MEM_halt      : in std_logic;
        o_IF_ID_stall   : out std_logic;
        o_ID_EX_stall   : out std_logic;
        o_EX_MEM_stall  : out std_logic;
        o_MEM_WB_stall  : out std_logic;
        o_PC_stall      : out std_logic;
        o_IF_ID_flush   : out std_logic;
        o_ID_EX_flush   : out std_logic;
        o_EX_MEM_flush  : out std_logic;
        o_MEM_WB_flush  : out std_logic);
  end component;

begin

  -- This is required to be your final input to your instruction memory. This provides a feasible method to externally load the memory module which means that the synthesis tool must assume it knows nothing about the values stored in the instruction memory. If this is not included, much, if not all of the design is optimized out because the synthesis tool will believe the memory to be all zeros.
  with iInstLd select
    s_IMemAddr <= s_NextInstAddr when '0',
      iInstAddr when others;

  oALUOut     <=  s_ALUOut;
  s_DMemAddr  <=  s_EX_MEM_ALUOut;
  s_DMemData  <=  s_EX_MEM_ALUInputB;

  s_lbMux_d0  <= x"000000" & s_MEM_WB_DMemOut(7 downto 0);
  s_lbMux_d1  <= x"000000" & s_MEM_WB_DMemOut(15 downto 8);
  s_lbMux_d2  <= x"000000" & s_MEM_WB_DMemOut(23 downto 16);
  s_lbMux_d3  <= x"000000" & s_MEM_WB_DMemOut(31 downto 24);
  --s_lbMux_d4  <= (31 downto 8 => s_MEM_WB_DMemOut(7)) & s_MEM_WB_DMemOut(7 downto 0);
  --s_lbMux_d5  <= (31 downto 8 => s_MEM_WB_DMemOut(15)) & s_MEM_WB_DMemOut(15 downto 8);
  --s_lbMux_d6  <= (31 downto 8 => s_MEM_WB_DMemOut(23)) & s_MEM_WB_DMemOut(23 downto 16);
  --s_lbMux_d7  <= (31 downto 8 => s_MEM_WB_DMemOut(31)) & s_MEM_WB_DMemOut(31 downto 24);
  --s_lbMux_d4 <= (23 downto 0 => s_MEM_WB_DMemOut(7)) & s_MEM_WB_DMemOut(7 downto 0);
  --s_lbMux_d5  <= (23 downto 0 => s_MEM_WB_DMemOut(15)) & s_MEM_WB_DMemOut(15 downto 8);
  --s_lbMux_d6  <= (23 downto 0 => s_MEM_WB_DMemOut(23)) & s_MEM_WB_DMemOut(23 downto 16);
  --s_lbMux_d7  <= (23 downto 0 => s_MEM_WB_DMemOut(31)) & s_MEM_WB_DMemOut(31 downto 24);
  --s_lbMux_d4 <= (24 => s_MEM_WB_DMemOut(7)) & s_MEM_WB_DMemOut(7 downto 0);
  s_lbMux_d4 <= s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7) & s_MEM_WB_DMemOut(7 downto 0);
  s_lbMux_d5  <= s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15 downto 8);
  s_lbMux_d6  <= s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23) & s_MEM_WB_DMemOut(23 downto 16);
  s_lbMux_d7  <= s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31 downto 24);
  s_lbMux_sel <= s_MEM_WB_SignedLoad & s_MEM_WB_DMemAddr(1 downto 0);
  
  s_lhMux_d0  <= x"0000" & s_MEM_WB_DMemOut(15 downto 0);
  s_lhMux_d1  <= x"0000" & s_MEM_WB_DMemOut(31 downto 16);
  --s_lhMux_d2  <= (31 downto 16 => s_MEM_WB_DMemOut(15)) & s_MEM_WB_DMemOut(15 downto 0);
  --s_lhMux_d3  <= (31 downto 16 => s_MEM_WB_DMemOut(31)) & s_MEM_WB_DMemOut(31 downto 16);
  s_lhMux_d2  <= s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15) & s_MEM_WB_DMemOut(15 downto 0);
  s_lhMux_d3  <= s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31) & s_MEM_WB_DMemOut(31 downto 16);
  s_lhMux_sel <= s_MEM_WB_SignedLoad & s_MEM_WB_DMemAddr(1);

  -- s_PCMux <= '0';

  s_lw_stall <= '0'; --DUMMY SIGNAL TAKE IT OUT AFTER FORWARDING UNIT FIGURED OUT

  IMem: mem
    generic map(ADDR_WIDTH => ADDR_WIDTH,
                DATA_WIDTH => N)
    port map(clk  => iCLK,
             addr => s_IMemAddr(11 downto 2),
             data => iInstExt,
             we   => iInstLd,
             q    => s_Inst);
  
  s_DMemWr <= s_EX_MEM_DMemWr;

  DMem: mem
    generic map(ADDR_WIDTH => ADDR_WIDTH,
                DATA_WIDTH => N)
    port map(clk  => iCLK,
             addr => s_DMemAddr(11 downto 2),
             data => s_DMemData,
             we   => s_DMemWr,
             q    => s_DMemOut);

  -- TODO: Ensure that s_Halt is connected to an output control signal produced from decoding the Halt instruction (Opcode: 01 0100)
  -- TODO: Ensure that s_Ovfl is connected to the overflow output of your ALU

  Control: controlUnit
  port map(i_opcode       => s_IF_ID_Instr(31 downto 26),
           i_funct        => s_IF_ID_Instr(5 downto 0),
           o_ALUControl   => s_ALUControl,  
           o_ALUSrc       => s_ALUSrc,      
           o_MemtoReg     => s_MemtoReg,    
           o_DMemWr       => s_DecodeDMemWr,   
           o_DMemRead     => s_DMemRead,    
           o_RegWr        => s_ControlRegWr,    
           o_RegDst       => s_RegDst,      
           o_Overflow     => s_Overflow,    
           o_ExtImm       => s_ExtImm,      
           o_JumpAndLink  => s_JumpAndLink, 
           o_Jump         => s_Jump,        
           o_JumpReg      => s_JumpReg,     
           o_Beq          => s_Beq,  
           o_Bne          => s_Bne,    
           o_Halt         => s_ControlHalt,
           o_ShiftVar     => s_ShiftVar,   
           o_Shift        => s_Shift,
           o_Signed       => s_Signed,
           o_lb           => s_lb,
           o_lh           => s_lh);  
           
  PCAdder: addSubUnit
  port map(i_inputA     => s_NextInstAddr,
           i_inputB     => x"00000004",
           i_S          => '0',
           o_output     => s_PCplus4,
           o_overflow   => s_PCAdderCOut);

  PCMux: mux2t1_N
  generic map(N => 32)
  port map(i_S          => s_PCMux,
           i_D0         => s_PCplus4,
           i_D1         => s_NextPC,
           o_O          => s_MuxedPC);
  
  FetchUnit: fetch
  port map(i_PCplus4  => s_IF_ID_PCPlus4,
           i_j        => s_Jump,
           i_jal      => s_JumpAndLink,
           i_jr       => s_JumpReg,
           i_rs       => s_RegRead1,
           i_Zero     => s_Zero,
           i_beq      => s_Beq,
           i_bne      => s_Bne,
           i_instr    => s_IF_ID_Instr,
           i_ext_imm  => s_ExtenderOut,
           o_branch   => s_fetchBranch,
           o_PCMux    => s_PCMux,
           o_nextPC   => s_NextPC,      
           o_PCplus4  => s_PC4Const);

  EqDet: equalDetection
  port map(i_A       => s_RegRead1,
           i_B       => s_RegRead2,
           o_isZero  => s_Zero);

  IF_ID_Register: IF_ID_reg
  port map(i_w_en    => '1',
           i_reset   => iRST,
           i_clock   => iCLK,
           i_PCPlus4 => s_PCplus4,
           i_Instr   => s_Inst,
           o_PCPlus4 => s_IF_ID_PCPlus4,
           o_Instr   => s_IF_ID_Instr);
  
  ID_EX_Register: ID_EX_reg
  port map(i_w_en          => '1',
           i_reset         => iRST,
           i_clock         => iCLK,
           i_RegRead1      => s_RegRead1,
           i_RegRead2      => s_RegRead2,
           i_Immediate     => s_ExtenderOut,
           i_ALUControl    => s_ALUControl,
           i_ALUSrc        => s_ALUSrc,
           i_OvflDet       => s_Overflow,
           i_ShiftVar      => s_ShiftVar,
           i_Shift         => s_Shift,
           i_SignedLoad    => s_Signed,
           i_lb            => s_lb,
           i_lh            => s_lh,
           i_DMemWr        => s_DecodeDMemWr,
           i_MemtoReg      => s_MemtoReg,
           i_RegWr         => s_ControlRegWr,
           i_RegWrAddr     => s_DecodeRegWrAddr,
           --i_RegWrData     => s_RegWrData,
           i_Halt          => s_ControlHalt,
           i_jal           => s_JumpAndLink,
           i_PCPlus4       => s_IF_ID_PCPlus4,
           i_ExtenderOut   => s_ExtenderOut,
           i_Instr         => s_IF_ID_Instr,
           o_RegRead1      => s_ID_EX_RegRead1,
           o_RegRead2      => s_ID_EX_RegRead2,
           o_Immediate     => s_ID_EX_Immediate,
           o_ALUControl    => s_ID_EX_ALUControl,
           o_ALUSrc        => s_ID_EX_ALUSrc,
           o_OvflDet       => s_ID_EX_OvflDet,
           o_ShiftVar      => s_ID_EX_ShiftVar,
           o_Shift         => s_ID_EX_Shift,
           o_SignedLoad    => s_ID_EX_SignedLoad,
           o_lb            => s_ID_EX_lb,
           o_lh            => s_ID_EX_lh,
           o_DMemWr        => s_ID_EX_DMemWr,
           o_MemtoReg      => s_ID_EX_MemtoReg,
           o_RegWr         => s_ID_EX_RegWr,
           o_RegWrAddr     => s_ID_EX_RegWrAddr,
           --o_RegWrData     => s_ID_EX_RegWrData,
           o_Halt          => s_ID_EX_Halt,
           o_jal           => s_ID_EX_jal,
           o_PCPlus4       => s_ID_EX_PCPlus4,
           o_ExtenderOut   => s_ID_EX_ExtenderOut,
           o_Instr         => s_ID_EX_Instr);

  EX_MEM_Register: EX_MEM_reg
  port map(i_w_en        => '1',
           i_reset       => iRST,
           i_clock       => iCLK,
           i_SignedLoad  => s_ID_EX_SignedLoad,
           i_lb          => s_ID_EX_lb,
           i_lh          => s_ID_EX_lh,
           i_DMemWr      => s_ID_EX_DMemWr,
           i_MemtoReg    => s_ID_EX_MemtoReg,
           i_RegWr       => s_ID_EX_RegWr,
           i_RegWrAddr   => s_ID_EX_RegWrAddr,
           --i_RegWrData   => s_ID_EX_RegWrData,
           i_Halt        => s_ID_EX_Halt,
           i_ALUOut      => s_ALUOut,
           i_ALUInputB   => s_ID_EX_RegRead2,
           i_jal         => s_ID_EX_jal, 
           i_PCPlus4     => s_ID_EX_PCPlus4,
           o_SignedLoad  => s_EX_MEM_SignedLoad,
           o_lb          => s_EX_MEM_lb,
           o_lh          => s_EX_MEM_lh,
           o_DMemWr      => s_EX_MEM_DMemWr,
           o_MemtoReg    => s_EX_MEM_MemtoReg,
           o_RegWr       => s_EX_MEM_RegWr,
           o_RegWrAddr   => s_EX_MEM_RegWrAddr,
           --o_RegWrData   => s_EX_MEM_RegWrData,
           o_Halt        => s_EX_MEM_Halt,
           o_ALUOut      => s_EX_MEM_ALUOut,
           o_ALUInputB   => s_EX_MEM_ALUInputB,
           o_jal         => s_EX_MEM_jal,
           o_PCPlus4     => s_EX_MEM_PCPlus4);

  MEM_WB_Register: MEM_WB_reg
  port map(i_w_en       => '1',
           i_reset      => iRST,
           i_clock      => iCLK,
           i_MemtoReg   => s_EX_MEM_MemtoReg,
           i_RegWr      => s_EX_MEM_RegWr,
           --i_RegDst     =>
           i_RegWrAddr  => s_EX_MEM_RegWrAddr,
           --i_RegWrData  => s_EX_MEM_RegWrData,
           i_SignedLoad => s_EX_MEM_SignedLoad,
           i_lb         => s_EX_MEM_lb,
           i_lh         => s_EX_MEM_lh,
           i_Halt       => s_EX_MEM_Halt,
           i_DMemAddr   => s_EX_MEM_ALUOut,
           i_DMemOut    => s_DMemOut,
           i_jal        => s_EX_MEM_jal,
           i_PCPlus4    => s_EX_MEM_PCPlus4,
           o_MemtoReg   => s_MEM_WB_MemtoReg,
           o_RegWr      => s_MEM_WB_RegWr,
           --o_RegDst     =>
           o_RegWrAddr  => s_MEM_WB_RegWrAddr,
           --o_RegWrData  => s_MEM_WB_RegWrData,
           o_SignedLoad => s_MEM_WB_SignedLoad,
           o_lb         => s_MEM_WB_lb,
           o_lh         => s_MEM_WB_lh,           
           o_Halt       => s_Halt,
           o_DMemAddr   => s_MEM_WB_DMemAddr,
           o_DMemOut    => s_MEM_WB_DMemOut,
           o_jal        => s_MEM_WB_jal,
           o_PCPlus4    => s_MEM_WB_PCPlus4);

  SignalDecoder: ALUSignalDecoder
  port map(i_ALUControl  => s_ID_EX_ALUControl,
           o_AND         => s_o_AND,
           o_OR          => s_o_OR,     
           o_NOR         => s_o_NOR,    
           o_XOR         => s_o_XOR,    
           o_Add         => s_o_Add,    
           o_Sub         => s_o_Sub,    
           o_sll         => s_o_sll,    
           o_srl         => s_o_srl,    
           o_sra         => s_o_sra,    
           o_slt         => s_o_slt,    
           o_beq         => s_o_beq,    
           o_bne         => s_o_bne,    
           o_lui         => s_o_lui,     
           o_default     => s_o_default);

  ALUnit: ALU   
  port map(i_inputA      => s_Mux4Out,
           i_inputB      => s_Mux5Out,
           i_and         => s_o_AND,
           i_or          => s_o_OR,
           i_nor         => s_o_NOR,
           i_xor         => s_o_XOR,
           i_add         => s_o_Add,
           i_sub         => s_o_Sub,
           i_sll         => s_o_sll,
           i_srl         => s_o_srl,
           i_sra         => s_o_sra,
           i_slt         => s_o_slt,
           i_beq         => s_o_beq,
           i_bne         => s_o_bne,
           i_lui         => s_o_lui,
           i_default     => s_o_default,
           i_overflow    => s_Overflow,
           i_shamt       => s_Mux6Out,
           o_branchFlag  => s_ALUBranch,
           o_output      => s_ALUOut,
           o_overflowOut => s_Ovfl);

  programCounter: PC
  port map(i_w_en         => '1',
           i_reset        => iRST,
           i_clock        => iCLK,
           i_Data         => s_MuxedPC,
           o_out          => s_NextInstAddr);

  Extender: signExtender_N
  port map(imm            => s_IF_ID_Instr(15 downto 0),
           ctrl           => s_ExtImm,
           ext_imm        => s_ExtenderOut);

  Mux1: mux2t1_N
  generic map(N => 5)
    port map(i_S          => s_RegDst,
             i_D0         => s_IF_ID_Instr(20 downto 16),
             i_D1         => s_IF_ID_Instr(15 downto 11),
             o_O          => s_Mux1Out); 

  Mux2: mux2t1_N
  generic map(N => 5)
    port map(i_S          => s_JumpAndLink,
             i_D0         => s_Mux1Out,
             i_D1         => "11111",
             o_O          => s_DecodeRegWrAddr); 

  Mux3: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_MEM_WB_jal,
             i_D0         => s_Mux7Out,
             i_D1         => s_MEM_WB_PCPlus4,
             o_O          => s_RegWrData); 

  Mux4: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_ID_EX_Shift,
             i_D0         => s_ID_EX_RegRead1,
             i_D1         => s_ID_EX_RegRead2,
             o_O          => s_Mux4Out);

  Mux5: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_ID_EX_ALUSrc,
             i_D0         => s_ID_EX_RegRead2,
             i_D1         => s_ID_EX_ExtenderOut,
             o_O          => s_Mux5Out);

  Mux6: mux2t1_N
  generic map(N => 5)
    port map(i_S          => s_ID_EX_ShiftVar,
             i_D0         => s_ID_EX_Instr(10 downto 6),
             i_D1         => s_ID_EX_RegRead1(4 downto 0),
             o_O          => s_Mux6Out);

  LB_MUX: mux8t1_32
  port map(i_D0         => s_lbMux_d0,
           i_D1         => s_lbMux_d1,
           i_D2         => s_lbMux_d2,
           i_D3         => s_lbMux_d3,
           i_D4         => s_lbMux_d4,
           i_D5         => s_lbMux_d5,
           i_D6         => s_lbMux_d6,
           i_D7         => s_lbMux_d7,
           i_S          => s_lbMux_sel,
           o_O          => s_lb_out);

LH_MUX: mux4t1_32
  port map(i_D0         => s_lhMux_d0,
           i_D1         => s_lhMux_d1,
           i_D2         => s_lhMux_d2,  
           i_D3         => s_lhMux_d3,  
           i_S          => s_lhMux_sel, 
           o_O          => s_lh_out);

  LB_Select_Mux: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_MEM_WB_lb,
             i_D0         => s_MEM_WB_DMemOut,
             i_D1         => s_lb_out,
             o_O          => s_lb_mux_out);

  LH_Select_Mux: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_MEM_WB_lh,
             i_D0         => s_lb_mux_out,
             i_D1         => s_lh_out,
             o_O          => s_lh_mux_out);
 
  Mux7: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_MEM_WB_MemtoReg,
             i_D0         => s_MEM_WB_DMemAddr, --same value as s_ALUOut so it looks weird but i promise its not
             i_D1         => s_lh_mux_out,
             o_O          => s_Mux7Out);

  s_RegWrAddr <= s_MEM_WB_RegWrAddr;
  s_RegWr  <= s_MEM_WB_RegWr;

  RegisterFile: regFile
  port map(i_data         => s_RegWrData,
           rd             => s_RegWrAddr,
           rs             => s_IF_ID_Instr(25 downto 21),
           rt             => s_IF_ID_Instr(20 downto 16),
           w_en           => s_RegWr,
           RST            => iRST,
           CLK            => not iCLK,
           out_1          => s_RegRead1,
           out_2          => s_RegRead2);

  hazDetect: hazardDetectionUnit
  port map(
          i_opcode        => s_IF_ID_Instr(31 downto 26),--ID Opcode
          i_funct         => s_IF_ID_Instr(5 downto 0),  --ID Funct
          i_rsAddress     => s_IF_ID_Instr(25 downto 21),--ID rs address
          i_rtAddress     => s_IF_ID_Instr(20 downto 16),--ID rt address
          i_EX_RegWrAddr  => s_ID_EX_RegWrAddr,          --RegWrAddress of instruction in EX
          i_EX_RegWr      => s_ID_EX_RegWr,              --RegWr signal of instruction in EX
          i_MEM_RegWrAddr => s_MEM_WB_RegWrAddr,         --RegWrAddress of instruction in MEM
          i_MEM_RegWr     => s_MEM_WB_RegWr,             --RegWr signal of instruction in MEM
          i_branch        => s_fetchBranch,              --branch signal from ID (ALU)
          i_lw_stall      => s_lw_stall,                 --signal from somewhere caused by lw
          i_EX_halt       => s_ID_EX_Halt,               --halt from EX
          i_MEM_halt      => s_EX_MEM_Halt,              --halt from MEM
          o_IF_ID_stall   => s_IF_ID_stall,              --OUTPUT should IF_ID stall
          o_ID_EX_stall   => s_ID_EX_stall,              --OUTPUT should ID_EX stall --ALWAYS 0
          o_EX_MEM_stall  => s_EX_MEM_stall,             --OUTPUT should EX_MEM stall --ALWAYS 0
          o_MEM_WB_stall  => s_MEM_WB_stall,             --OUTPUT should MEM_WB stall --ALWAYS 0
          o_PC_stall      => s_PC_stall,                 --OUTPUT should PC stall
          o_IF_ID_flush   => s_IF_ID_flush,              --OUTPUT should IF_ID stall
          o_ID_EX_flush   => s_ID_EX_flush,              --OUTPUT should ID_EX stall
          o_EX_MEM_flush  => s_EX_MEM_flush,             --OUTPUT should EX_MEM stall --ALWAYS 0
          o_MEM_WB_flush  => s_MEM_WB_flush);            --OUTPUT should MEM_WB stall --ALWAYS 0

end structure;

