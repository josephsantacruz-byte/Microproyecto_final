library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity control_tiempo_salidas is
    generic (
        -- 250000000 ciclos equivalen a 5 segundos con un reloj de 50 MHz
        ciclos_cinco_segundos : integer := 250000000
    );
    port (
        reloj              : in  std_logic;
        reinicio_n         : in  std_logic;
        interruptor_modo   : in  std_logic; -- '0' modo manual, '1' modo automatico
        interruptor_luz    : in  std_logic; -- activacion manual de luz
        interruptor_vent   : in  std_logic; -- activacion manual de ventilacion
        escribir_salida    : in  std_logic; -- '1' cuando el procesador escribe en la salida mapeada
        dato_desde_cpu     : in  std_logic_vector(7 downto 0); -- bit 0 luz, bit 1 ventilador
        estado_entrada_out : out std_logic_vector(7 downto 0); -- dato leido por el procesador
        salida_luz         : out std_logic; -- orden hacia etapa de luz
        salida_vent        : out std_logic  -- orden hacia etapa de ventilacion
    );
end control_tiempo_salidas;

architecture comportamiento of control_tiempo_salidas is
    signal contador_ciclos : integer range 0 to ciclos_cinco_segundos := 0;
    signal turno_automatico  : std_logic := '0'; -- '0' toca luz, '1' toca ventilador
    signal luz_calculada   : std_logic := '0';
    signal vent_calculada  : std_logic := '0';
    signal luz_registrada  : std_logic := '0';
    signal vent_registrada : std_logic := '0';
begin

    -- Contador de tiempo para cambiar de turno cada 5 segundos
    process (reloj, reinicio_n)
    begin
        if reinicio_n = '0' then
            contador_ciclos <= 0;
            turno_automatico <= '0';
        elsif rising_edge(reloj) then
            if contador_ciclos >= ciclos_cinco_segundos - 1 then
                contador_ciclos <= 0;
                turno_automatico <= not turno_automatico; -- alterna entre luz y ventilador
            else
                contador_ciclos <= contador_ciclos + 1;
            end if;
        end if;
    end process;

    -- Calcula el estado objetivo segun modo manual o automatico
    process (interruptor_modo, interruptor_luz, interruptor_vent, turno_automatico)
    begin
        if interruptor_modo = '0' then
            -- Modo manual: cada interruptor gobierna su salida directamente
            luz_calculada  <= interruptor_luz;
            vent_calculada <= interruptor_vent;
        else
            -- Modo automatico: alterna cada 5 segundos sin importar interruptores manuales
            if turno_automatico = '0' then
                luz_calculada  <= '1';
                vent_calculada <= '0';
            else
                luz_calculada  <= '0';
                vent_calculada <= '1';
            end if;
        end if;
    end process;

    -- Entrega el estado actual al bus de datos cuando se lee la direccion de entrada/salida
    estado_entrada_out <= (7 downto 2 => '0') & vent_calculada & luz_calculada;

    -- Guarda las salidas finales cuando el procesador escribe en la direccion de salida
    process (reloj, reinicio_n)
    begin
        if reinicio_n = '0' then
            luz_registrada  <= '0';
            vent_registrada <= '0';
        elsif rising_edge(reloj) then
            if escribir_salida = '1' then
                luz_registrada  <= dato_desde_cpu(0);
                vent_registrada <= dato_desde_cpu(1);
            end if;
        end if;
    end process;

    salida_luz  <= luz_registrada;
    salida_vent <= vent_registrada;

end comportamiento;