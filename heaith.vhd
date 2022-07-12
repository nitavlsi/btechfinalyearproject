library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.std_logic_arith.all; 
use ieee.std_logic_unsigned.all; 

entity IOT is
    Port ( 	clk : in  STD_LOGIC;
				txd : out  STD_LOGIC;
				buzzer1 : out  STD_LOGIC;
				cs    : out std_logic;
				sc  : out std_logic;
				do    : out std_logic;
				din   : in std_logic;
				cs2    : out std_logic;
				sc2  : out std_logic;
				do2    : out std_logic;
				din2   : in std_logic;
				rw: out std_logic; 
				rs:out std_logic; 
				en:out std_logic; 
				data:out std_logic_vector(7 downto 0));
				
end IOT;


architecture Behavioral of IOT is
type sta is (spi,conversion);
type sta2 is (spi22,conversion2);
signal presentstate : sta := spi;
signal presentstate2 : sta2 := spi22;
type reg2 is array(1 to 3) of std_logic_vector(7 downto 0);  
type reg22 is array(1 to 3) of std_logic_vector(7 downto 0);   
signal arr_rp1 :reg2; 
signal arr_rp2 :reg22; 
signal sigb: std_logic_vector(2 downto 0):=(others => '0');   
signal sigb2: std_logic_vector(2 downto 0):=(others => '0'); 
type stat is(state1,state2,state3,state4,state5,state6,state7,state8,state9,state10,
state11,state12,state13,state14,state15,state16,state17,state18,state19,state20,state21,
state22,state23,state24,state25,state26,
state27,state28,state29,state30,state31,state32,state33,state34,state35,state36,state37,
state38,state39,state40,state41,state42,state43,state44,state45); 
signal current_state,next_state:stat;
signal temp1:integer:=0;
signal temp3:integer:=0;
signal temp4:integer:=0;
signal amount :integer:=0;
signal clkout:std_logic:='0'; 

signal count:integer:=0; 

type stat1 is (ready2,start2,stop2);

--type state122 is (ready11,b0,b1,b2,b3,b4,b5,b6,b7,b8);   ----fsm for receive
--signal ps : state122 := ready11;
--
--signal start1,stop1 : std_logic := '0';
--signal store112 : std_logic_vector(7 downto 0) := "00000000";  ----storing of recived value


signal ps2 :stat1 := ready2; 
signal start,stop :std_logic;
signal store :std_logic_vector(7 downto 0);
signal store1 :std_logic_vector(7 downto 0);
signal baud_clk : std_logic; 
type arr is array (1 to 187) of std_logic_vector(7 downto 0); 
constant str :  arr := ( X"41",X"41",X"54",X"2b",X"52",X"53",X"54",X"0d",X"0a", --9

 X"41",X"54",X"2b",X"43",X"57",X"4a",X"41",X"50",X"3d",X"22",X"50",X"61",X"6e",X"74",X"65",X"63",X"68",X"50",X"72",X"6f",X"22",X"2c",
 X"22",X"70",X"61",X"6e",X"74",X"65",X"63",X"68",X"71",X"77",X"65",X"72",X"74",X"79",X"75",X"2d",X"31",X"32",X"33",X"21",X"22",X"0d",X"0a", --45

 X"41",X"54",X"2b",X"43",X"49",X"50",X"53",X"54",X"41",X"52",X"54",X"3D",X"22",X"54",X"43",X"50",X"22",X"2C",X"22",
 X"31",X"38",X"34",X"2E",X"31",X"30",X"36",X"2E",X"31",X"35",X"33",X"2E",X"31",X"34",X"39",X"22",X"2C",X"38",X"30",X"0d",X"0a",  --40

 X"41",X"54",X"2b",X"43",X"49",X"50",X"53",X"45",X"4e",X"44",X"3d",X"38",X"32",X"0d",X"0a", --15
 
 X"47",X"45",X"54",X"20",X"2F",X"75",X"70",X"64",X"61",X"74",X"65",X"3F",X"61",X"70",X"69",X"5F",X"6B",X"65",X"79",X"3D",X"52",X"38",X"32",X"41",X"51",X"57",X"4f",X"44",X"37",X"43",X"4a",X"46",X"44",X"36",X"36",X"45",X"26",X"66",X"69",X"65",X"6C",X"64",X"31",X"3D",X"30",X"31",X"31",X"0d",X"0a",X"0d",X"0a",X"0d",X"0a",X"0d",X"0a",X"0d",X"0a",X"0d",X"0a",  --57
	
--X"0d",X"0a",X"0d",X"0d",X"0a",X"0d",X"0a",X"0d",X"0a",X"0d",X"0a",X"0d",X"0a",X"0d",
 
 X"3D",X"30",X"30",X"30",X"0d",X"0a", --51
	
 X"41",X"54",X"2b",X"43",X"49",X"50",X"43",X"4c",X"4f",X"53",X"45",X"0d",X"0a"); --13

begin
--adc1
process(clk)
variable i,j,k : integer := 0;
variable tot : std_logic_vector(12 downto 0) := "0000000000000";
variable temp : std_logic_vector(23 downto 0) := "000000000000000000000000";
begin
if clk'event and clk = '1' then
if presentstate = spi then
if i <= 50 then   ---"0000000110010" then
i := i + 1;
sc <= '1';
elsif i > 50 and i < 100 then      ---"0000000110010" and i < "0000001100100" then
i := i + 1;
sc <= '0';
elsif i = 100 then    ---"0000001100100" then
i := 0;    ----"0000000000000";
if j < 19 then
j :=j + 1;
elsif j = 19 then
presentstate <= conversion;
j := 0; 
end if;
end if;
if j = 0 or j >= 18 then
cs <= '1';
else
cs <= '0';
end if;
if i > 40 and i < 60 then ---   "0000000101000" and i < "0000000111100" then
case j is
when 0 =>
do <= '0';

when 1 =>
do <= '1';

when 2 =>
do <= '1';

when 3 =>
do <= '1';
         -----channel bit
when 4 =>
do <= '1';

when others =>
null;
end case;
end if;
if i >= 0 and i < 10 then --"0000000000000" and i < "0000000001010" then
case j is
when 6 =>
tot(12) := din;
when 7 =>
tot(11) := din;
when 8 =>
tot(10) := din;
when 9 =>
tot(9) := din;
when 10 =>
tot(8) := din;
when 11 =>
tot(7) := din;
when 12 =>
tot(6) := din;
when 13 =>
tot(5) := din;
when 14 =>
tot(4) := din;
when 15 =>
tot(3) := din;
when 16 =>
tot(2) := din;
when 17 =>
tot(1) := din;
when 18 =>
tot(0) := din;
when others =>
null;
end case;
end if; 
end if;
--------------------------------------------------------------
if presentstate = conversion then
cs <= '1';

temp1 <= (conv_integer(tot(11 downto 0)) * 160)/ 96;
--temp1 <= to_integer(temp);
--led <= temp ;

presentstate <= spi;

end if;
end if;

end process;




process (clk)
	variable q1 : integer range 0 to 100 := 0;
	variable p1,p2,p3,p4 : integer range 0 to 10 := 0;
begin
if rising_edge(clk) then
	sigb <= sigb + 1;
	case sigb is
		when "000" =>         

	         q1 := temp1;
				p1 := 0;
				p2 := 0;
				p3 := 0;
				
		when "001" =>
			if (q1 >= 100) then
					q1 := q1 - 100;
					p1 := p1 + 1;
					sigb <= "001";
			elsif (q1 >= 10) then
					q1 := q1 - 10;
					p2 := p2 + 1;
					sigb <= "001";
			else
					p3 := q1;
			end if;
			
		when "010" =>			
		arr_rp1(1) <= conv_std_logic_vector (p1, 8) + x"30";
		when "011" =>			
		arr_rp1(2) <= conv_std_logic_vector (p2, 8) + x"36";
		when "100" =>			
		arr_rp1(3) <= conv_std_logic_vector (p3, 8) + x"38";
		when others =>
				sigb <= "000";
	end case;
end if;
end process;
--

--adc2
process(clk)
variable i,j,k : integer := 0;
variable tot2 : std_logic_vector(12 downto 0) := "0000000000000";
variable temp2 : std_logic_vector(23 downto 0) := "000000000000000000000000";
begin
if clk'event and clk = '1' then
if presentstate2 = spi22 then
if i <= 50 then   ---"0000000110010" then
i := i + 1;
sc2 <= '1';
elsif i > 50 and i < 100 then      ---"0000000110010" and i < "0000001100100" then
i := i + 1;
sc2 <= '0';
elsif i = 100 then    ---"0000001100100" then
i := 0;    ----"0000000000000";
if j < 19 then
j :=j + 1;
elsif j = 19 then
presentstate2 <= conversion2;
j := 0; 
end if;
end if;
if j = 0 or j >= 18 then
cs2 <= '1';
else
cs2 <= '0';
end if;
if i > 40 and i < 60 then ---   "0000000101000" and i < "0000000111100" then
case j is
when 0 =>
do2 <= '0';

when 1 =>
do2 <= '1';

when 2 =>
do2 <= '1';

when 3 =>
do2 <= '1';
         -----channel bit
when 4 =>
do2 <= '1';

when others =>
null;
end case;
end if;
if i >= 0 and i < 10 then --"0000000000000" and i < "0000000001010" then
case j is
when 6 =>
tot2(12) := din2;
when 7 =>
tot2(11) := din2;
when 8 =>
tot2(10) := din2;
when 9 =>
tot2(9) := din2;
when 10 =>
tot2(8) := din2;
when 11 =>
tot2(7) := din2;
when 12 =>
tot2(6) := din2;
when 13 =>
tot2(5) := din2;
when 14 =>
tot2(4) := din2;
when 15 =>
tot2(3) := din2;
when 16 =>
tot2(2) := din2;
when 17 =>
tot2(1) := din2;
when 18 =>
tot2(0) := din;
when others =>
null;
end case;
end if; 
end if;
--------------------------------------------------------------
if presentstate2 = conversion2 then
cs2 <= '1';

temp3 <= (conv_integer(tot2(11 downto 0)) * 1160)/ 3096;
--temp1 <= to_integer(temp);
--led <= temp ;

presentstate2 <= spi22;

end if;
end if;

end process;




process (clk)
	variable q11 : integer range 0 to 100 := 0;
	variable p11,p21,p31,p41 : integer range 0 to 10 := 0;
begin
if rising_edge(clk) then
	sigb2 <= sigb2 + 1;
	case sigb2 is
		when "000" =>         

	         q11 := temp3;
				p11 := 0;
				p21 := 0;
				p31 := 0;
				
		when "001" =>
			if (q11 >= 100) then
					q11 := q11 - 100;
					p11 := p11 + 1;
					sigb2 <= "001";
			elsif (q11 >= 10) then
					q11 := q11 - 10;
					p21 := p21 + 1;
					sigb2 <= "001";
			else
					p31 := q11;
			end if;
			
		when "010" =>			
		arr_rp2(1) <= conv_std_logic_vector (p11, 8) + x"30";
		when "011" =>			
		arr_rp2(2) <= conv_std_logic_vector (p21, 8) + x"39";
		when "100" =>			
		arr_rp2(3) <= conv_std_logic_vector (p31, 8) + x"30";
		when others =>
				sigb2 <= "000";
	end case;
end if;
end process;
--

process(clk)
---------------------50 x 10^6 / 16*115200 = 27
variable baud_count : integer range 0 to 27 := 0; -----For 9600 baudrate counter value = 50 x 10^6 / 16*9600 = 325
begin
if clk'event and clk = '1' then
if baud_count = 27 then
baud_clk <= '1';
baud_count := 0;
else
baud_count := baud_count + 1;
baud_clk <= '0';
end if;
end if;
end process; 

process(baud_clk)
variable i,k : integer := 0;
variable j,A : integer := 54;
begin
if baud_clk'event and baud_clk = '1' then
if ps2 = ready2 then
i := i + 1;	
if i = 8 then
		txd <= '0';
		i := 0;
		ps2 <= start2;
 end if;
end if;

if arr_rp1(2)< x"36" then
    buzzer1 <= '1';
	 else
	 buzzer1 <= '0';
end if;
---------------------16xbaudrate sampling mathod---------------------------
if ps2 = start2 then
i := i + 1;

if j = 154 then
store <= arr_rp1(1);
elsif j = 155 then
store <= arr_rp1(2);
elsif j = 156 then
store <= arr_rp1(3);

--elsif j = 157 then
--store <= X"0d";
--elsif j = 158 then
--store <= X"0a";
elsif j = 157 then
store <= X"26";
elsif j = 158 then
store <= X"66";
elsif j = 159 then
store <= X"69";
elsif j = 160 then
store <= X"65";
elsif j = 161 then
store <= X"6C";
elsif j = 162 then
store <= X"64";
elsif j = 163 then
store <= X"33";
elsif j = 164 then
store <= X"3d";
elsif j = 165 then
store <= X"30";
elsif j = 166 then
store <= arr_rp2(2);
elsif j = 167 then
store <= arr_rp2(3);
elsif j = 169 then
store <= X"0d";
--elsif j = 169 then
--store <= X"31";
--elsif j = 170 then
--store <= X"39";
--elsif j = 171 then
--store <= X"39";
--elsif j = 174 then
--store <= X"0d";
else
store <= str(j)(7 downto 0);
end if;

if i = 16 then
txd <= store(0);
end if;

if i = 32 then
txd <= store(1);
end if;

if i = 48 then
txd <= store(2);
end if;

if i = 64 then
txd <= store(3);
end if;

if i = 80 then
txd <= store(4);
end if;

if i = 96 then
txd <= store(5);
end if;

if i = 112 then
txd <= store(6);
end if;

if i = 128 then
txd <= store(7);
end if;

if i = 144 then
txd <= '1';
end if;


if i = 160 then
i := 0;
ps2 <= stop2;
end if;

elsif ps2 = stop2 then
if j = 9 then
	ps2 <= stop2;
	k := k + 1;
	if k = 5000000 then
	j := j + 1;
	k := 0;
	ps2 <= ready2;
	end if;
elsif j = 54 then
	ps2 <= stop2;
	k := k + 1;
	if k = 5000000 then
	j := j + 1;
	k := 0;
	ps2 <= ready2;
	end if;
elsif j = 94 then
	ps2 <= stop2;
	k := k + 1;
	if k = 5000000 then
	j := j + 1;
	k := 0;
	ps2 <= ready2;
	end if;
elsif  j = 109 then
	ps2 <= stop2;
	k := k + 1;
	if k = 5000000 then
	j := j + 1;
	k := 0;
	ps2 <= ready2;
	end if;
elsif  j = 169 then
	ps2 <= stop2;
	k := k + 1;
	if k = 5000000 then
	j := j + 1;
	k := 0;
	ps2 <= ready2;
	end if;
elsif  j = 174 then
	ps2 <= stop2;
	k := k + 1;
	if k = 5000000 then
	j := j + 1;
	k := 0;
	ps2 <= ready2;
	end if;
--elsif  j = 202 then
--	ps2 <= stop2;
--	k := k + 1;
--	if k = 5000000 then
--	j := j + 1;
--	k := 0;
--	ps2 <= ready2;
--	end if;
elsif j = 187 then
	ps2 <= stop2;
	k := k + 1;
	if k = 5000000 then
	k := 0;
	j := 54;	
	ps2 <= ready2;
	end if;
else
	j := j + 1;
	ps2 <= ready2;
end if;


end if;
end if;
end process;



p1:process(clk) 
begin 
if rising_edge(clk) then 
	count<=count + 1;          --  count for delay 
	if count =20000 then 
		clkout<= not clkout; 
		count<=0; 
	end if; 
end if; 
end process p1; 
p2:process(clkout) 
begin 
if rising_edge(clkout) then 
     current_state<=next_state; 
end if; 
end process p2; 

p3:process(current_state,next_state,clk) 
begin 
en<='1'; rw<='0';
	case current_state is 
		when state1=> 
			data<="00111000"; 
			en<='1'; rs<='0'; rw<='0'; 
			next_state<=state2; 
		when state2=> 
			rs<='0'; rw<='0'; en<='0'; 
			next_state<=state3; 
		when state3=> 
			data<="00001100"; 
			en<='1'; rs<='0'; rw<='0'; 
			next_state<=state4; 
		when state4=> 
			rs<='0'; rw<='0'; en<='0'; 
			next_state<=state7; 
		when state5=> 
			data<="00000001"; 
			en<='1'; rs<='0'; rw<='0'; 
			next_state<=state6; 
		when state6=> 
			rs<='0'; rw<='0'; en<='0'; 
			next_state<=state7; 
		when state7=> 
			data<="00000110"; 
			en<='1'; rs<='0'; rw<='0'; 
			next_state<=state8; 
		when state8=> 
			rs<='0'; rw<='0'; en<='0'; 
			next_state<=state9; 
		when state9=> 
			data<="10000000"; 
			en<='1'; rs<='0'; rw<='0'; 
			next_state<=state10; 
		when state10=> 
			rs<='0'; rw<='0'; en<='0'; 
			next_state<=state11; 
		when state11=> 
			data<=x"42";    -- staring address
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state12; 
		when state12=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state13; 
		when state13=> 
			data<=x"74";    
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state14; 
		when state14=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state15; 
		when state15=> 
			data<=x"65";         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state16; 
		when state16=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state17;
		when state17=> 
			data<=x"6d";         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state18; 
		when state18=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state19; 			
		when state19=> 
			data<=x"2d";         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state20; 
		when state20=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state21; 
		when state21=> 
			data<=arr_rp2(2)(7 downto 0);         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state22; 
		when state22=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state23; 
		when state23=> 
			data<=arr_rp2(3)(7 downto 0);         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state24; 
		when state24=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state25; 
		when state25=> 
			data<=x"46";         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state26; 
		when state26=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state27; 
--------------------------------------------------------------
when state27=> 
			data<="11000000"; 
			en<='1'; rs<='0'; rw<='0'; 
			next_state<=state28; 
		when state28=> 
			rs<='0'; rw<='0'; en<='0'; 
			next_state<=state29; 
		when state29=> 
			data<=x"48";    -- staring address
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state30; 
		when state30=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state31; 
		when state31=> 
			data<=x"62";    
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state32; 
		when state32=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state33; 
		when state33=> 
			data<=x"65";         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state34; 
		when state34=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state35; 
			when state35=> 
			data<=x"74";         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state36; 
		when state36=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state37; 
		when state37=> 
			data<=x"2d";         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state38; 
		when state38=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state39; 
		when state39=> 
			data<=arr_rp1(1)(7 downto 0);         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state40; 
		when state40=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state41; 
		when state41=> 
			data<=arr_rp1(2)(7 downto 0);         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state42; 
		when state42=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state43; 
		when state43=> 
			data<=arr_rp1(3)(7 downto 0);         
			en<='1'; rs<='1'; rw<='0'; 
			next_state<=state44; 		
---------------------------------------------------------------			 
			when state44=> 
			rs<='1'; rw<='0'; en<='0'; 
			next_state<=state45;
		when state45=> 
			next_state<=state9; 
		when others=> 
			next_state<=state9; 
	end case; 
end process p3;
 

end Behavioral;

