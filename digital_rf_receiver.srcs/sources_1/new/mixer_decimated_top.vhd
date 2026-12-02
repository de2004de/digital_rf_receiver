----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/01/2026 08:55:20 PM
-- Design Name: 
-- Module Name: mixer_decimated_top - Behavioral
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

entity mixer_decimated_top is
    Port (
           clk        : in  STD_LOGIC;
           rst        : in  STD_LOGIC;
           adc_sample : in  signed (11 downto 0);
           i_out      : out signed (23 downto 0);
           q_out      : out signed (23 downto 0);
           out_valid : out std_logic

    );
end mixer_decimated_top;  
    
architecture Behavioral of mixer_decimated_top is
    signal i : signed(23 downto 0);
    signal q : signed(23 downto 0);

    
    -- mixer_filtered_top component
    component mixer_filtered_top is
        Port ( 
           clk        : in  STD_LOGIC;
           rst        : in  STD_LOGIC;
           adc_sample : in  signed (11 downto 0);
           i_out      : out signed (23 downto 0);
           q_out      : out signed (23 downto 0)
        );
    end component;
    
    -- decimator component
    component decimator is
        Port(
           clk       : in  STD_LOGIC;
           rst       : in  STD_LOGIC;
           i_sample  : in  signed (23 downto 0);
           q_sample  : in  signed (23 downto 0);
           i_out     : out signed (23 downto 0);
           q_out     : out signed (23 downto 0);
           out_valid : out std_logic
        );
    end component;
begin
    
    -- map the mixer_filtered_top
    u1: mixer_filtered_top port map(
        clk         => clk,
        rst         => rst,
        adc_sample  => adc_sample, 
        i_out       => i,
        q_out       => q
    );
    
    -- map the decimator
    u2: decimator port map(
        clk         => clk,
        rst         => rst,
        i_sample    => i, 
        q_sample    => q,
        i_out       => i_out,
        q_out       => q_out,
        out_valid   => out_valid
    );

end Behavioral;
