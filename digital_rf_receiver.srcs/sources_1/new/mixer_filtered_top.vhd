----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/30/2026 03:25:27 PM
-- Design Name: 
-- Module Name: mixer_filtered_top - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity mixer_filtered_top is
    Port ( 
           clk        : in  STD_LOGIC;
           rst        : in  STD_LOGIC;
           adc_sample : in  signed (11 downto 0);
           i_out      : out signed (23 downto 0);
           q_out      : out signed (23 downto 0)
   );
end mixer_filtered_top;

architecture Behavioral of mixer_filtered_top is
    signal sample_i : signed (23 downto 0);
    signal sample_q : signed (23 downto 0);

    -- mixer_top component
    component mixer_top is
        Port ( 
           clk        : in  STD_LOGIC;
           rst        : in  STD_LOGIC;
           adc_sample : in  signed (11 downto 0);
           i_out      : out signed (23 downto 0);
           q_out      : out signed (23 downto 0)
        );
    end component;
    
    -- FIR component
    component FIR is
        Port ( 
           clk      : in  STD_LOGIC;
           rst      : in  STD_LOGIC;
           sample   : in  signed (23 downto 0);
           filtered : out signed (23 downto 0)
        );
    end component;
begin
    -- map the mixer_top
    u1: mixer_top port map(
        clk         => clk,
        rst         => rst,
        adc_sample  => adc_sample, 
        i_out       => sample_i,
        q_out       => sample_q
    );
        
    -- map the FIR
    u2: FIR port map(
        clk      => clk,
        rst      => rst,
        sample   => sample_i, 
        filtered => i_out
    );
    
        -- map the FIR
    u3: FIR port map(
        clk      => clk,
        rst      => rst,
        sample   => sample_q, 
        filtered => q_out
    );

end Behavioral;
