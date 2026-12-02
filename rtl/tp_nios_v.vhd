library ieee;
use ieee.std_logic_1164.all;
library nios;
use nios.nios;

entity tp_nios_v is
    port (
        i_clk      : in    std_logic;
        i_rst_n    : in    std_logic;

        -- LEDs
        o_led      : out   std_logic_vector(9 downto 0);

        -- Accéléromètre ADXL345
        io_i2c_scl : inout std_logic;
        io_i2c_sda : inout std_logic;
        o_i2c_ncs  : out   std_logic;
        o_i2c_sdo  : out   std_logic;

        -- HDMI (télécran)
        io_hdmi_i2c_scl : inout std_logic;
        io_hdmi_i2c_sda : inout std_logic;
        o_hdmi_tx_clk   : out   std_logic;
        o_hdmi_tx_d     : out   std_logic_vector(23 downto 0);
        o_hdmi_tx_de    : out   std_logic;
        o_hdmi_tx_hs    : out   std_logic;
        i_hdmi_tx_int   : in    std_logic;
        o_hdmi_tx_vs    : out   std_logic;

        -- Encodeurs (télécran)
        i_left_ch_a  : in std_logic;
        i_left_ch_b  : in std_logic;
        i_left_pb    : in std_logic;
        i_right_ch_a : in std_logic;
        i_right_ch_b : in std_logic;
        i_right_pb   : in std_logic
    );
end entity tp_nios_v;

architecture rtl of tp_nios_v is

    signal s_i2c_sda_in, s_i2c_scl_in : std_logic;
    signal s_i2c_sda_oe, s_i2c_scl_oe : std_logic;

    -- Signal d'effacement
    signal s_clear : std_logic;

begin

    nios0 : entity nios.nios
        port map (
            clk_clk                          => i_clk,
            reset_reset_n                    => i_rst_n,
            pio_0_external_connection_export => o_led,
            pio_1_external_connection_export => s_clear,
            i2c_0_i2c_serial_sda_in          => s_i2c_sda_in,
            i2c_0_i2c_serial_scl_in          => s_i2c_scl_in,
            i2c_0_i2c_serial_sda_oe          => s_i2c_sda_oe,
            i2c_0_i2c_serial_scl_oe          => s_i2c_scl_oe
        );

    s_i2c_scl_in <= io_i2c_scl;
    io_i2c_scl   <= '0' when s_i2c_scl_oe = '1' else 'Z';
    s_i2c_sda_in <= io_i2c_sda;
    io_i2c_sda   <= '0' when s_i2c_sda_oe = '1' else 'Z';

    o_i2c_ncs <= '1';
    o_i2c_sdo <= '0';

    telecran0 : entity work.telecran
        port map (
            i_clk_50        => i_clk,
            i_rst_n         => i_rst_n,

            io_hdmi_i2c_scl => io_hdmi_i2c_scl,
            io_hdmi_i2c_sda => io_hdmi_i2c_sda,
            o_hdmi_tx_clk   => o_hdmi_tx_clk,
            o_hdmi_tx_d     => o_hdmi_tx_d,
            o_hdmi_tx_de    => o_hdmi_tx_de,
            o_hdmi_tx_hs    => o_hdmi_tx_hs,
            i_hdmi_tx_int   => i_hdmi_tx_int,
            o_hdmi_tx_vs    => o_hdmi_tx_vs,

            o_leds          => open,   -- les LEDs sont pilotées par le Nios V
            o_de10_leds     => open,

            i_left_ch_a     => i_left_ch_a,
            i_left_ch_b     => i_left_ch_b,
            i_left_pb       => i_left_pb,
            i_right_ch_a    => i_right_ch_a,
            i_right_ch_b    => i_right_ch_b,
            i_right_pb      => i_right_pb,

            i_clear         => s_clear
        );

end architecture rtl;