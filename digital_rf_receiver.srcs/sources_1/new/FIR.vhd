----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/29/2026 06:01:27 PM
-- Design Name: 
-- Module Name: FIR - Behavioral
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

entity FIR is
    Port ( 
           clk      : in  STD_LOGIC;
           rst      : in  STD_LOGIC;
           sample   : in  signed (23 downto 0);
           filtered : out signed (23 downto 0)
    );
end FIR;

architecture Behavioral of FIR is
    signal previous_sample : signed (24 downto 0);
begin
    process(clk)
    variable sum             : signed (24 downto 0);
    begin
        if rising_edge(clk) then
            if rst = '1' then
                filtered        <= (others => '0');
                previous_sample <= (others => '0');
            else 
                previous_sample <= resize(sample, previous_sample'length);
                sum := sample + previous_sample;
                filtered <= resize(shift_right(sum,1),filtered'length);
            end if;
        end if;
    end process;
end Behavioral;
