/////////////////////////////////////////////////////////////
// Created by: Synopsys DC Ultra(TM) in wire load mode
// Version   : X-2025.06
// Date      : Sun Dec 20 13:07:03 2026
/////////////////////////////////////////////////////////////


module spi_top ( PCLK, PRESET_n, PADDR_i, PWRITE_i, PSEL_i, PENABLE_i, 
        PWDATA_i, miso_i, PRDATA_o, PREADY_o, PSLVERR_o, ss_o, sclk_o, mosi_o, 
        spi_interrupt_request_o );
  input [2:0] PADDR_i;
  input [7:0] PWDATA_i;
  output [7:0] PRDATA_o;
  input PCLK, PRESET_n, PWRITE_i, PSEL_i, PENABLE_i, miso_i;
  output PREADY_o, PSLVERR_o, ss_o, sclk_o, mosi_o, spi_interrupt_request_o;
  wire   receive_data, mstr, cpol, lsbfe, spiswai, send_data, rx_sclk,
         rx_sclk0, tx_sclk, tx_sclk0, u_apb_SPI_CR_2_0, u_apb_start,
         u_apb_tx_pending, u_apb_next_mode_1_, u_apb_SPI_CR_1_1,
         u_apb_next_state_1_, u_baud_N101, u_baud_N100, u_baud_N99, u_baud_N96,
         u_baud_N95, u_baud_N94, u_baud_N93, u_baud_N92, u_baud_N91,
         u_baud_N90, u_baud_N89, u_baud_N88, u_baud_N87, u_baud_N86,
         u_baud_N85, u_baud_N84, u_baud_phase_s, u_ss_N76, u_ss_rcv_s, n305,
         n306, n307, n308, n309, n310, n311, n312, n313, n314, n315, n316,
         n317, n318, n319, n320, n321, n322, n323, n324, n325, n326, n327,
         n328, n329, n330, n331, n332, n333, n334, n335, n336, n337, n338,
         n339, n340, n341, n342, n343, n344, n345, n346, n347, n348, n349,
         n350, n351, n352, n353, n354, n355, n357, n358, n359, n360, n361,
         n362, n363, n364, n365, n366, n367, n368, n369, n370, n371, n372,
         n373, n374, n375, n376, n377, n378, n379, n380, n381, n382, n383,
         n384, n385, n386, n387, n388, n389, n390, n391, n392, n393, n394,
         n395, n396, n397, n398, n399, n400, n401, n402, n404, n405, n406,
         n407, n408, n409, n410, n411, n412, n413, n414, n415, n416, n417,
         n418, n419, n420, n421, n422, n423, n424, n425, n426, n427, n428,
         n429, n430, n431, n432, n433, n434, n435, n436, n437, n438, n439,
         n440, n441, n442, n443, n444, n445, n446, n447, n448, n449, n450,
         n451, n452, n453, n454, n455, n456, n457, n458, n459, n460, n461,
         n462, n463, n464, n465, n466, n467, n468, n469, n470, n471, n472,
         n473, n474, n475, n476, n477, n478, n479, n480, n481, n482, n483,
         n484, n485, n486, n487, n488, n489, n490, n491, n492, n493, n494,
         n495, n496, n497, n498, n499, n500, n501, n502, n503, n504, n505,
         n506, n507, n508, n509, n510, n511, n512, n513, n514, n515, n516,
         n517, n518, n519, n520, n521, n522, n523, n524, n525, n526, n527,
         n528, n529, n530, n531, n532, n533, n534, n535, n536, n537, n538,
         n539, n540, n541, n542, n543, n544, n545, n546, n547, n548, n549,
         n550, n551, n552, n553, n554, n555, n556, n557, n558, n559, n560,
         n561, n562, n563, n564, n565, n566, n567, n568, n569, n570, n571,
         n572, n573, n574, n575, n576, n577, n578, n579, n580, n581, n582,
         n583, n584, n585, n586, n587, n588, n589, n590, n591, n592, n593,
         n594, n595, n596, n597, n598, n599, n600, n601, n602, n603, n604,
         n605, n606, n607, n608, n609, n610, n611, n612, n613, n614, n615,
         n616, n617, n618, n619, n620, n621, n622, n623, n624, n625, n626,
         n627, n628, n629, n630, n631, n632, n633, n634, n635, n636, n637,
         n638, n639, n640, n641, n642, n643, n644, n645, n646, n647, n648,
         n649, n650, n651, n652, n653, n654, n655, n656, n657, n658, n659,
         n660, n661, n662, n663, n664, n665, n666, n667, n668, n669, n670,
         n671, n672, n673, n674, n675, n676, n677, n678, n679, n680, n681,
         n682, n683, n684, n685, n686, n687, n688, n689, n690, n691, n692,
         n693, n694, n695, n696, n697, n698, n699, n700, n701, n702, n703,
         n704, n705, n706, n707, n708, n709, n710, n711, n712, n713, n714,
         n715, n716, n717, n718, n719, n720, n721, n722, n723, n724, n725,
         n726, n727, n728, n729, n730, n731, n732, n733, n734, n735, n736,
         n737, n738, n739, n740, n741, n742, n743, n744, n745, n746, n747,
         n748, n749, n750, n751, n752, n753, n754, n755, n756, n757, n758,
         n759, n760, n761, n762, n763, n764, n765, n766, n767, n768, n769,
         n770, n771, n772, n773, n774, n775, n776, n777, n778, n779, n780,
         n781, n782, n783, n784, n785, n786, n787, n788, n789, n790, n791,
         n792, n793, n794, n795, n796, n797, n798, n799, n800, n801, n802,
         n803, n804, n805, n806, n807, n808, n809, n810, n811, n812, n813,
         n814, n815, n816, n817, n818, n819, n820, n821, n822, n823, n824,
         n825, n826, n827, n828, n829, n830, n831, n832, n833, n834, n835,
         n836, n837, n838, n839, n840, n841, n842, n843, n844, n845, n846,
         n847, n848, n849, n850, n851, n852, n853, n854, n855, n856, n857,
         n858, n859, n860, n861, n862, n863, n864, n865, n866, n867;
  wire   [2:0] sppr;
  wire   [2:0] spr;
  wire   [7:0] mosi_data;
  wire   [1:0] spi_mode;
  wire   [7:0] u_apb_SPI_DR;
  wire   [4:3] u_apb_SPI_CR_2;
  wire   [7:5] u_apb_SPI_CR_1;
  wire   [1:0] u_apb_state;
  wire   [11:0] u_baud_count_s;
  wire   [7:0] u_shift_shift_register;
  wire   [7:0] u_shift_temp_reg;
  wire   [3:0] u_shift_rx_count;
  wire   [3:0] u_shift_tx_count;

  fdef2a3 u_apb_state_reg_0_ ( .D(n401), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(u_apb_state[0]) );
  fdef2a3 u_apb_SPI_BR_reg_6_ ( .D(n399), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(sppr[2]) );
  fdef2a3 u_apb_SPI_BR_reg_5_ ( .D(n398), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(sppr[1]) );
  fdef2a3 u_apb_SPI_BR_reg_2_ ( .D(n396), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(spr[2]) );
  fdef2a3 u_apb_SPI_CR_2_reg_0_ ( .D(n394), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_apb_SPI_CR_2_0) );
  fdef2a3 u_apb_SPI_CR_2_reg_4_ ( .D(n393), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_apb_SPI_CR_2[4]) );
  fdef2a3 u_apb_SPI_CR_2_reg_3_ ( .D(n392), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_apb_SPI_CR_2[3]) );
  fdef2a3 u_apb_SPI_CR_2_reg_1_ ( .D(n391), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(spiswai) );
  fdef2a3 u_apb_SPI_CR_1_reg_7_ ( .D(n389), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_apb_SPI_CR_1[7]) );
  fdef2a3 u_apb_SPI_CR_1_reg_6_ ( .D(n388), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_apb_SPI_CR_1[6]) );
  fdef2a3 u_apb_spi_mode_o_reg_0_ ( .D(n402), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(spi_mode[0]) );
  fdef2a3 u_apb_spi_mode_o_reg_1_ ( .D(u_apb_next_mode_1_), .E(1'b1), .CLK(
        PCLK), .CLR(PRESET_n), .Q(spi_mode[1]) );
  fdef2a3 u_apb_SPI_CR_1_reg_5_ ( .D(n387), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_apb_SPI_CR_1[5]) );
  fdef2a3 u_apb_SPI_CR_1_reg_4_ ( .D(n386), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(mstr) );
  fdef2a3 u_apb_SPI_CR_1_reg_1_ ( .D(n384), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_apb_SPI_CR_1_1) );
  fdef2a3 u_apb_tx_pending_reg ( .D(n383), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), .Q(u_apb_tx_pending) );
  fdef2a3 u_baud_count_s_reg_0_ ( .D(u_baud_N85), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[0]) );
  fdef2a3 u_baud_count_s_reg_1_ ( .D(u_baud_N86), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[1]) );
  fdef2a3 u_baud_count_s_reg_2_ ( .D(u_baud_N87), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[2]) );
  fdef2a3 u_baud_count_s_reg_3_ ( .D(u_baud_N88), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[3]) );
  fdef2a3 u_baud_count_s_reg_4_ ( .D(u_baud_N89), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[4]) );
  fdef2a3 u_baud_count_s_reg_5_ ( .D(u_baud_N90), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[5]) );
  fdef2a3 u_baud_count_s_reg_6_ ( .D(u_baud_N91), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[6]) );
  fdef2a3 u_baud_count_s_reg_7_ ( .D(u_baud_N92), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[7]) );
  fdef2a3 u_baud_count_s_reg_8_ ( .D(u_baud_N93), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[8]) );
  fdef2a3 u_baud_count_s_reg_10_ ( .D(u_baud_N95), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[10]) );
  fdef2a3 u_baud_count_s_reg_11_ ( .D(u_baud_N96), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[11]) );
  fdef2a3 u_baud_phase_s_reg ( .D(n382), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(u_baud_phase_s) );
  fdef2a3 u_baud_mosi_send_sclk_o_reg ( .D(u_baud_N101), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(tx_sclk) );
  fdef2a3 u_baud_mosi_send_sclk0_o_reg ( .D(u_baud_N100), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(tx_sclk0) );
  fdef2a3 u_baud_miso_receive_sclk_o_reg ( .D(u_baud_N99), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), .Q(rx_sclk) );
  fdef2a3 u_baud_miso_receive_sclk0_o_reg ( .D(u_baud_N84), .E(1'b1), .CLK(
        PCLK), .CLR(PRESET_n), .Q(rx_sclk0) );
  fdef2a3 u_ss_rcv_s_reg ( .D(u_ss_N76), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(u_ss_rcv_s) );
  fdef2a3 u_ss_receive_data_o_reg ( .D(u_ss_rcv_s), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(receive_data) );
  fdef2a3 u_shift_rx_count_reg_3_ ( .D(n361), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_rx_count[3]) );
  fdef2a3 u_shift_rx_count_reg_0_ ( .D(n364), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_rx_count[0]) );
  fdef2a3 u_shift_rx_count_reg_1_ ( .D(n363), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_rx_count[1]) );
  fdef2a3 u_shift_rx_count_reg_2_ ( .D(n362), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_rx_count[2]) );
  fdef2a3 u_shift_temp_reg_reg_0_ ( .D(n380), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_temp_reg[0]) );
  fdef2a3 u_apb_SPI_DR_reg_0_ ( .D(n372), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(u_apb_SPI_DR[0]) );
  fdef2a3 u_shift_temp_reg_reg_1_ ( .D(n379), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_temp_reg[1]) );
  fdef2a3 u_apb_SPI_DR_reg_1_ ( .D(n371), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(u_apb_SPI_DR[1]) );
  fdef2a3 u_shift_temp_reg_reg_2_ ( .D(n378), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_temp_reg[2]) );
  fdef2a3 u_apb_SPI_DR_reg_2_ ( .D(n370), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(u_apb_SPI_DR[2]) );
  fdef2a3 u_shift_temp_reg_reg_3_ ( .D(n377), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_temp_reg[3]) );
  fdef2a3 u_shift_temp_reg_reg_4_ ( .D(n376), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_temp_reg[4]) );
  fdef2a3 u_apb_SPI_DR_reg_4_ ( .D(n368), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(u_apb_SPI_DR[4]) );
  fdef2a3 u_shift_temp_reg_reg_5_ ( .D(n375), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_temp_reg[5]) );
  fdef2a3 u_apb_SPI_DR_reg_5_ ( .D(n367), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(u_apb_SPI_DR[5]) );
  fdef2a3 u_shift_temp_reg_reg_6_ ( .D(n374), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_temp_reg[6]) );
  fdef2a3 u_apb_SPI_DR_reg_6_ ( .D(n366), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(u_apb_SPI_DR[6]) );
  fdef2a3 u_shift_temp_reg_reg_7_ ( .D(n373), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_temp_reg[7]) );
  fdef2a3 u_apb_SPI_DR_reg_7_ ( .D(n365), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(u_apb_SPI_DR[7]) );
  fdef2a3 u_shift_tx_count_reg_3_ ( .D(n357), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_tx_count[3]) );
  fdef2a3 u_shift_tx_count_reg_0_ ( .D(n360), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_tx_count[0]) );
  fdef2a3 u_shift_tx_count_reg_1_ ( .D(n359), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_tx_count[1]) );
  fdef2a3 u_shift_tx_count_reg_2_ ( .D(n358), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_shift_tx_count[2]) );
  fdef2a3 u_ss_count_s_reg_0_ ( .D(n352), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(n351) );
  fdef2a3 u_ss_count_s_reg_1_ ( .D(n350), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(n349) );
  fdef2a3 u_ss_count_s_reg_2_ ( .D(n348), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(n347) );
  fdef2a3 u_ss_count_s_reg_3_ ( .D(n346), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(n345) );
  fdef2a3 u_ss_count_s_reg_4_ ( .D(n344), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(n343) );
  fdef2a3 u_ss_count_s_reg_5_ ( .D(n342), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(n341) );
  fdef2a3 u_ss_count_s_reg_6_ ( .D(n340), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(n339) );
  fdef2a3 u_ss_count_s_reg_7_ ( .D(n338), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(n337) );
  fdef2a3 u_ss_count_s_reg_8_ ( .D(n336), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(n335) );
  fdef2a3 u_ss_count_s_reg_9_ ( .D(n334), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(n333) );
  fdef2a3 u_ss_count_s_reg_10_ ( .D(n332), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), .Q(n331) );
  fdef2a3 u_ss_count_s_reg_11_ ( .D(n330), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), .Q(n329) );
  fdef2a3 u_ss_count_s_reg_12_ ( .D(n328), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), .Q(n327) );
  fdef2a3 u_ss_count_s_reg_13_ ( .D(n326), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), .Q(n325) );
  fdef2a3 u_ss_count_s_reg_14_ ( .D(n324), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), .Q(n323) );
  fdef2a3 u_ss_count_s_reg_15_ ( .D(n322), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), .Q(n321) );
  fdef2a3 u_apb_mosi_data_o_reg_0_ ( .D(n320), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(mosi_data[0]) );
  fdef2a3 u_apb_mosi_data_o_reg_1_ ( .D(n319), .E(1'b1), .CLK(PCLK), .CLR(n865), .Q(mosi_data[1]) );
  fdef2a3 u_apb_mosi_data_o_reg_2_ ( .D(n318), .E(1'b1), .CLK(PCLK), .CLR(n865), .Q(mosi_data[2]) );
  fdef2a3 u_apb_mosi_data_o_reg_3_ ( .D(n317), .E(1'b1), .CLK(PCLK), .CLR(n865), .Q(mosi_data[3]) );
  fdef2a3 u_apb_mosi_data_o_reg_4_ ( .D(n316), .E(1'b1), .CLK(PCLK), .CLR(n865), .Q(mosi_data[4]) );
  fdef2a3 u_apb_mosi_data_o_reg_5_ ( .D(n315), .E(1'b1), .CLK(PCLK), .CLR(n865), .Q(mosi_data[5]) );
  fdef2a3 u_apb_mosi_data_o_reg_6_ ( .D(n314), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(mosi_data[6]) );
  fdef2a3 u_apb_mosi_data_o_reg_7_ ( .D(n313), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(mosi_data[7]) );
  fdef2a3 u_shift_shift_register_reg_0_ ( .D(n312), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(u_shift_shift_register[0]) );
  fdef2a3 u_shift_shift_register_reg_1_ ( .D(n311), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(u_shift_shift_register[1]) );
  fdef2a3 u_shift_shift_register_reg_2_ ( .D(n310), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(u_shift_shift_register[2]) );
  fdef2a3 u_shift_shift_register_reg_3_ ( .D(n309), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(u_shift_shift_register[3]) );
  fdef2a3 u_shift_shift_register_reg_4_ ( .D(n308), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(u_shift_shift_register[4]) );
  fdef2a3 u_shift_shift_register_reg_5_ ( .D(n307), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(u_shift_shift_register[5]) );
  fdef2a3 u_shift_shift_register_reg_6_ ( .D(n306), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(u_shift_shift_register[6]) );
  fdef2a3 u_shift_shift_register_reg_7_ ( .D(n305), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(u_shift_shift_register[7]) );
  fdef2a6 u_apb_state_reg_1_ ( .D(u_apb_next_state_1_), .E(1'b1), .CLK(PCLK), 
        .CLR(PRESET_n), .Q(u_apb_state[1]) );
  fdef2a6 u_apb_SPI_BR_reg_4_ ( .D(n397), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(sppr[0]) );
  fdef2a6 u_apb_SPI_CR_1_reg_3_ ( .D(n385), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(cpol) );
  fdef2a6 u_baud_count_s_reg_9_ ( .D(u_baud_N94), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(u_baud_count_s[9]) );
  fdef2a6 u_apb_SPI_DR_reg_3_ ( .D(n369), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(u_apb_SPI_DR[3]) );
  fdef2a6 u_shift_mosi_o_reg ( .D(n381), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(mosi_o) );
  fdef2a6 u_ss_ss_o_reg ( .D(n354), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), .Q(
        n353) );
  fdef2a3 u_apb_SPI_CR_1_reg_0_ ( .D(n390), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(lsbfe) );
  fdef2a3 u_apb_send_data_o_reg ( .D(u_apb_start), .E(1'b1), .CLK(PCLK), .CLR(
        PRESET_n), .Q(send_data) );
  fdef2a6 u_apb_SPI_BR_reg_0_ ( .D(n400), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(spr[0]) );
  fdef2a3 u_apb_SPI_CR_1_reg_2_ ( .D(n867), .E(n866), .CLK(PCLK), .CLR(
        PRESET_n), .Q(n355) );
  fdef2a6 u_apb_SPI_BR_reg_1_ ( .D(n395), .E(1'b1), .CLK(PCLK), .CLR(PRESET_n), 
        .Q(spr[1]) );
  and2a3 U447 ( .A(n778), .B(n652), .Y(n804) );
  ao1f6 U448 ( .A(n414), .B(n744), .C(n413), .Y(n625) );
  oa1f3 U449 ( .A(n440), .B(n412), .C(n411), .Y(n744) );
  ao1f6 U450 ( .A(send_data), .B(n503), .C(n680), .Y(n715) );
  inv1a3 U451 ( .A(send_data), .Y(n539) );
  ao1f3 U452 ( .A(n335), .B(n479), .C(n478), .Y(n481) );
  ao1f3 U453 ( .A(n486), .B(n485), .C(n495), .Y(n487) );
  inv1a3 U454 ( .A(spr[0]), .Y(n448) );
  and2a3 U455 ( .A(spr[0]), .B(n410), .Y(n465) );
  ao1f3 U456 ( .A(n409), .B(n465), .C(n427), .Y(n748) );
  inv1a2 U457 ( .A(n404), .Y(n442) );
  and2a3 U458 ( .A(spr[2]), .B(n441), .Y(n404) );
  inv1a2 U459 ( .A(sppr[0]), .Y(n824) );
  inv1a2 U460 ( .A(sppr[1]), .Y(n405) );
  and2a3 U461 ( .A(sppr[0]), .B(sppr[1]), .Y(n407) );
  oa1f3 U462 ( .A(n824), .B(n405), .C(n407), .Y(n453) );
  inv1a2 U463 ( .A(spr[1]), .Y(n433) );
  and2a3 U464 ( .A(n448), .B(n433), .Y(n406) );
  and2a3 U465 ( .A(n453), .B(n406), .Y(n409) );
  and2a3 U466 ( .A(n407), .B(sppr[2]), .Y(n436) );
  inv1a2 U467 ( .A(n436), .Y(n422) );
  ao1f2 U468 ( .A(n407), .B(sppr[2]), .C(n422), .Y(n408) );
  inv1a2 U469 ( .A(n408), .Y(n417) );
  and2a3 U470 ( .A(spr[0]), .B(spr[1]), .Y(n418) );
  oa1f2 U471 ( .A(n448), .B(n433), .C(n418), .Y(n416) );
  inv1a3 U472 ( .A(n416), .Y(n420) );
  mx2a2 U473 ( .D0(n824), .D1(n417), .S(n420), .Y(n410) );
  oa1f3 U474 ( .A(spr[0]), .B(spr[1]), .C(spr[2]), .Y(n427) );
  or3a2 U475 ( .A(spr[2]), .B(spr[0]), .C(spr[1]), .Y(n423) );
  or2a6 U476 ( .A(sppr[0]), .B(n423), .Y(n615) );
  and2a3 U477 ( .A(n748), .B(n615), .Y(n414) );
  and2a3 U478 ( .A(n410), .B(n448), .Y(n440) );
  inv1a2 U479 ( .A(spr[2]), .Y(n412) );
  and2a3 U480 ( .A(n427), .B(n453), .Y(n426) );
  and2a3 U481 ( .A(n426), .B(spr[0]), .Y(n411) );
  and2a3 U482 ( .A(n748), .B(n744), .Y(n747) );
  and2a3 U483 ( .A(n747), .B(n615), .Y(n456) );
  inv1a2 U484 ( .A(n456), .Y(n413) );
  inv1a3 U485 ( .A(n615), .Y(n749) );
  xor2a6 U486 ( .A(n749), .B(n748), .Y(n471) );
  and2a3 U487 ( .A(n341), .B(n471), .Y(n415) );
  oa1f3 U488 ( .A(n339), .B(n625), .C(n415), .Y(n496) );
  and2a3 U489 ( .A(spr[1]), .B(n448), .Y(n464) );
  and2a3 U490 ( .A(n417), .B(n416), .Y(n441) );
  inv1a3 U491 ( .A(n427), .Y(n419) );
  and2a3 U492 ( .A(spr[2]), .B(n418), .Y(n466) );
  inv1a3 U493 ( .A(n466), .Y(n765) );
  and2a3 U494 ( .A(n419), .B(n765), .Y(n435) );
  and3a3 U495 ( .A(n435), .B(n824), .C(n420), .Y(n421) );
  oa1f3 U496 ( .A(n441), .B(n427), .C(n421), .Y(n430) );
  or2a6 U497 ( .A(n423), .B(n422), .Y(n424) );
  ao1f3 U498 ( .A(n448), .B(n430), .C(n424), .Y(n425) );
  oa1f3 U499 ( .A(n426), .B(n464), .C(n425), .Y(n746) );
  and2a3 U500 ( .A(n456), .B(n746), .Y(n619) );
  and2a3 U501 ( .A(n453), .B(n435), .Y(n437) );
  inv1a3 U502 ( .A(n437), .Y(n444) );
  and2a3 U503 ( .A(n427), .B(n436), .Y(n431) );
  ao1f2 U504 ( .A(n431), .B(spr[1]), .C(spr[0]), .Y(n428) );
  ao1a6 U505 ( .A(spr[1]), .B(n444), .C(n428), .Y(n429) );
  ao1f3 U506 ( .A(spr[0]), .B(n430), .C(n429), .Y(n738) );
  inv1a3 U507 ( .A(n738), .Y(n725) );
  and2a3 U508 ( .A(n619), .B(n725), .Y(n460) );
  ao1f2 U509 ( .A(n431), .B(n433), .C(n448), .Y(n432) );
  oa1f3 U510 ( .A(n444), .B(n433), .C(n432), .Y(n434) );
  oa1f3 U511 ( .A(n465), .B(n435), .C(n434), .Y(n726) );
  and2a6 U512 ( .A(n460), .B(n726), .Y(n459) );
  and2a3 U513 ( .A(n436), .B(n435), .Y(n463) );
  inv1a3 U514 ( .A(n463), .Y(n449) );
  ao1f2 U515 ( .A(n437), .B(spr[1]), .C(spr[0]), .Y(n438) );
  oa1f2 U516 ( .A(spr[1]), .B(n449), .C(n438), .Y(n439) );
  oa1f3 U517 ( .A(spr[2]), .B(n440), .C(n439), .Y(n727) );
  and2a3 U518 ( .A(n459), .B(n727), .Y(n446) );
  ao1f3 U519 ( .A(sppr[0]), .B(n765), .C(n442), .Y(n447) );
  ao1f2 U520 ( .A(n463), .B(spr[1]), .C(n448), .Y(n443) );
  oa1f2 U521 ( .A(spr[1]), .B(n444), .C(n443), .Y(n445) );
  oa1f3 U522 ( .A(spr[0]), .B(n447), .C(n445), .Y(n733) );
  and2a3 U523 ( .A(n446), .B(n733), .Y(n646) );
  inv1a3 U524 ( .A(n646), .Y(n454) );
  or2a6 U525 ( .A(n446), .B(n733), .Y(n627) );
  and2a3 U526 ( .A(n454), .B(n627), .Y(n468) );
  inv1a3 U527 ( .A(n468), .Y(n651) );
  inv1a3 U528 ( .A(n447), .Y(n451) );
  or3a2 U529 ( .A(n449), .B(spr[1]), .C(n448), .Y(n450) );
  ao1f2 U530 ( .A(n451), .B(spr[0]), .C(n450), .Y(n452) );
  oa1f3 U531 ( .A(n453), .B(n466), .C(n452), .Y(n728) );
  xor2a2 U532 ( .A(n454), .B(n728), .Y(n488) );
  and2a3 U533 ( .A(n327), .B(n488), .Y(n455) );
  oa1f3 U534 ( .A(n329), .B(n651), .C(n455), .Y(n495) );
  xor2a6 U535 ( .A(n619), .B(n738), .Y(n479) );
  xor2a6 U536 ( .A(n456), .B(n746), .Y(n641) );
  inv1a3 U537 ( .A(n641), .Y(n457) );
  and2a3 U538 ( .A(n337), .B(n457), .Y(n458) );
  oa1f3 U539 ( .A(n335), .B(n479), .C(n458), .Y(n475) );
  inv1a3 U540 ( .A(n727), .Y(n742) );
  xor2a6 U541 ( .A(n459), .B(n742), .Y(n484) );
  inv1a3 U542 ( .A(n726), .Y(n735) );
  xor2a6 U543 ( .A(n460), .B(n735), .Y(n469) );
  and2a3 U544 ( .A(n333), .B(n469), .Y(n461) );
  oa1f3 U545 ( .A(n331), .B(n484), .C(n461), .Y(n480) );
  or2a6 U546 ( .A(n351), .B(n349), .Y(n687) );
  or2a6 U547 ( .A(n687), .B(n347), .Y(n690) );
  or2a6 U548 ( .A(n690), .B(n345), .Y(n701) );
  oa1f2 U549 ( .A(n343), .B(n615), .C(n701), .Y(n462) );
  oa1f2 U550 ( .A(spiswai), .B(spi_mode[0]), .C(spi_mode[1]), .Y(n839) );
  and2a3 U551 ( .A(n839), .B(mstr), .Y(n680) );
  and2a3 U552 ( .A(n680), .B(n539), .Y(n501) );
  and4a3 U553 ( .A(n475), .B(n480), .C(n462), .D(n501), .Y(n494) );
  inv1a2 U554 ( .A(n325), .Y(n679) );
  and2a3 U555 ( .A(n646), .B(n728), .Y(n467) );
  and2a3 U556 ( .A(n464), .B(n463), .Y(n763) );
  oa1f3 U557 ( .A(n466), .B(n465), .C(n763), .Y(n729) );
  xor2a6 U558 ( .A(n467), .B(n729), .Y(n491) );
  inv1a2 U559 ( .A(n329), .Y(n678) );
  and2a3 U560 ( .A(n468), .B(n678), .Y(n486) );
  inv1a3 U561 ( .A(n469), .Y(n470) );
  inv1a2 U562 ( .A(n333), .Y(n677) );
  and2a3 U563 ( .A(n470), .B(n677), .Y(n482) );
  inv1a2 U564 ( .A(n337), .Y(n676) );
  and2a3 U565 ( .A(n641), .B(n676), .Y(n477) );
  inv1a2 U566 ( .A(n343), .Y(n674) );
  and2a3 U567 ( .A(n749), .B(n674), .Y(n473) );
  inv1a3 U568 ( .A(n471), .Y(n635) );
  inv1a2 U569 ( .A(n341), .Y(n862) );
  and2a3 U570 ( .A(n635), .B(n862), .Y(n472) );
  ao1f2 U571 ( .A(n473), .B(n472), .C(n496), .Y(n474) );
  ao1f2 U572 ( .A(n339), .B(n625), .C(n474), .Y(n476) );
  ao1f2 U573 ( .A(n477), .B(n476), .C(n475), .Y(n478) );
  ao1f3 U574 ( .A(n482), .B(n481), .C(n480), .Y(n483) );
  ao1f2 U575 ( .A(n331), .B(n484), .C(n483), .Y(n485) );
  ao1f6 U576 ( .A(n327), .B(n488), .C(n487), .Y(n489) );
  fac2a3 U577 ( .A(n491), .B(n679), .CI(n489), .CO(n490) );
  and3a3 U578 ( .A(n321), .B(n323), .C(n490), .Y(n503) );
  ao1f3 U579 ( .A(n679), .B(n491), .C(n503), .Y(n492) );
  inv1a3 U580 ( .A(n492), .Y(n493) );
  and4a3 U581 ( .A(n496), .B(n495), .C(n494), .D(n493), .Y(u_ss_N76) );
  inv1a2 U582 ( .A(u_shift_rx_count[0]), .Y(n848) );
  xor2a2 U583 ( .A(n355), .B(cpol), .Y(n802) );
  inv1a3 U584 ( .A(rx_sclk), .Y(n497) );
  oa1f3 U585 ( .A(n802), .B(n497), .C(u_shift_rx_count[3]), .Y(n498) );
  ao1f3 U586 ( .A(rx_sclk0), .B(n802), .C(n498), .Y(n847) );
  or2a6 U587 ( .A(n848), .B(n847), .Y(n850) );
  inv1a3 U588 ( .A(n850), .Y(n499) );
  and2a3 U589 ( .A(u_shift_rx_count[1]), .B(n499), .Y(n542) );
  ao1f3 U590 ( .A(u_shift_rx_count[2]), .B(n542), .C(n539), .Y(n500) );
  oa1f2 U591 ( .A(u_shift_rx_count[2]), .B(n542), .C(n500), .Y(n362) );
  inv1a2 U592 ( .A(u_apb_state[1]), .Y(n502) );
  or2a6 U593 ( .A(n502), .B(u_apb_state[0]), .Y(n843) );
  inv1a3 U594 ( .A(n843), .Y(PREADY_o) );
  and2a3 U595 ( .A(PREADY_o), .B(PWRITE_i), .Y(n717) );
  inv1a3 U596 ( .A(PADDR_i[2]), .Y(n581) );
  inv1a3 U597 ( .A(PADDR_i[0]), .Y(n603) );
  inv1a3 U598 ( .A(PADDR_i[1]), .Y(n602) );
  and3a3 U599 ( .A(n581), .B(n603), .C(n602), .Y(n833) );
  and2a3 U600 ( .A(n717), .B(n833), .Y(n866) );
  inv1a2 U601 ( .A(n353), .Y(ss_o) );
  and3a3 U602 ( .A(n501), .B(u_apb_tx_pending), .C(ss_o), .Y(u_apb_start) );
  xor2a2 U603 ( .A(cpol), .B(u_baud_phase_s), .Y(sclk_o) );
  and4a3 U604 ( .A(u_apb_state[0]), .B(PENABLE_i), .C(PSEL_i), .D(n502), .Y(
        u_apb_next_state_1_) );
  inv1a6 U605 ( .A(n715), .Y(n322) );
  inv1a3 U606 ( .A(PRESET_n), .Y(n504) );
  inv1a3 U607 ( .A(n504), .Y(n865) );
  inv1a3 U608 ( .A(u_shift_temp_reg[0]), .Y(n507) );
  xor2a2 U609 ( .A(n848), .B(lsbfe), .Y(n533) );
  xor2a2 U610 ( .A(lsbfe), .B(u_shift_rx_count[1]), .Y(n528) );
  inv1a3 U611 ( .A(n528), .Y(n521) );
  inv1a2 U612 ( .A(u_shift_rx_count[2]), .Y(n541) );
  xor2a2 U613 ( .A(n541), .B(lsbfe), .Y(n511) );
  or2a6 U614 ( .A(n847), .B(n511), .Y(n527) );
  or3a2 U615 ( .A(n533), .B(n521), .C(n527), .Y(n506) );
  ao1f3 U616 ( .A(miso_i), .B(n506), .C(n539), .Y(n505) );
  oa1f3 U617 ( .A(n507), .B(n506), .C(n505), .Y(n380) );
  inv1a3 U618 ( .A(u_shift_temp_reg[1]), .Y(n510) );
  inv1a3 U619 ( .A(n533), .Y(n529) );
  or3a2 U620 ( .A(n529), .B(n521), .C(n527), .Y(n509) );
  ao1f3 U621 ( .A(miso_i), .B(n509), .C(n539), .Y(n508) );
  oa1f3 U622 ( .A(n510), .B(n509), .C(n508), .Y(n379) );
  inv1a3 U623 ( .A(PWDATA_i[2]), .Y(n867) );
  inv1a3 U624 ( .A(u_shift_temp_reg[7]), .Y(n591) );
  inv1a3 U625 ( .A(n511), .Y(n512) );
  or2a6 U626 ( .A(n512), .B(n847), .Y(n520) );
  or3a2 U627 ( .A(n529), .B(n528), .C(n520), .Y(n514) );
  ao1f3 U628 ( .A(miso_i), .B(n514), .C(n539), .Y(n513) );
  oa1f3 U629 ( .A(n591), .B(n514), .C(n513), .Y(n373) );
  inv1a3 U630 ( .A(u_shift_temp_reg[5]), .Y(n594) );
  or3a2 U631 ( .A(n529), .B(n521), .C(n520), .Y(n516) );
  ao1f3 U632 ( .A(miso_i), .B(n516), .C(n539), .Y(n515) );
  oa1f3 U633 ( .A(n594), .B(n516), .C(n515), .Y(n375) );
  inv1a3 U634 ( .A(u_shift_temp_reg[6]), .Y(n519) );
  or3a2 U635 ( .A(n528), .B(n533), .C(n520), .Y(n518) );
  ao1f3 U636 ( .A(miso_i), .B(n518), .C(n539), .Y(n517) );
  oa1f3 U637 ( .A(n519), .B(n518), .C(n517), .Y(n374) );
  inv1a3 U638 ( .A(u_shift_temp_reg[4]), .Y(n524) );
  or3a2 U639 ( .A(n533), .B(n521), .C(n520), .Y(n523) );
  ao1f3 U640 ( .A(miso_i), .B(n523), .C(n539), .Y(n522) );
  oa1f3 U641 ( .A(n524), .B(n523), .C(n522), .Y(n376) );
  inv1a2 U642 ( .A(u_shift_rx_count[1]), .Y(n526) );
  or2a6 U643 ( .A(send_data), .B(n542), .Y(n525) );
  oa1f3 U644 ( .A(n526), .B(n850), .C(n525), .Y(n363) );
  inv1a3 U645 ( .A(u_shift_temp_reg[3]), .Y(n597) );
  or2a6 U646 ( .A(n528), .B(n527), .Y(n532) );
  or2a6 U647 ( .A(n529), .B(n532), .Y(n531) );
  ao1f3 U648 ( .A(miso_i), .B(n531), .C(n539), .Y(n530) );
  oa1f3 U649 ( .A(n597), .B(n531), .C(n530), .Y(n377) );
  inv1a3 U650 ( .A(u_shift_temp_reg[2]), .Y(n614) );
  or2a6 U651 ( .A(n533), .B(n532), .Y(n535) );
  ao1f3 U652 ( .A(miso_i), .B(n535), .C(n539), .Y(n534) );
  oa1f3 U653 ( .A(n614), .B(n535), .C(n534), .Y(n378) );
  inv1a3 U654 ( .A(n802), .Y(n805) );
  or2a6 U655 ( .A(n802), .B(tx_sclk0), .Y(n536) );
  ao1f3 U656 ( .A(tx_sclk), .B(n805), .C(n536), .Y(n537) );
  or3a2 U657 ( .A(u_shift_tx_count[3]), .B(ss_o), .C(n537), .Y(n721) );
  inv1a2 U658 ( .A(u_shift_tx_count[0]), .Y(n852) );
  ao1f3 U659 ( .A(n721), .B(n852), .C(n539), .Y(n851) );
  inv1a2 U660 ( .A(u_shift_tx_count[1]), .Y(n720) );
  and2a3 U661 ( .A(n539), .B(n721), .Y(n853) );
  or2a6 U662 ( .A(n852), .B(send_data), .Y(n719) );
  or3a2 U663 ( .A(u_shift_tx_count[1]), .B(n853), .C(n719), .Y(n538) );
  ao1f3 U664 ( .A(n851), .B(n720), .C(n538), .Y(n359) );
  ao1f3 U665 ( .A(u_shift_rx_count[3]), .B(n542), .C(n539), .Y(n540) );
  oa1f3 U666 ( .A(n542), .B(n541), .C(n540), .Y(n361) );
  xor2a2 U667 ( .A(n720), .B(lsbfe), .Y(n550) );
  inv1a3 U668 ( .A(n550), .Y(n545) );
  mx2a3 U669 ( .D0(u_shift_shift_register[7]), .D1(u_shift_shift_register[5]), 
        .S(n545), .Y(n544) );
  mx2a3 U670 ( .D0(u_shift_shift_register[3]), .D1(u_shift_shift_register[1]), 
        .S(n545), .Y(n543) );
  xor2a2 U671 ( .A(lsbfe), .B(u_shift_tx_count[2]), .Y(n547) );
  mx2a3 U672 ( .D0(n544), .D1(n543), .S(n547), .Y(n555) );
  xor2a2 U673 ( .A(lsbfe), .B(u_shift_tx_count[0]), .Y(n554) );
  mx2a3 U674 ( .D0(u_shift_shift_register[4]), .D1(u_shift_shift_register[0]), 
        .S(n547), .Y(n551) );
  inv1a3 U675 ( .A(u_shift_shift_register[6]), .Y(n548) );
  oa1f3 U676 ( .A(n547), .B(u_shift_shift_register[2]), .C(n545), .Y(n546) );
  ao1f3 U677 ( .A(n548), .B(n547), .C(n546), .Y(n549) );
  ao1f3 U678 ( .A(n551), .B(n550), .C(n549), .Y(n552) );
  oa1f2 U679 ( .A(n554), .B(n552), .C(send_data), .Y(n553) );
  ao1f3 U680 ( .A(n555), .B(n554), .C(n553), .Y(n560) );
  inv1a2 U681 ( .A(mosi_data[0]), .Y(n557) );
  and2a3 U682 ( .A(send_data), .B(n355), .Y(n855) );
  ao1f2 U683 ( .A(mosi_data[7]), .B(lsbfe), .C(n855), .Y(n556) );
  oa1f2 U684 ( .A(lsbfe), .B(n557), .C(n556), .Y(n558) );
  oa1f3 U685 ( .A(n853), .B(mosi_o), .C(n558), .Y(n559) );
  ao1f3 U686 ( .A(n560), .B(n853), .C(n559), .Y(n381) );
  inv1a2 U687 ( .A(u_apb_SPI_CR_1[5]), .Y(n565) );
  or4a3 U688 ( .A(u_apb_SPI_DR[0]), .B(u_apb_SPI_DR[1]), .C(u_apb_SPI_DR[2]), 
        .D(u_apb_SPI_DR[3]), .Y(n561) );
  or3a2 U689 ( .A(u_apb_SPI_DR[4]), .B(u_apb_SPI_DR[5]), .C(n561), .Y(n562) );
  or3a2 U690 ( .A(u_apb_SPI_DR[6]), .B(u_apb_SPI_DR[7]), .C(n562), .Y(n604) );
  inv1a3 U691 ( .A(u_apb_SPI_CR_1_1), .Y(n563) );
  and4a3 U692 ( .A(n563), .B(n353), .C(mstr), .D(u_apb_SPI_CR_2[4]), .Y(n817)
         );
  ao1f3 U693 ( .A(n604), .B(n817), .C(u_apb_SPI_CR_1[7]), .Y(n564) );
  ao1f3 U694 ( .A(n565), .B(n604), .C(n564), .Y(spi_interrupt_request_o) );
  inv1a2 U695 ( .A(u_apb_SPI_DR[0]), .Y(n571) );
  and2a3 U696 ( .A(PADDR_i[0]), .B(n602), .Y(n582) );
  and2a3 U697 ( .A(PADDR_i[2]), .B(n582), .Y(n831) );
  and2a3 U698 ( .A(n717), .B(n831), .Y(n845) );
  inv1a3 U699 ( .A(u_apb_start), .Y(n846) );
  inv1a3 U700 ( .A(n845), .Y(n566) );
  and2a3 U701 ( .A(n846), .B(n566), .Y(n568) );
  inv1a2 U702 ( .A(spi_mode[1]), .Y(n567) );
  and3a3 U703 ( .A(n568), .B(receive_data), .C(n567), .Y(n587) );
  or3a2 U704 ( .A(u_apb_start), .B(n845), .C(n587), .Y(n588) );
  and2a3 U705 ( .A(PWDATA_i[0]), .B(n845), .Y(n569) );
  oa1f3 U706 ( .A(n587), .B(u_shift_temp_reg[0]), .C(n569), .Y(n570) );
  ao1f3 U707 ( .A(n571), .B(n588), .C(n570), .Y(n372) );
  inv1a2 U708 ( .A(u_apb_SPI_DR[1]), .Y(n574) );
  and2a3 U709 ( .A(PWDATA_i[1]), .B(n845), .Y(n572) );
  oa1f3 U710 ( .A(n587), .B(u_shift_temp_reg[1]), .C(n572), .Y(n573) );
  ao1f3 U711 ( .A(n588), .B(n574), .C(n573), .Y(n371) );
  inv1a2 U712 ( .A(u_apb_SPI_DR[4]), .Y(n577) );
  and2a3 U713 ( .A(PWDATA_i[4]), .B(n845), .Y(n575) );
  oa1f3 U714 ( .A(n587), .B(u_shift_temp_reg[4]), .C(n575), .Y(n576) );
  ao1f3 U715 ( .A(n588), .B(n577), .C(n576), .Y(n368) );
  inv1a2 U716 ( .A(u_apb_SPI_DR[6]), .Y(n580) );
  and2a3 U717 ( .A(PWDATA_i[6]), .B(n845), .Y(n578) );
  oa1f3 U718 ( .A(n587), .B(u_shift_temp_reg[6]), .C(n578), .Y(n579) );
  ao1f3 U719 ( .A(n588), .B(n580), .C(n579), .Y(n366) );
  or3a2 U720 ( .A(PADDR_i[2]), .B(PADDR_i[0]), .C(n602), .Y(n829) );
  inv1a3 U721 ( .A(n829), .Y(n808) );
  and2a3 U722 ( .A(n582), .B(n581), .Y(n822) );
  and2a3 U723 ( .A(n822), .B(spiswai), .Y(n583) );
  oa1f2 U724 ( .A(n808), .B(spr[1]), .C(n583), .Y(n586) );
  and2a3 U725 ( .A(u_apb_SPI_DR[1]), .B(n831), .Y(n584) );
  oa1f3 U726 ( .A(u_apb_SPI_CR_1_1), .B(n833), .C(n584), .Y(n585) );
  or2a6 U727 ( .A(n843), .B(PWRITE_i), .Y(n807) );
  oa1f3 U728 ( .A(n586), .B(n585), .C(n807), .Y(PRDATA_o[1]) );
  inv1a3 U729 ( .A(n587), .Y(n613) );
  inv1a3 U730 ( .A(n588), .Y(n610) );
  and2a3 U731 ( .A(PWDATA_i[7]), .B(n845), .Y(n589) );
  oa1f2 U732 ( .A(u_apb_SPI_DR[7]), .B(n610), .C(n589), .Y(n590) );
  ao1f3 U733 ( .A(n591), .B(n613), .C(n590), .Y(n365) );
  and2a3 U734 ( .A(PWDATA_i[5]), .B(n845), .Y(n592) );
  oa1f3 U735 ( .A(u_apb_SPI_DR[5]), .B(n610), .C(n592), .Y(n593) );
  ao1f3 U736 ( .A(n594), .B(n613), .C(n593), .Y(n367) );
  and2a3 U737 ( .A(PWDATA_i[3]), .B(n845), .Y(n595) );
  oa1f3 U738 ( .A(u_apb_SPI_DR[3]), .B(n610), .C(n595), .Y(n596) );
  ao1f3 U739 ( .A(n597), .B(n613), .C(n596), .Y(n369) );
  and2a3 U740 ( .A(n808), .B(spr[0]), .Y(n598) );
  oa1f3 U741 ( .A(n822), .B(u_apb_SPI_CR_2_0), .C(n598), .Y(n601) );
  and2a3 U742 ( .A(n833), .B(lsbfe), .Y(n599) );
  oa1f3 U743 ( .A(n831), .B(u_apb_SPI_DR[0]), .C(n599), .Y(n600) );
  oa1f3 U744 ( .A(n601), .B(n600), .C(n807), .Y(PRDATA_o[0]) );
  or3a2 U745 ( .A(PADDR_i[2]), .B(n603), .C(n602), .Y(n836) );
  inv1a3 U746 ( .A(n836), .Y(n606) );
  inv1a3 U747 ( .A(n604), .Y(n835) );
  and2a3 U748 ( .A(n808), .B(sppr[1]), .Y(n605) );
  oa1f3 U749 ( .A(n606), .B(n835), .C(n605), .Y(n609) );
  and2a3 U750 ( .A(u_apb_SPI_DR[5]), .B(n831), .Y(n607) );
  oa1f3 U751 ( .A(n833), .B(u_apb_SPI_CR_1[5]), .C(n607), .Y(n608) );
  oa1f3 U752 ( .A(n609), .B(n608), .C(n807), .Y(PRDATA_o[5]) );
  and2a3 U753 ( .A(n610), .B(u_apb_SPI_DR[2]), .Y(n611) );
  oa1f3 U754 ( .A(n845), .B(PWDATA_i[2]), .C(n611), .Y(n612) );
  ao1f3 U755 ( .A(n614), .B(n613), .C(n612), .Y(n370) );
  and2a3 U756 ( .A(u_baud_count_s[1]), .B(u_baud_count_s[0]), .Y(n658) );
  and2a3 U757 ( .A(u_baud_count_s[2]), .B(n658), .Y(n664) );
  and2a3 U758 ( .A(u_baud_count_s[3]), .B(n664), .Y(n673) );
  and2a3 U759 ( .A(u_baud_count_s[4]), .B(n673), .Y(n668) );
  and2a3 U760 ( .A(u_baud_count_s[5]), .B(n668), .Y(n666) );
  and2a3 U761 ( .A(u_baud_count_s[6]), .B(n666), .Y(n660) );
  and2a3 U762 ( .A(u_baud_count_s[7]), .B(n660), .Y(n671) );
  and2a3 U763 ( .A(u_baud_count_s[8]), .B(n671), .Y(n662) );
  and2a3 U764 ( .A(u_baud_count_s[9]), .B(n662), .Y(n654) );
  and2a3 U765 ( .A(n839), .B(n353), .Y(n778) );
  inv1a2 U766 ( .A(u_baud_count_s[7]), .Y(n795) );
  inv1a2 U767 ( .A(u_baud_count_s[0]), .Y(n803) );
  and2a3 U768 ( .A(n749), .B(n803), .Y(n617) );
  and2a3 U769 ( .A(u_baud_count_s[0]), .B(n615), .Y(n780) );
  xor2a2 U770 ( .A(u_baud_count_s[6]), .B(n742), .Y(n629) );
  oa1f3 U771 ( .A(n735), .B(n629), .C(u_baud_count_s[10]), .Y(n616) );
  ao1f3 U772 ( .A(n617), .B(n780), .C(n616), .Y(n649) );
  inv1a3 U773 ( .A(u_baud_count_s[2]), .Y(n790) );
  or2a6 U774 ( .A(n619), .B(u_baud_count_s[4]), .Y(n618) );
  oa1f3 U775 ( .A(n725), .B(n618), .C(n629), .Y(n622) );
  xor2a2 U776 ( .A(u_baud_count_s[5]), .B(n735), .Y(n638) );
  inv1a3 U777 ( .A(n618), .Y(n620) );
  and2a3 U778 ( .A(n619), .B(u_baud_count_s[4]), .Y(n628) );
  ao1f3 U779 ( .A(n620), .B(n628), .C(n738), .Y(n621) );
  ao1f3 U780 ( .A(n622), .B(n638), .C(n621), .Y(n623) );
  oa1f3 U781 ( .A(n625), .B(n790), .C(n623), .Y(n624) );
  ao1f3 U782 ( .A(n790), .B(n625), .C(n624), .Y(n648) );
  inv1a3 U783 ( .A(u_baud_count_s[8]), .Y(n762) );
  inv1a3 U784 ( .A(n728), .Y(n731) );
  or2a6 U785 ( .A(u_baud_count_s[8]), .B(n731), .Y(n626) );
  ao1f3 U786 ( .A(n728), .B(n762), .C(n626), .Y(n645) );
  and2a3 U787 ( .A(u_baud_count_s[7]), .B(n627), .Y(n643) );
  ao1f3 U788 ( .A(n735), .B(n629), .C(n628), .Y(n637) );
  inv1a3 U789 ( .A(u_baud_count_s[9]), .Y(n632) );
  inv1a3 U790 ( .A(n729), .Y(n631) );
  and2a3 U791 ( .A(n728), .B(u_baud_count_s[8]), .Y(n630) );
  mulpa1b2 U792 ( .M(n632), .Z(u_baud_count_s[9]), .X0(n729), .X1(n631), .S(
        n630), .P(n633) );
  ao1f3 U793 ( .A(n635), .B(u_baud_count_s[1]), .C(n633), .Y(n634) );
  ao1a6 U794 ( .A(n635), .B(u_baud_count_s[1]), .C(n634), .Y(n636) );
  ao1a6 U795 ( .A(n638), .B(n637), .C(n636), .Y(n639) );
  oa1f3 U796 ( .A(n641), .B(u_baud_count_s[3]), .C(n639), .Y(n640) );
  ao1f3 U797 ( .A(n641), .B(u_baud_count_s[3]), .C(n640), .Y(n642) );
  oa1f3 U798 ( .A(n645), .B(n643), .C(n642), .Y(n644) );
  ao1f3 U799 ( .A(n646), .B(n645), .C(n644), .Y(n647) );
  or4a3 U800 ( .A(u_baud_count_s[11]), .B(n649), .C(n648), .D(n647), .Y(n650)
         );
  oa1f3 U801 ( .A(n651), .B(n795), .C(n650), .Y(n723) );
  inv1a3 U802 ( .A(n723), .Y(n652) );
  ao1f3 U803 ( .A(u_baud_count_s[10]), .B(n654), .C(n804), .Y(n653) );
  oa1f3 U804 ( .A(u_baud_count_s[10]), .B(n654), .C(n653), .Y(u_baud_N95) );
  and2a3 U805 ( .A(u_baud_count_s[10]), .B(n654), .Y(n656) );
  ao1f3 U806 ( .A(u_baud_count_s[11]), .B(n656), .C(n804), .Y(n655) );
  oa1f3 U807 ( .A(u_baud_count_s[11]), .B(n656), .C(n655), .Y(u_baud_N96) );
  ao1f3 U808 ( .A(u_baud_count_s[2]), .B(n658), .C(n804), .Y(n657) );
  oa1f3 U809 ( .A(u_baud_count_s[2]), .B(n658), .C(n657), .Y(u_baud_N87) );
  ao1f3 U810 ( .A(u_baud_count_s[7]), .B(n660), .C(n804), .Y(n659) );
  oa1f3 U811 ( .A(u_baud_count_s[7]), .B(n660), .C(n659), .Y(u_baud_N92) );
  ao1f3 U812 ( .A(u_baud_count_s[9]), .B(n662), .C(n804), .Y(n661) );
  oa1f3 U813 ( .A(u_baud_count_s[9]), .B(n662), .C(n661), .Y(u_baud_N94) );
  ao1f3 U814 ( .A(u_baud_count_s[3]), .B(n664), .C(n804), .Y(n663) );
  oa1f3 U815 ( .A(u_baud_count_s[3]), .B(n664), .C(n663), .Y(u_baud_N88) );
  ao1f3 U816 ( .A(u_baud_count_s[6]), .B(n666), .C(n804), .Y(n665) );
  oa1f3 U817 ( .A(u_baud_count_s[6]), .B(n666), .C(n665), .Y(u_baud_N91) );
  ao1f3 U818 ( .A(u_baud_count_s[5]), .B(n668), .C(n804), .Y(n667) );
  oa1f3 U819 ( .A(u_baud_count_s[5]), .B(n668), .C(n667), .Y(u_baud_N90) );
  ao1f3 U820 ( .A(u_baud_count_s[1]), .B(u_baud_count_s[0]), .C(n804), .Y(n669) );
  oa1f3 U821 ( .A(u_baud_count_s[1]), .B(u_baud_count_s[0]), .C(n669), .Y(
        u_baud_N86) );
  ao1f3 U822 ( .A(u_baud_count_s[8]), .B(n671), .C(n804), .Y(n670) );
  oa1f3 U823 ( .A(u_baud_count_s[8]), .B(n671), .C(n670), .Y(u_baud_N93) );
  ao1f3 U824 ( .A(u_baud_count_s[4]), .B(n673), .C(n804), .Y(n672) );
  oa1f3 U825 ( .A(u_baud_count_s[4]), .B(n673), .C(n672), .Y(u_baud_N89) );
  inv1a3 U826 ( .A(n701), .Y(n689) );
  and2a3 U827 ( .A(n689), .B(n674), .Y(n861) );
  and2a3 U828 ( .A(n861), .B(n862), .Y(n675) );
  inv1a3 U829 ( .A(n675), .Y(n860) );
  or2a6 U830 ( .A(n860), .B(n339), .Y(n693) );
  inv1a3 U831 ( .A(n693), .Y(n712) );
  and2a3 U832 ( .A(n712), .B(n676), .Y(n692) );
  inv1a3 U833 ( .A(n692), .Y(n704) );
  or2a6 U834 ( .A(n704), .B(n335), .Y(n699) );
  inv1a3 U835 ( .A(n699), .Y(n703) );
  and2a3 U836 ( .A(n703), .B(n677), .Y(n698) );
  inv1a3 U837 ( .A(n698), .Y(n707) );
  or2a6 U838 ( .A(n707), .B(n331), .Y(n696) );
  inv1a3 U839 ( .A(n696), .Y(n706) );
  and2a3 U840 ( .A(n706), .B(n678), .Y(n695) );
  inv1a3 U841 ( .A(n695), .Y(n710) );
  or2a6 U842 ( .A(n710), .B(n327), .Y(n682) );
  inv1a3 U843 ( .A(n682), .Y(n709) );
  and2a3 U844 ( .A(n709), .B(n679), .Y(n681) );
  and2a3 U845 ( .A(send_data), .B(n680), .Y(n863) );
  inv1a3 U846 ( .A(n863), .Y(n713) );
  ao1f3 U847 ( .A(n715), .B(n681), .C(n713), .Y(n324) );
  ao1f3 U848 ( .A(n715), .B(n351), .C(n713), .Y(n352) );
  oa1f2 U849 ( .A(n325), .B(n682), .C(n681), .Y(n683) );
  ao1f3 U850 ( .A(n715), .B(n683), .C(n713), .Y(n326) );
  inv1a3 U851 ( .A(n687), .Y(n684) );
  oa1f3 U852 ( .A(n349), .B(n351), .C(n684), .Y(n685) );
  ao1f3 U853 ( .A(n715), .B(n685), .C(n713), .Y(n350) );
  inv1a3 U854 ( .A(n690), .Y(n686) );
  oa1f3 U855 ( .A(n347), .B(n687), .C(n686), .Y(n688) );
  ao1f3 U856 ( .A(n715), .B(n688), .C(n713), .Y(n348) );
  oa1f3 U857 ( .A(n345), .B(n690), .C(n689), .Y(n691) );
  ao1f3 U858 ( .A(n715), .B(n691), .C(n713), .Y(n346) );
  oa1f2 U859 ( .A(n337), .B(n693), .C(n692), .Y(n694) );
  ao1f3 U860 ( .A(n715), .B(n694), .C(n713), .Y(n338) );
  oa1f2 U861 ( .A(n329), .B(n696), .C(n695), .Y(n697) );
  ao1f3 U862 ( .A(n715), .B(n697), .C(n713), .Y(n330) );
  oa1f2 U863 ( .A(n333), .B(n699), .C(n698), .Y(n700) );
  ao1f3 U864 ( .A(n715), .B(n700), .C(n713), .Y(n334) );
  oa1f2 U865 ( .A(n343), .B(n701), .C(n861), .Y(n702) );
  ao1f3 U866 ( .A(n715), .B(n702), .C(n713), .Y(n344) );
  oa1f3 U867 ( .A(n335), .B(n704), .C(n703), .Y(n705) );
  ao1f3 U868 ( .A(n715), .B(n705), .C(n713), .Y(n336) );
  oa1f3 U869 ( .A(n331), .B(n707), .C(n706), .Y(n708) );
  ao1f3 U870 ( .A(n715), .B(n708), .C(n713), .Y(n332) );
  oa1f3 U871 ( .A(n327), .B(n710), .C(n709), .Y(n711) );
  ao1f3 U872 ( .A(n715), .B(n711), .C(n713), .Y(n328) );
  oa1f3 U873 ( .A(n339), .B(n860), .C(n712), .Y(n714) );
  ao1f3 U874 ( .A(n715), .B(n714), .C(n713), .Y(n340) );
  mx2a3 U875 ( .D0(u_shift_shift_register[6]), .D1(mosi_data[6]), .S(send_data), .Y(n306) );
  mx2a3 U876 ( .D0(u_shift_shift_register[4]), .D1(mosi_data[4]), .S(send_data), .Y(n308) );
  mx2a3 U877 ( .D0(u_shift_shift_register[5]), .D1(mosi_data[5]), .S(send_data), .Y(n307) );
  mx2a3 U878 ( .D0(u_shift_shift_register[3]), .D1(mosi_data[3]), .S(send_data), .Y(n309) );
  mx2a3 U879 ( .D0(u_shift_shift_register[2]), .D1(mosi_data[2]), .S(send_data), .Y(n310) );
  mx2a3 U880 ( .D0(u_shift_shift_register[1]), .D1(mosi_data[1]), .S(send_data), .Y(n311) );
  mx2a3 U881 ( .D0(u_shift_shift_register[0]), .D1(mosi_data[0]), .S(send_data), .Y(n312) );
  mx2a3 U882 ( .D0(u_shift_shift_register[7]), .D1(mosi_data[7]), .S(send_data), .Y(n305) );
  mx2a3 U883 ( .D0(mosi_data[3]), .D1(u_apb_SPI_DR[3]), .S(u_apb_start), .Y(
        n317) );
  mx2a3 U884 ( .D0(mosi_data[2]), .D1(u_apb_SPI_DR[2]), .S(u_apb_start), .Y(
        n318) );
  mx2a3 U885 ( .D0(mosi_data[0]), .D1(u_apb_SPI_DR[0]), .S(u_apb_start), .Y(
        n320) );
  mx2a3 U886 ( .D0(mosi_data[7]), .D1(u_apb_SPI_DR[7]), .S(u_apb_start), .Y(
        n313) );
  mx2a3 U887 ( .D0(mosi_data[5]), .D1(u_apb_SPI_DR[5]), .S(u_apb_start), .Y(
        n315) );
  mx2a3 U888 ( .D0(mosi_data[1]), .D1(u_apb_SPI_DR[1]), .S(u_apb_start), .Y(
        n319) );
  mx2a3 U889 ( .D0(mosi_data[4]), .D1(u_apb_SPI_DR[4]), .S(u_apb_start), .Y(
        n316) );
  mx2a3 U890 ( .D0(mosi_data[6]), .D1(u_apb_SPI_DR[6]), .S(u_apb_start), .Y(
        n314) );
  and2a3 U891 ( .A(n717), .B(n822), .Y(n716) );
  mx2a3 U892 ( .D0(u_apb_SPI_CR_2[3]), .D1(PWDATA_i[3]), .S(n716), .Y(n392) );
  mx2a3 U893 ( .D0(u_apb_SPI_CR_2_0), .D1(PWDATA_i[0]), .S(n716), .Y(n394) );
  mx2a3 U894 ( .D0(spiswai), .D1(PWDATA_i[1]), .S(n716), .Y(n391) );
  mx2a3 U895 ( .D0(u_apb_SPI_CR_2[4]), .D1(PWDATA_i[4]), .S(n716), .Y(n393) );
  mx2a3 U896 ( .D0(mstr), .D1(PWDATA_i[4]), .S(n866), .Y(n386) );
  mx2a3 U897 ( .D0(u_apb_SPI_CR_1[7]), .D1(PWDATA_i[7]), .S(n866), .Y(n389) );
  mx2a3 U898 ( .D0(u_apb_SPI_CR_1_1), .D1(PWDATA_i[1]), .S(n866), .Y(n384) );
  mx2a3 U899 ( .D0(u_apb_SPI_CR_1[6]), .D1(PWDATA_i[6]), .S(n866), .Y(n388) );
  mx2a3 U900 ( .D0(u_apb_SPI_CR_1[5]), .D1(PWDATA_i[5]), .S(n866), .Y(n387) );
  mx2a3 U901 ( .D0(lsbfe), .D1(PWDATA_i[0]), .S(n866), .Y(n390) );
  mx2a3 U902 ( .D0(cpol), .D1(PWDATA_i[3]), .S(n866), .Y(n385) );
  and2a3 U903 ( .A(n717), .B(n808), .Y(n718) );
  mx2a3 U904 ( .D0(spr[2]), .D1(PWDATA_i[2]), .S(n718), .Y(n396) );
  mx2a3 U905 ( .D0(sppr[1]), .D1(PWDATA_i[5]), .S(n718), .Y(n398) );
  mx2a3 U906 ( .D0(sppr[2]), .D1(PWDATA_i[6]), .S(n718), .Y(n399) );
  mx2a3 U907 ( .D0(spr[1]), .D1(PWDATA_i[1]), .S(n718), .Y(n395) );
  mx2a3 U908 ( .D0(sppr[0]), .D1(PWDATA_i[4]), .S(n718), .Y(n397) );
  mx2a3 U909 ( .D0(spr[0]), .D1(PWDATA_i[0]), .S(n718), .Y(n400) );
  or3a2 U910 ( .A(n721), .B(n720), .C(n719), .Y(n722) );
  inv1a3 U911 ( .A(n722), .Y(n858) );
  ao1f2 U912 ( .A(send_data), .B(u_shift_tx_count[1]), .C(n851), .Y(n856) );
  mx2a3 U913 ( .D0(n858), .D1(n856), .S(u_shift_tx_count[2]), .Y(n358) );
  and2a3 U914 ( .A(n778), .B(n723), .Y(n806) );
  mx2a3 U915 ( .D0(n806), .D1(n804), .S(u_baud_phase_s), .Y(n382) );
  and2a3 U916 ( .A(PREADY_o), .B(ss_o), .Y(PSLVERR_o) );
  xor2a2 U917 ( .A(spi_mode[0]), .B(spi_mode[1]), .Y(n724) );
  inv1a2 U918 ( .A(u_apb_SPI_CR_1[6]), .Y(n842) );
  and3a3 U919 ( .A(n724), .B(spiswai), .C(n842), .Y(u_apb_next_mode_1_) );
  and2a3 U920 ( .A(n747), .B(n746), .Y(n736) );
  and2a3 U921 ( .A(n725), .B(n736), .Y(n737) );
  and2a3 U922 ( .A(n726), .B(n737), .Y(n739) );
  and2a3 U923 ( .A(n727), .B(n739), .Y(n740) );
  and2a3 U924 ( .A(n733), .B(n740), .Y(n730) );
  and2a3 U925 ( .A(n728), .B(n730), .Y(n766) );
  xor2a6 U926 ( .A(n729), .B(n766), .Y(n777) );
  inv1a3 U927 ( .A(n730), .Y(n732) );
  oa1f3 U928 ( .A(n731), .B(n732), .C(n766), .Y(n770) );
  inv1a3 U929 ( .A(n770), .Y(n761) );
  ao1f3 U930 ( .A(n733), .B(n740), .C(n732), .Y(n794) );
  inv1a2 U931 ( .A(n737), .Y(n734) );
  oa1f3 U932 ( .A(n735), .B(n734), .C(n739), .Y(n797) );
  inv1a3 U933 ( .A(u_baud_count_s[4]), .Y(n756) );
  inv1a3 U934 ( .A(n736), .Y(n745) );
  oa1f3 U935 ( .A(n738), .B(n745), .C(n737), .Y(n787) );
  inv1a3 U936 ( .A(n787), .Y(n755) );
  inv1a2 U937 ( .A(n739), .Y(n741) );
  oa1f3 U938 ( .A(n742), .B(n741), .C(n740), .Y(n792) );
  inv1a3 U939 ( .A(n747), .Y(n743) );
  ao1f2 U940 ( .A(n748), .B(n744), .C(n743), .Y(n789) );
  inv1a3 U941 ( .A(u_baud_count_s[3]), .Y(n785) );
  ao1f3 U942 ( .A(n747), .B(n746), .C(n745), .Y(n784) );
  inv1a2 U943 ( .A(n748), .Y(n782) );
  oa1f3 U944 ( .A(n803), .B(n749), .C(u_baud_count_s[11]), .Y(n750) );
  ao1f3 U945 ( .A(n782), .B(u_baud_count_s[1]), .C(n750), .Y(n751) );
  ao1a6 U946 ( .A(n785), .B(n784), .C(n751), .Y(n752) );
  oa1f3 U947 ( .A(n790), .B(n789), .C(n752), .Y(n753) );
  ao1f3 U948 ( .A(u_baud_count_s[6]), .B(n792), .C(n753), .Y(n754) );
  oa1f3 U949 ( .A(n756), .B(n755), .C(n754), .Y(n757) );
  ao1f3 U950 ( .A(u_baud_count_s[5]), .B(n797), .C(n757), .Y(n758) );
  oa1f3 U951 ( .A(n795), .B(n794), .C(n758), .Y(n759) );
  ao1f3 U952 ( .A(u_baud_count_s[9]), .B(n777), .C(n759), .Y(n760) );
  oa1f3 U953 ( .A(n762), .B(n761), .C(n760), .Y(n775) );
  inv1a3 U954 ( .A(n763), .Y(n764) );
  and3a3 U955 ( .A(n766), .B(n765), .C(n764), .Y(n774) );
  or4a3 U956 ( .A(u_baud_count_s[8]), .B(u_baud_count_s[4]), .C(
        u_baud_count_s[2]), .D(u_baud_count_s[1]), .Y(n767) );
  or4a3 U957 ( .A(u_baud_count_s[7]), .B(u_baud_count_s[5]), .C(
        u_baud_count_s[3]), .D(n767), .Y(n768) );
  or3a2 U958 ( .A(u_baud_count_s[9]), .B(u_baud_count_s[11]), .C(n768), .Y(
        n769) );
  or3a2 U959 ( .A(u_baud_count_s[6]), .B(u_baud_count_s[0]), .C(n769), .Y(n772) );
  and2a3 U960 ( .A(u_baud_count_s[8]), .B(n770), .Y(n771) );
  oa1f3 U961 ( .A(n774), .B(n772), .C(n771), .Y(n773) );
  ao1f3 U962 ( .A(n775), .B(n774), .C(n773), .Y(n776) );
  oa1f3 U963 ( .A(u_baud_count_s[9]), .B(n777), .C(n776), .Y(n799) );
  inv1a3 U964 ( .A(n778), .Y(n779) );
  or3a2 U965 ( .A(n780), .B(u_baud_count_s[10]), .C(n779), .Y(n781) );
  oa1f3 U966 ( .A(u_baud_count_s[1]), .B(n782), .C(n781), .Y(n783) );
  ao1f3 U967 ( .A(n785), .B(n784), .C(n783), .Y(n786) );
  oa1f3 U968 ( .A(u_baud_count_s[4]), .B(n787), .C(n786), .Y(n788) );
  ao1f3 U969 ( .A(n790), .B(n789), .C(n788), .Y(n791) );
  oa1f3 U970 ( .A(u_baud_count_s[6]), .B(n792), .C(n791), .Y(n793) );
  ao1f3 U971 ( .A(n795), .B(n794), .C(n793), .Y(n796) );
  oa1f3 U972 ( .A(n797), .B(u_baud_count_s[5]), .C(n796), .Y(n798) );
  and2a3 U973 ( .A(n799), .B(n798), .Y(n800) );
  and3a3 U974 ( .A(n802), .B(sclk_o), .C(n800), .Y(u_baud_N101) );
  inv1a3 U975 ( .A(sclk_o), .Y(n801) );
  and3a3 U976 ( .A(n800), .B(n805), .C(n801), .Y(u_baud_N100) );
  and3a3 U977 ( .A(n802), .B(n806), .C(n801), .Y(u_baud_N99) );
  and2a3 U978 ( .A(n804), .B(n803), .Y(u_baud_N85) );
  and3a3 U979 ( .A(sclk_o), .B(n806), .C(n805), .Y(u_baud_N84) );
  inv1a3 U980 ( .A(n807), .Y(n838) );
  inv1a3 U981 ( .A(n833), .Y(n814) );
  and2a3 U982 ( .A(n808), .B(spr[2]), .Y(n809) );
  oa1f3 U983 ( .A(u_apb_SPI_DR[2]), .B(n831), .C(n809), .Y(n810) );
  ao1f2 U984 ( .A(n355), .B(n814), .C(n810), .Y(n811) );
  and2a3 U985 ( .A(n838), .B(n811), .Y(PRDATA_o[2]) );
  inv1a2 U986 ( .A(cpol), .Y(n815) );
  and2a3 U987 ( .A(u_apb_SPI_DR[3]), .B(n831), .Y(n812) );
  oa1f3 U988 ( .A(n822), .B(u_apb_SPI_CR_2[3]), .C(n812), .Y(n813) );
  ao1f3 U989 ( .A(n815), .B(n814), .C(n813), .Y(n816) );
  and2a3 U990 ( .A(n838), .B(n816), .Y(PRDATA_o[3]) );
  inv1a3 U991 ( .A(n817), .Y(n820) );
  and2a3 U992 ( .A(n831), .B(u_apb_SPI_DR[4]), .Y(n818) );
  oa1f2 U993 ( .A(mstr), .B(n833), .C(n818), .Y(n819) );
  ao1f3 U994 ( .A(n836), .B(n820), .C(n819), .Y(n821) );
  oa1f3 U995 ( .A(u_apb_SPI_CR_2[4]), .B(n822), .C(n821), .Y(n823) );
  ao1f3 U996 ( .A(n829), .B(n824), .C(n823), .Y(n825) );
  and2a3 U997 ( .A(n838), .B(n825), .Y(PRDATA_o[4]) );
  inv1a2 U998 ( .A(sppr[2]), .Y(n828) );
  and2a3 U999 ( .A(u_apb_SPI_DR[6]), .B(n831), .Y(n826) );
  oa1f2 U1000 ( .A(n833), .B(u_apb_SPI_CR_1[6]), .C(n826), .Y(n827) );
  ao1f3 U1001 ( .A(n829), .B(n828), .C(n827), .Y(n830) );
  and2a3 U1002 ( .A(n838), .B(n830), .Y(PRDATA_o[6]) );
  and2a3 U1003 ( .A(u_apb_SPI_DR[7]), .B(n831), .Y(n832) );
  oa1f3 U1004 ( .A(n833), .B(u_apb_SPI_CR_1[7]), .C(n832), .Y(n834) );
  ao1f3 U1005 ( .A(n836), .B(n835), .C(n834), .Y(n837) );
  and2a3 U1006 ( .A(n838), .B(n837), .Y(PRDATA_o[7]) );
  inv1a3 U1007 ( .A(n839), .Y(n840) );
  ao1f2 U1008 ( .A(spiswai), .B(spi_mode[0]), .C(n840), .Y(n841) );
  and2a3 U1009 ( .A(n842), .B(n841), .Y(n402) );
  ao1f2 U1010 ( .A(u_apb_state[1]), .B(PENABLE_i), .C(n843), .Y(n844) );
  and2a3 U1011 ( .A(PSEL_i), .B(n844), .Y(n401) );
  ao1a6 U1012 ( .A(n846), .B(u_apb_tx_pending), .C(n845), .Y(n383) );
  oa1f2 U1013 ( .A(n848), .B(n847), .C(send_data), .Y(n849) );
  and2a3 U1014 ( .A(n850), .B(n849), .Y(n364) );
  oa1f3 U1015 ( .A(n853), .B(n852), .C(n851), .Y(n854) );
  or2a6 U1016 ( .A(n855), .B(n854), .Y(n360) );
  and2a3 U1017 ( .A(u_shift_tx_count[3]), .B(n856), .Y(n857) );
  ao1a6 U1018 ( .A(n858), .B(u_shift_tx_count[2]), .C(n857), .Y(n357) );
  inv1a3 U1019 ( .A(u_ss_N76), .Y(n859) );
  and2a3 U1020 ( .A(n322), .B(n859), .Y(n354) );
  ao1f3 U1021 ( .A(n862), .B(n861), .C(n860), .Y(n864) );
  ao1a6 U1022 ( .A(n322), .B(n864), .C(n863), .Y(n342) );
endmodule

