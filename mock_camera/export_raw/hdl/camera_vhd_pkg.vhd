--
-- Automatically generated
-- with the command 'ipxact2vhdl -s work/libero/ipxact/camera.xml -d work/libero/ipxact/generated -c /home/arthur-22/tools/ipxact2systemverilog/example/input/default.ini'
--
-- Do not manually edit!
--
-- VHDL 93
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package camera_vhd_pkg is

  constant addr_width : natural := 8;
  constant data_width : natural := 32;



  constant device_id_addr : natural := 0;  -- 0x00
  constant destination_address_addr : natural := 4;  -- 0x04
  constant protocol_id_addr : natural := 8;  -- 0x08
  constant protocol_version_addr : natural := 12;  -- 0x0c
  constant fw_version_addr : natural := 16;  -- 0x10
  constant register_map_version_addr : natural := 20;  -- 0x14
  constant capabilities_addr : natural := 24;  -- 0x18
  constant bist_status_addr : natural := 32;  -- 0x20
  constant operating_mode_addr : natural := 36;  -- 0x24
  constant image_source_addr : natural := 40;  -- 0x28
  constant pattern_addr : natural := 44;  -- 0x2c
  constant bayer_addr : natural := 48;  -- 0x30
  constant camera_status_addr : natural := 52;  -- 0x34
  constant last_error_addr : natural := 56;  -- 0x38
  constant integration_time_addr : natural := 64;  -- 0x40
  constant lup_config_addr : natural := 68;  -- 0x44
  constant image_corrections_addr : natural := 72;  -- 0x48
  constant nuc_lut_version_addr : natural := 76;  -- 0x4c
  constant bp_lut_version_addr : natural := 80;  -- 0x50
  constant test_pattern_a_version_addr : natural := 84;  -- 0x54
  constant test_pattern_b_version_addr : natural := 88;  -- 0x58
  constant image_size_addr : natural := 92;  -- 0x5c
  constant tc_counter_addr : natural := 96;  -- 0x60
  constant last_tc_id_addr : natural := 100;  -- 0x64
  constant last_tc_status_addr : natural := 104;  -- 0x68
  constant frame_counter_addr : natural := 108;  -- 0x6c
  constant abort_counter_addr : natural := 112;  -- 0x70
  constant command_error_counter_addr : natural := 116;  -- 0x74
  constant uptime_seconds_addr : natural := 120;  -- 0x78
  constant monitor_valid_addr : natural := 128;  -- 0x80
  constant temp_detector_addr : natural := 132;  -- 0x84
  constant vdd20_voltage_addr : natural := 136;  -- 0x88
  constant core_1v2_current_addr : natural := 140;  -- 0x8c
  constant core_1v2_voltage_addr : natural := 144;  -- 0x90
  constant io_3v3_current_addr : natural := 148;  -- 0x94
  constant io_3v3_voltage_addr : natural := 152;  -- 0x98
  constant input_5v_current_addr : natural := 156;  -- 0x9c
  constant temp_fpga_addr : natural := 160;  -- 0xa0
  constant temp_power_addr : natural := 164;  -- 0xa4
  constant spw_rx_packet_counter_addr : natural := 192;  -- 0xc0
  constant spw_tx_packet_counter_addr : natural := 196;  -- 0xc4
  constant spw_error_counter_addr : natural := 200;  -- 0xc8
  constant last_spw_error_addr : natural := 204;  -- 0xcc



  type device_id_record_type is record
    id : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type destination_address_record_type is record
    unused0 : std_ulogic_vector(23 downto 0); -- [31:8]
    address : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type protocol_id_record_type is record
    unused0 : std_ulogic_vector(23 downto 0); -- [31:8]
    id : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type protocol_version_record_type is record
    unused0 : std_ulogic_vector(7 downto 0); -- [31:24]
    major : std_ulogic_vector(7 downto 0); -- [23:16]
    minor : std_ulogic_vector(7 downto 0); -- [15:8]
    patch : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type fw_version_record_type is record
    unused0 : std_ulogic_vector(7 downto 0); -- [31:24]
    major : std_ulogic_vector(7 downto 0); -- [23:16]
    minor : std_ulogic_vector(7 downto 0); -- [15:8]
    patch : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type register_map_version_record_type is record
    unused0 : std_ulogic_vector(7 downto 0); -- [31:24]
    major : std_ulogic_vector(7 downto 0); -- [23:16]
    minor : std_ulogic_vector(7 downto 0); -- [15:8]
    patch : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type capabilities_record_type is record
    unused0 : std_ulogic_vector(23 downto 0); -- [31:8]
    bayer : std_ulogic; -- [7]
    logical_address : std_ulogic; -- [6]
    stored_patterns : std_ulogic; -- [5]
    image_corrections : std_ulogic; -- [4]
    integration_time : std_ulogic; -- [3]
    monitor_values : std_ulogic; -- [2]
    bist : std_ulogic; -- [1]
    generated_patterns : std_ulogic; -- [0]
  end record;

  type bist_status_record_type is record
    unused0 : std_ulogic_vector(15 downto 0); -- [31:16]
    error_code : std_ulogic_vector(7 downto 0); -- [15:8]
    failed : std_ulogic; -- [7]
    test_id : std_ulogic_vector(6 downto 0); -- [6:0]
  end record;

  type operating_mode_record_type is record
    unused0 : std_ulogic_vector(27 downto 0); -- [31:4]
    camera_mode : std_ulogic_vector(3 downto 0); -- [3:0]
  end record;

  type image_source_record_type is record
    unused0 : std_ulogic_vector(27 downto 0); -- [31:4]
    source : std_ulogic_vector(3 downto 0); -- [3:0]
  end record;

  type pattern_record_type is record
    unused0 : std_ulogic_vector(28 downto 0); -- [31:3]
    pattern_id : std_ulogic_vector(2 downto 0); -- [2:0]
  end record;

  type bayer_record_type is record
    unused0 : std_ulogic_vector(29 downto 0); -- [31:2]
    pattern : std_ulogic_vector(1 downto 0); -- [1:0]
  end record;

  type camera_status_record_type is record
    unused0 : std_ulogic_vector(28 downto 0); -- [31:3]
    error_present : std_ulogic; -- [2]
    bist_running : std_ulogic; -- [1]
    frame_active : std_ulogic; -- [0]
  end record;

  type last_error_record_type is record
    unused0 : std_ulogic_vector(15 downto 0); -- [31:16]
    code : std_ulogic_vector(15 downto 0); -- [15:0]
  end record;

  type integration_time_record_type is record
    microseconds : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type lup_config_record_type is record
    unused0 : std_ulogic_vector(23 downto 0); -- [31:8]
    enable : std_ulogic; -- [7]
    threshold : std_ulogic_vector(6 downto 0); -- [6:0]
  end record;

  type image_corrections_record_type is record
    unused0 : std_ulogic_vector(23 downto 0); -- [31:8]
    plr : std_ulogic_vector(1 downto 0); -- [7:6]
    corner : std_ulogic_vector(1 downto 0); -- [5:4]
    binning : std_ulogic; -- [3]
    gain : std_ulogic; -- [2]
    offset : std_ulogic; -- [1]
    bad_pixel : std_ulogic; -- [0]
  end record;

  type nuc_lut_version_record_type is record
    unused0 : std_ulogic_vector(23 downto 0); -- [31:8]
    version : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type bp_lut_version_record_type is record
    unused0 : std_ulogic_vector(23 downto 0); -- [31:8]
    version : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type test_pattern_a_version_record_type is record
    unused0 : std_ulogic_vector(23 downto 0); -- [31:8]
    version : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type test_pattern_b_version_record_type is record
    unused0 : std_ulogic_vector(23 downto 0); -- [31:8]
    version : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type image_size_record_type is record
    height : std_ulogic_vector(15 downto 0); -- [31:16]
    width : std_ulogic_vector(15 downto 0); -- [15:0]
  end record;

  type tc_counter_record_type is record
    count : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type last_tc_id_record_type is record
    unused0 : std_ulogic_vector(23 downto 0); -- [31:8]
    id : std_ulogic_vector(7 downto 0); -- [7:0]
  end record;

  type last_tc_status_record_type is record
    unused0 : std_ulogic_vector(26 downto 0); -- [31:5]
    crc_error : std_ulogic; -- [4]
    length_error : std_ulogic; -- [3]
    id_error : std_ulogic; -- [2]
    data_error : std_ulogic; -- [1]
    ack : std_ulogic; -- [0]
  end record;

  type frame_counter_record_type is record
    count : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type abort_counter_record_type is record
    count : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type command_error_counter_record_type is record
    count : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type uptime_seconds_record_type is record
    seconds : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type monitor_valid_record_type is record
    unused0 : std_ulogic_vector(22 downto 0); -- [31:9]
    power_temperature : std_ulogic; -- [8]
    fpga_temperature : std_ulogic; -- [7]
    input_5v_current : std_ulogic; -- [6]
    io_3v3_voltage : std_ulogic; -- [5]
    io_3v3_current : std_ulogic; -- [4]
    core_1v2_voltage : std_ulogic; -- [3]
    core_1v2_current : std_ulogic; -- [2]
    vdd20_voltage : std_ulogic; -- [1]
    detector_temperature : std_ulogic; -- [0]
  end record;

  type temp_detector_record_type is record
    temp_detector : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type vdd20_voltage_record_type is record
    vdd20_voltage : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type core_1v2_current_record_type is record
    core_1v2_current : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type core_1v2_voltage_record_type is record
    core_1v2_voltage : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type io_3v3_current_record_type is record
    io_3v3_current : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type io_3v3_voltage_record_type is record
    io_3v3_voltage : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type input_5v_current_record_type is record
    input_5v_current : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type temp_fpga_record_type is record
    temp_fpga : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type temp_power_record_type is record
    temp_power : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type spw_rx_packet_counter_record_type is record
    spw_rx_packet_counter : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type spw_tx_packet_counter_record_type is record
    spw_tx_packet_counter : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type spw_error_counter_record_type is record
    spw_error_counter : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type last_spw_error_record_type is record
    last_spw_error : std_ulogic_vector(31 downto 0); -- [31:0]
  end record;

  type camera_in_record_type is record
    device_id : device_id_record_type; -- addr 0x00
    destination_address : destination_address_record_type; -- addr 0x04
    protocol_id : protocol_id_record_type; -- addr 0x08
    protocol_version : protocol_version_record_type; -- addr 0x0c
    fw_version : fw_version_record_type; -- addr 0x10
    register_map_version : register_map_version_record_type; -- addr 0x14
    capabilities : capabilities_record_type; -- addr 0x18
    bist_status : bist_status_record_type; -- addr 0x20
    operating_mode : operating_mode_record_type; -- addr 0x24
    image_source : image_source_record_type; -- addr 0x28
    pattern : pattern_record_type; -- addr 0x2c
    bayer : bayer_record_type; -- addr 0x30
    camera_status : camera_status_record_type; -- addr 0x34
    last_error : last_error_record_type; -- addr 0x38
    integration_time : integration_time_record_type; -- addr 0x40
    lup_config : lup_config_record_type; -- addr 0x44
    image_corrections : image_corrections_record_type; -- addr 0x48
    nuc_lut_version : nuc_lut_version_record_type; -- addr 0x4c
    bp_lut_version : bp_lut_version_record_type; -- addr 0x50
    test_pattern_a_version : test_pattern_a_version_record_type; -- addr 0x54
    test_pattern_b_version : test_pattern_b_version_record_type; -- addr 0x58
    image_size : image_size_record_type; -- addr 0x5c
    tc_counter : tc_counter_record_type; -- addr 0x60
    last_tc_id : last_tc_id_record_type; -- addr 0x64
    last_tc_status : last_tc_status_record_type; -- addr 0x68
    frame_counter : frame_counter_record_type; -- addr 0x6c
    abort_counter : abort_counter_record_type; -- addr 0x70
    command_error_counter : command_error_counter_record_type; -- addr 0x74
    uptime_seconds : uptime_seconds_record_type; -- addr 0x78
    monitor_valid : monitor_valid_record_type; -- addr 0x80
    temp_detector : temp_detector_record_type; -- addr 0x84
    vdd20_voltage : vdd20_voltage_record_type; -- addr 0x88
    core_1v2_current : core_1v2_current_record_type; -- addr 0x8c
    core_1v2_voltage : core_1v2_voltage_record_type; -- addr 0x90
    io_3v3_current : io_3v3_current_record_type; -- addr 0x94
    io_3v3_voltage : io_3v3_voltage_record_type; -- addr 0x98
    input_5v_current : input_5v_current_record_type; -- addr 0x9c
    temp_fpga : temp_fpga_record_type; -- addr 0xa0
    temp_power : temp_power_record_type; -- addr 0xa4
    spw_rx_packet_counter : spw_rx_packet_counter_record_type; -- addr 0xc0
    spw_tx_packet_counter : spw_tx_packet_counter_record_type; -- addr 0xc4
    spw_error_counter : spw_error_counter_record_type; -- addr 0xc8
    last_spw_error : last_spw_error_record_type; -- addr 0xcc
  end record;

  function read_camera(registers_i : camera_in_record_type;
                       address : std_ulogic_vector(addr_width-1 downto 0)
                       ) return std_ulogic_vector;

end;


package body camera_vhd_pkg is

  function device_id_record_type_to_sulv(v : device_id_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.id;
    return r;
  end function;

  function sulv_to_device_id_record_type(v : std_ulogic_vector) return device_id_record_type is
    variable r : device_id_record_type;
  begin
    r.id := v(31 downto 0);
    return r;
  end function;

  function destination_address_record_type_to_sulv(v : destination_address_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 8) := v.unused0;
    r(7 downto 0) := v.address;
    return r;
  end function;

  function sulv_to_destination_address_record_type(v : std_ulogic_vector) return destination_address_record_type is
    variable r : destination_address_record_type;
  begin
    r.unused0 := v(31 downto 8);
    r.address := v(7 downto 0);
    return r;
  end function;

  function protocol_id_record_type_to_sulv(v : protocol_id_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 8) := v.unused0;
    r(7 downto 0) := v.id;
    return r;
  end function;

  function sulv_to_protocol_id_record_type(v : std_ulogic_vector) return protocol_id_record_type is
    variable r : protocol_id_record_type;
  begin
    r.unused0 := v(31 downto 8);
    r.id := v(7 downto 0);
    return r;
  end function;

  function protocol_version_record_type_to_sulv(v : protocol_version_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 24) := v.unused0;
    r(23 downto 16) := v.major;
    r(15 downto 8) := v.minor;
    r(7 downto 0) := v.patch;
    return r;
  end function;

  function sulv_to_protocol_version_record_type(v : std_ulogic_vector) return protocol_version_record_type is
    variable r : protocol_version_record_type;
  begin
    r.unused0 := v(31 downto 24);
    r.major := v(23 downto 16);
    r.minor := v(15 downto 8);
    r.patch := v(7 downto 0);
    return r;
  end function;

  function fw_version_record_type_to_sulv(v : fw_version_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 24) := v.unused0;
    r(23 downto 16) := v.major;
    r(15 downto 8) := v.minor;
    r(7 downto 0) := v.patch;
    return r;
  end function;

  function sulv_to_fw_version_record_type(v : std_ulogic_vector) return fw_version_record_type is
    variable r : fw_version_record_type;
  begin
    r.unused0 := v(31 downto 24);
    r.major := v(23 downto 16);
    r.minor := v(15 downto 8);
    r.patch := v(7 downto 0);
    return r;
  end function;

  function register_map_version_record_type_to_sulv(v : register_map_version_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 24) := v.unused0;
    r(23 downto 16) := v.major;
    r(15 downto 8) := v.minor;
    r(7 downto 0) := v.patch;
    return r;
  end function;

  function sulv_to_register_map_version_record_type(v : std_ulogic_vector) return register_map_version_record_type is
    variable r : register_map_version_record_type;
  begin
    r.unused0 := v(31 downto 24);
    r.major := v(23 downto 16);
    r.minor := v(15 downto 8);
    r.patch := v(7 downto 0);
    return r;
  end function;

  function capabilities_record_type_to_sulv(v : capabilities_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 8) := v.unused0;
    r(7) := v.bayer;
    r(6) := v.logical_address;
    r(5) := v.stored_patterns;
    r(4) := v.image_corrections;
    r(3) := v.integration_time;
    r(2) := v.monitor_values;
    r(1) := v.bist;
    r(0) := v.generated_patterns;
    return r;
  end function;

  function sulv_to_capabilities_record_type(v : std_ulogic_vector) return capabilities_record_type is
    variable r : capabilities_record_type;
  begin
    r.unused0 := v(31 downto 8);
    r.bayer := v(7);
    r.logical_address := v(6);
    r.stored_patterns := v(5);
    r.image_corrections := v(4);
    r.integration_time := v(3);
    r.monitor_values := v(2);
    r.bist := v(1);
    r.generated_patterns := v(0);
    return r;
  end function;

  function bist_status_record_type_to_sulv(v : bist_status_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 16) := v.unused0;
    r(15 downto 8) := v.error_code;
    r(7) := v.failed;
    r(6 downto 0) := v.test_id;
    return r;
  end function;

  function sulv_to_bist_status_record_type(v : std_ulogic_vector) return bist_status_record_type is
    variable r : bist_status_record_type;
  begin
    r.unused0 := v(31 downto 16);
    r.error_code := v(15 downto 8);
    r.failed := v(7);
    r.test_id := v(6 downto 0);
    return r;
  end function;

  function operating_mode_record_type_to_sulv(v : operating_mode_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 4) := v.unused0;
    r(3 downto 0) := v.camera_mode;
    return r;
  end function;

  function sulv_to_operating_mode_record_type(v : std_ulogic_vector) return operating_mode_record_type is
    variable r : operating_mode_record_type;
  begin
    r.unused0 := v(31 downto 4);
    r.camera_mode := v(3 downto 0);
    return r;
  end function;

  function image_source_record_type_to_sulv(v : image_source_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 4) := v.unused0;
    r(3 downto 0) := v.source;
    return r;
  end function;

  function sulv_to_image_source_record_type(v : std_ulogic_vector) return image_source_record_type is
    variable r : image_source_record_type;
  begin
    r.unused0 := v(31 downto 4);
    r.source := v(3 downto 0);
    return r;
  end function;

  function pattern_record_type_to_sulv(v : pattern_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 3) := v.unused0;
    r(2 downto 0) := v.pattern_id;
    return r;
  end function;

  function sulv_to_pattern_record_type(v : std_ulogic_vector) return pattern_record_type is
    variable r : pattern_record_type;
  begin
    r.unused0 := v(31 downto 3);
    r.pattern_id := v(2 downto 0);
    return r;
  end function;

  function bayer_record_type_to_sulv(v : bayer_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 2) := v.unused0;
    r(1 downto 0) := v.pattern;
    return r;
  end function;

  function sulv_to_bayer_record_type(v : std_ulogic_vector) return bayer_record_type is
    variable r : bayer_record_type;
  begin
    r.unused0 := v(31 downto 2);
    r.pattern := v(1 downto 0);
    return r;
  end function;

  function camera_status_record_type_to_sulv(v : camera_status_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 3) := v.unused0;
    r(2) := v.error_present;
    r(1) := v.bist_running;
    r(0) := v.frame_active;
    return r;
  end function;

  function sulv_to_camera_status_record_type(v : std_ulogic_vector) return camera_status_record_type is
    variable r : camera_status_record_type;
  begin
    r.unused0 := v(31 downto 3);
    r.error_present := v(2);
    r.bist_running := v(1);
    r.frame_active := v(0);
    return r;
  end function;

  function last_error_record_type_to_sulv(v : last_error_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 16) := v.unused0;
    r(15 downto 0) := v.code;
    return r;
  end function;

  function sulv_to_last_error_record_type(v : std_ulogic_vector) return last_error_record_type is
    variable r : last_error_record_type;
  begin
    r.unused0 := v(31 downto 16);
    r.code := v(15 downto 0);
    return r;
  end function;

  function integration_time_record_type_to_sulv(v : integration_time_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.microseconds;
    return r;
  end function;

  function sulv_to_integration_time_record_type(v : std_ulogic_vector) return integration_time_record_type is
    variable r : integration_time_record_type;
  begin
    r.microseconds := v(31 downto 0);
    return r;
  end function;

  function lup_config_record_type_to_sulv(v : lup_config_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 8) := v.unused0;
    r(7) := v.enable;
    r(6 downto 0) := v.threshold;
    return r;
  end function;

  function sulv_to_lup_config_record_type(v : std_ulogic_vector) return lup_config_record_type is
    variable r : lup_config_record_type;
  begin
    r.unused0 := v(31 downto 8);
    r.enable := v(7);
    r.threshold := v(6 downto 0);
    return r;
  end function;

  function image_corrections_record_type_to_sulv(v : image_corrections_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 8) := v.unused0;
    r(7 downto 6) := v.plr;
    r(5 downto 4) := v.corner;
    r(3) := v.binning;
    r(2) := v.gain;
    r(1) := v.offset;
    r(0) := v.bad_pixel;
    return r;
  end function;

  function sulv_to_image_corrections_record_type(v : std_ulogic_vector) return image_corrections_record_type is
    variable r : image_corrections_record_type;
  begin
    r.unused0 := v(31 downto 8);
    r.plr := v(7 downto 6);
    r.corner := v(5 downto 4);
    r.binning := v(3);
    r.gain := v(2);
    r.offset := v(1);
    r.bad_pixel := v(0);
    return r;
  end function;

  function nuc_lut_version_record_type_to_sulv(v : nuc_lut_version_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 8) := v.unused0;
    r(7 downto 0) := v.version;
    return r;
  end function;

  function sulv_to_nuc_lut_version_record_type(v : std_ulogic_vector) return nuc_lut_version_record_type is
    variable r : nuc_lut_version_record_type;
  begin
    r.unused0 := v(31 downto 8);
    r.version := v(7 downto 0);
    return r;
  end function;

  function bp_lut_version_record_type_to_sulv(v : bp_lut_version_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 8) := v.unused0;
    r(7 downto 0) := v.version;
    return r;
  end function;

  function sulv_to_bp_lut_version_record_type(v : std_ulogic_vector) return bp_lut_version_record_type is
    variable r : bp_lut_version_record_type;
  begin
    r.unused0 := v(31 downto 8);
    r.version := v(7 downto 0);
    return r;
  end function;

  function test_pattern_a_version_record_type_to_sulv(v : test_pattern_a_version_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 8) := v.unused0;
    r(7 downto 0) := v.version;
    return r;
  end function;

  function sulv_to_test_pattern_a_version_record_type(v : std_ulogic_vector) return test_pattern_a_version_record_type is
    variable r : test_pattern_a_version_record_type;
  begin
    r.unused0 := v(31 downto 8);
    r.version := v(7 downto 0);
    return r;
  end function;

  function test_pattern_b_version_record_type_to_sulv(v : test_pattern_b_version_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 8) := v.unused0;
    r(7 downto 0) := v.version;
    return r;
  end function;

  function sulv_to_test_pattern_b_version_record_type(v : std_ulogic_vector) return test_pattern_b_version_record_type is
    variable r : test_pattern_b_version_record_type;
  begin
    r.unused0 := v(31 downto 8);
    r.version := v(7 downto 0);
    return r;
  end function;

  function image_size_record_type_to_sulv(v : image_size_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 16) := v.height;
    r(15 downto 0) := v.width;
    return r;
  end function;

  function sulv_to_image_size_record_type(v : std_ulogic_vector) return image_size_record_type is
    variable r : image_size_record_type;
  begin
    r.height := v(31 downto 16);
    r.width := v(15 downto 0);
    return r;
  end function;

  function tc_counter_record_type_to_sulv(v : tc_counter_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.count;
    return r;
  end function;

  function sulv_to_tc_counter_record_type(v : std_ulogic_vector) return tc_counter_record_type is
    variable r : tc_counter_record_type;
  begin
    r.count := v(31 downto 0);
    return r;
  end function;

  function last_tc_id_record_type_to_sulv(v : last_tc_id_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 8) := v.unused0;
    r(7 downto 0) := v.id;
    return r;
  end function;

  function sulv_to_last_tc_id_record_type(v : std_ulogic_vector) return last_tc_id_record_type is
    variable r : last_tc_id_record_type;
  begin
    r.unused0 := v(31 downto 8);
    r.id := v(7 downto 0);
    return r;
  end function;

  function last_tc_status_record_type_to_sulv(v : last_tc_status_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 5) := v.unused0;
    r(4) := v.crc_error;
    r(3) := v.length_error;
    r(2) := v.id_error;
    r(1) := v.data_error;
    r(0) := v.ack;
    return r;
  end function;

  function sulv_to_last_tc_status_record_type(v : std_ulogic_vector) return last_tc_status_record_type is
    variable r : last_tc_status_record_type;
  begin
    r.unused0 := v(31 downto 5);
    r.crc_error := v(4);
    r.length_error := v(3);
    r.id_error := v(2);
    r.data_error := v(1);
    r.ack := v(0);
    return r;
  end function;

  function frame_counter_record_type_to_sulv(v : frame_counter_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.count;
    return r;
  end function;

  function sulv_to_frame_counter_record_type(v : std_ulogic_vector) return frame_counter_record_type is
    variable r : frame_counter_record_type;
  begin
    r.count := v(31 downto 0);
    return r;
  end function;

  function abort_counter_record_type_to_sulv(v : abort_counter_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.count;
    return r;
  end function;

  function sulv_to_abort_counter_record_type(v : std_ulogic_vector) return abort_counter_record_type is
    variable r : abort_counter_record_type;
  begin
    r.count := v(31 downto 0);
    return r;
  end function;

  function command_error_counter_record_type_to_sulv(v : command_error_counter_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.count;
    return r;
  end function;

  function sulv_to_command_error_counter_record_type(v : std_ulogic_vector) return command_error_counter_record_type is
    variable r : command_error_counter_record_type;
  begin
    r.count := v(31 downto 0);
    return r;
  end function;

  function uptime_seconds_record_type_to_sulv(v : uptime_seconds_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.seconds;
    return r;
  end function;

  function sulv_to_uptime_seconds_record_type(v : std_ulogic_vector) return uptime_seconds_record_type is
    variable r : uptime_seconds_record_type;
  begin
    r.seconds := v(31 downto 0);
    return r;
  end function;

  function monitor_valid_record_type_to_sulv(v : monitor_valid_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 9) := v.unused0;
    r(8) := v.power_temperature;
    r(7) := v.fpga_temperature;
    r(6) := v.input_5v_current;
    r(5) := v.io_3v3_voltage;
    r(4) := v.io_3v3_current;
    r(3) := v.core_1v2_voltage;
    r(2) := v.core_1v2_current;
    r(1) := v.vdd20_voltage;
    r(0) := v.detector_temperature;
    return r;
  end function;

  function sulv_to_monitor_valid_record_type(v : std_ulogic_vector) return monitor_valid_record_type is
    variable r : monitor_valid_record_type;
  begin
    r.unused0 := v(31 downto 9);
    r.power_temperature := v(8);
    r.fpga_temperature := v(7);
    r.input_5v_current := v(6);
    r.io_3v3_voltage := v(5);
    r.io_3v3_current := v(4);
    r.core_1v2_voltage := v(3);
    r.core_1v2_current := v(2);
    r.vdd20_voltage := v(1);
    r.detector_temperature := v(0);
    return r;
  end function;

  function temp_detector_record_type_to_sulv(v : temp_detector_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.temp_detector;
    return r;
  end function;

  function sulv_to_temp_detector_record_type(v : std_ulogic_vector) return temp_detector_record_type is
    variable r : temp_detector_record_type;
  begin
    r.temp_detector := v(31 downto 0);
    return r;
  end function;

  function vdd20_voltage_record_type_to_sulv(v : vdd20_voltage_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.vdd20_voltage;
    return r;
  end function;

  function sulv_to_vdd20_voltage_record_type(v : std_ulogic_vector) return vdd20_voltage_record_type is
    variable r : vdd20_voltage_record_type;
  begin
    r.vdd20_voltage := v(31 downto 0);
    return r;
  end function;

  function core_1v2_current_record_type_to_sulv(v : core_1v2_current_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.core_1v2_current;
    return r;
  end function;

  function sulv_to_core_1v2_current_record_type(v : std_ulogic_vector) return core_1v2_current_record_type is
    variable r : core_1v2_current_record_type;
  begin
    r.core_1v2_current := v(31 downto 0);
    return r;
  end function;

  function core_1v2_voltage_record_type_to_sulv(v : core_1v2_voltage_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.core_1v2_voltage;
    return r;
  end function;

  function sulv_to_core_1v2_voltage_record_type(v : std_ulogic_vector) return core_1v2_voltage_record_type is
    variable r : core_1v2_voltage_record_type;
  begin
    r.core_1v2_voltage := v(31 downto 0);
    return r;
  end function;

  function io_3v3_current_record_type_to_sulv(v : io_3v3_current_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.io_3v3_current;
    return r;
  end function;

  function sulv_to_io_3v3_current_record_type(v : std_ulogic_vector) return io_3v3_current_record_type is
    variable r : io_3v3_current_record_type;
  begin
    r.io_3v3_current := v(31 downto 0);
    return r;
  end function;

  function io_3v3_voltage_record_type_to_sulv(v : io_3v3_voltage_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.io_3v3_voltage;
    return r;
  end function;

  function sulv_to_io_3v3_voltage_record_type(v : std_ulogic_vector) return io_3v3_voltage_record_type is
    variable r : io_3v3_voltage_record_type;
  begin
    r.io_3v3_voltage := v(31 downto 0);
    return r;
  end function;

  function input_5v_current_record_type_to_sulv(v : input_5v_current_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.input_5v_current;
    return r;
  end function;

  function sulv_to_input_5v_current_record_type(v : std_ulogic_vector) return input_5v_current_record_type is
    variable r : input_5v_current_record_type;
  begin
    r.input_5v_current := v(31 downto 0);
    return r;
  end function;

  function temp_fpga_record_type_to_sulv(v : temp_fpga_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.temp_fpga;
    return r;
  end function;

  function sulv_to_temp_fpga_record_type(v : std_ulogic_vector) return temp_fpga_record_type is
    variable r : temp_fpga_record_type;
  begin
    r.temp_fpga := v(31 downto 0);
    return r;
  end function;

  function temp_power_record_type_to_sulv(v : temp_power_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.temp_power;
    return r;
  end function;

  function sulv_to_temp_power_record_type(v : std_ulogic_vector) return temp_power_record_type is
    variable r : temp_power_record_type;
  begin
    r.temp_power := v(31 downto 0);
    return r;
  end function;

  function spw_rx_packet_counter_record_type_to_sulv(v : spw_rx_packet_counter_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.spw_rx_packet_counter;
    return r;
  end function;

  function sulv_to_spw_rx_packet_counter_record_type(v : std_ulogic_vector) return spw_rx_packet_counter_record_type is
    variable r : spw_rx_packet_counter_record_type;
  begin
    r.spw_rx_packet_counter := v(31 downto 0);
    return r;
  end function;

  function spw_tx_packet_counter_record_type_to_sulv(v : spw_tx_packet_counter_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.spw_tx_packet_counter;
    return r;
  end function;

  function sulv_to_spw_tx_packet_counter_record_type(v : std_ulogic_vector) return spw_tx_packet_counter_record_type is
    variable r : spw_tx_packet_counter_record_type;
  begin
    r.spw_tx_packet_counter := v(31 downto 0);
    return r;
  end function;

  function spw_error_counter_record_type_to_sulv(v : spw_error_counter_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.spw_error_counter;
    return r;
  end function;

  function sulv_to_spw_error_counter_record_type(v : std_ulogic_vector) return spw_error_counter_record_type is
    variable r : spw_error_counter_record_type;
  begin
    r.spw_error_counter := v(31 downto 0);
    return r;
  end function;

  function last_spw_error_record_type_to_sulv(v : last_spw_error_record_type) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    r :=  (others => '0');
    r(31 downto 0) := v.last_spw_error;
    return r;
  end function;

  function sulv_to_last_spw_error_record_type(v : std_ulogic_vector) return last_spw_error_record_type is
    variable r : last_spw_error_record_type;
  begin
    r.last_spw_error := v(31 downto 0);
    return r;
  end function;

  function read_camera(registers_i : camera_in_record_type;
                       address : std_ulogic_vector(addr_width-1 downto 0)
                       ) return std_ulogic_vector is
    variable r : std_ulogic_vector(data_width-1 downto 0);
  begin
    case to_integer(unsigned(address)) is
      when device_id_addr => r:= device_id_record_type_to_sulv(registers_i.device_id);
      when destination_address_addr => r:= destination_address_record_type_to_sulv(registers_i.destination_address);
      when protocol_id_addr => r:= protocol_id_record_type_to_sulv(registers_i.protocol_id);
      when protocol_version_addr => r:= protocol_version_record_type_to_sulv(registers_i.protocol_version);
      when fw_version_addr => r:= fw_version_record_type_to_sulv(registers_i.fw_version);
      when register_map_version_addr => r:= register_map_version_record_type_to_sulv(registers_i.register_map_version);
      when capabilities_addr => r:= capabilities_record_type_to_sulv(registers_i.capabilities);
      when bist_status_addr => r:= bist_status_record_type_to_sulv(registers_i.bist_status);
      when operating_mode_addr => r:= operating_mode_record_type_to_sulv(registers_i.operating_mode);
      when image_source_addr => r:= image_source_record_type_to_sulv(registers_i.image_source);
      when pattern_addr => r:= pattern_record_type_to_sulv(registers_i.pattern);
      when bayer_addr => r:= bayer_record_type_to_sulv(registers_i.bayer);
      when camera_status_addr => r:= camera_status_record_type_to_sulv(registers_i.camera_status);
      when last_error_addr => r:= last_error_record_type_to_sulv(registers_i.last_error);
      when integration_time_addr => r:= integration_time_record_type_to_sulv(registers_i.integration_time);
      when lup_config_addr => r:= lup_config_record_type_to_sulv(registers_i.lup_config);
      when image_corrections_addr => r:= image_corrections_record_type_to_sulv(registers_i.image_corrections);
      when nuc_lut_version_addr => r:= nuc_lut_version_record_type_to_sulv(registers_i.nuc_lut_version);
      when bp_lut_version_addr => r:= bp_lut_version_record_type_to_sulv(registers_i.bp_lut_version);
      when test_pattern_a_version_addr => r:= test_pattern_a_version_record_type_to_sulv(registers_i.test_pattern_a_version);
      when test_pattern_b_version_addr => r:= test_pattern_b_version_record_type_to_sulv(registers_i.test_pattern_b_version);
      when image_size_addr => r:= image_size_record_type_to_sulv(registers_i.image_size);
      when tc_counter_addr => r:= tc_counter_record_type_to_sulv(registers_i.tc_counter);
      when last_tc_id_addr => r:= last_tc_id_record_type_to_sulv(registers_i.last_tc_id);
      when last_tc_status_addr => r:= last_tc_status_record_type_to_sulv(registers_i.last_tc_status);
      when frame_counter_addr => r:= frame_counter_record_type_to_sulv(registers_i.frame_counter);
      when abort_counter_addr => r:= abort_counter_record_type_to_sulv(registers_i.abort_counter);
      when command_error_counter_addr => r:= command_error_counter_record_type_to_sulv(registers_i.command_error_counter);
      when uptime_seconds_addr => r:= uptime_seconds_record_type_to_sulv(registers_i.uptime_seconds);
      when monitor_valid_addr => r:= monitor_valid_record_type_to_sulv(registers_i.monitor_valid);
      when temp_detector_addr => r:= temp_detector_record_type_to_sulv(registers_i.temp_detector);
      when vdd20_voltage_addr => r:= vdd20_voltage_record_type_to_sulv(registers_i.vdd20_voltage);
      when core_1v2_current_addr => r:= core_1v2_current_record_type_to_sulv(registers_i.core_1v2_current);
      when core_1v2_voltage_addr => r:= core_1v2_voltage_record_type_to_sulv(registers_i.core_1v2_voltage);
      when io_3v3_current_addr => r:= io_3v3_current_record_type_to_sulv(registers_i.io_3v3_current);
      when io_3v3_voltage_addr => r:= io_3v3_voltage_record_type_to_sulv(registers_i.io_3v3_voltage);
      when input_5v_current_addr => r:= input_5v_current_record_type_to_sulv(registers_i.input_5v_current);
      when temp_fpga_addr => r:= temp_fpga_record_type_to_sulv(registers_i.temp_fpga);
      when temp_power_addr => r:= temp_power_record_type_to_sulv(registers_i.temp_power);
      when spw_rx_packet_counter_addr => r:= spw_rx_packet_counter_record_type_to_sulv(registers_i.spw_rx_packet_counter);
      when spw_tx_packet_counter_addr => r:= spw_tx_packet_counter_record_type_to_sulv(registers_i.spw_tx_packet_counter);
      when spw_error_counter_addr => r:= spw_error_counter_record_type_to_sulv(registers_i.spw_error_counter);
      when last_spw_error_addr => r:= last_spw_error_record_type_to_sulv(registers_i.last_spw_error);
      when others => r := (others => '0');
    end case;
    return r;
  end function;

end package body;
