library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity memoria_programa is
    port (
        direccion : in  std_logic_vector(7 downto 0);
        dato_out  : out std_logic_vector(7 downto 0)
    );
end memoria_programa;

architecture comportamiento of memoria_programa is
    type arreglo_rom is array (0 to 15) of std_logic_vector(7 downto 0);

    -- Formato de instruccion: [ codigo_operacion (4 bits) | reg_a (2 bits) | reg_b (2 bits) ]
    -- Codigos: 0001 SUMAR, 0010 RESTAR, 0011 Y_LOGICO, 0100 O_LOGICO, 0101 INCREMENTAR, 0110 CARGAR, 0111 GUARDAR, 1000 SALTAR
    -- Registros: 00 = R0 (dato), 01 = R1 (dir 0x0E), 10 = R2 (dir 0x0F), 11 = R3 (dir salto 0x00)
    constant contenido_rom : arreglo_rom := (
        0      => "01100001", -- CARGAR R0 desde direccion en R1 (lee 0x0E: modo/entradas/temporizador)
        1      => "01110010", -- GUARDAR R0 en direccion en R2 (escribe 0x0F: salida_luz y salida_vent)
        2      => "10000011", -- SALTAR a direccion en R3 (vuelve a 0x00 para repetir el ciclo)
        others => "00000000"
    );

    signal indice_dir : integer range 0 to 15;
begin

    indice_dir <= to_integer(unsigned(direccion(3 downto 0)));
    dato_out   <= contenido_rom(indice_dir);

end comportamiento; 	