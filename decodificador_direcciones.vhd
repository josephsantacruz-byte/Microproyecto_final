library ieee;
use ieee.std_logic_1164.all;

entity decodificador_direcciones is
    port (
        direccion_datos         : in  std_logic_vector(7 downto 0);
        escribir_memoria        : in  std_logic; -- orden de escritura de la unidad de control
        origen_dato_registro    : in  std_logic; -- '0' resultado alu, '1' dato leido
        dato_alu                : in  std_logic_vector(7 downto 0);
        dato_ram                : in  std_logic_vector(7 downto 0);
        dato_entrada_control    : in  std_logic_vector(7 downto 0);
        habilitar_escritura_ram : out std_logic; -- activa escritura solo en ram
        habilitar_salida_io     : out std_logic; -- activa escritura en salidas de luz y ventilacion
        dato_para_registro      : out std_logic_vector(7 downto 0) -- dato final hacia el banco de registros
    );
end decodificador_direcciones;

architecture comportamiento of decodificador_direcciones is
    signal dato_lectura_seleccionado : std_logic_vector(7 downto 0);
begin

    -- Selecciona la fuente de lectura segun la direccion de datos
    -- Direccion x"0E" lee entradas/modo/temporizador; el resto lee de la memoria ram
    process (direccion_datos, dato_ram, dato_entrada_control)
    begin
        if direccion_datos = x"0E" then
            dato_lectura_seleccionado <= dato_entrada_control;
        else
            dato_lectura_seleccionado <= dato_ram;
        end if;
    end process;

    -- Dirige la escritura hacia la memoria ram o hacia el registro de salidas (direccion x"0F")
    process (direccion_datos, escribir_memoria)
    begin
        habilitar_escritura_ram <= '0';
        habilitar_salida_io     <= '0';

        if escribir_memoria = '1' then
            if direccion_datos = x"0F" then
                habilitar_salida_io <= '1';
            else
                habilitar_escritura_ram <= '1';
            end if;
        end if;
    end process;

    -- Multiplexor final hacia el banco de registros
    dato_para_registro <= dato_lectura_seleccionado when origen_dato_registro = '1' else dato_alu;

end comportamiento;