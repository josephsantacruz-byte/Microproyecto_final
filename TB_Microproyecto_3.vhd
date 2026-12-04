library ieee;
use ieee.std_logic_1164.all;

entity TB_Microproyecto_3 is
end TB_Microproyecto_3;

architecture simulacion of TB_Microproyecto_3 is

    -- Reloj de 50 MHz (periodo de 20 ns)
    constant PERIODO_RELOJ   : time    := 20 ns;
    -- Valor reducido para simular rapido el cambio de turno automatico
    constant CICLOS_SIM_AUTO : integer := 50;

    signal reloj            : std_logic := '0';
    signal reinicio_n       : std_logic := '0';
    signal interruptor_modo : std_logic := '0';
    signal interruptor_luz  : std_logic := '0';
    signal interruptor_vent : std_logic := '0';

    signal salida_luz       : std_logic;
    signal salida_vent      : std_logic;
    signal depuracion_pc    : std_logic_vector(7 downto 0);
    signal depuracion_ir    : std_logic_vector(7 downto 0);
    signal depuracion_cero  : std_logic;

    signal sim_terminada    : boolean := false;

begin

    -- Instancia del microcontrolador bajo prueba (DUT)
    dut : entity work.microcontrolador_principal
        generic map (
            ciclos_cinco_segundos => CICLOS_SIM_AUTO
        )
        port map (
            reloj            => reloj,
            reinicio_n       => reinicio_n,
            interruptor_modo => interruptor_modo,
            interruptor_luz  => interruptor_luz,
            interruptor_vent => interruptor_vent,
            salida_luz       => salida_luz,
            salida_vent      => salida_vent,
            depuracion_pc    => depuracion_pc,
            depuracion_ir    => depuracion_ir,
            depuracion_cero  => depuracion_cero
        );

    -- Generador de reloj
    proc_reloj : process
    begin
        while not sim_terminada loop
            reloj <= '0';
            wait for PERIODO_RELOJ / 2;
            reloj <= '1';
            wait for PERIODO_RELOJ / 2;
        end loop;
        wait;
    end process;

    -- Estimulos y verificaciones automaticas
    proc_estimulos : process
        variable estado_luz_anterior : std_logic;
        variable cambio_detectado    : boolean;

        procedure esperar_ciclos(n : natural) is
        begin
            for i in 1 to n loop
                wait until rising_edge(reloj);
            end loop;
        end procedure;
    begin

        -- Prueba 1: Reinicio
        reinicio_n       <= '0';
        interruptor_modo <= '0';
        interruptor_luz  <= '0';
        interruptor_vent <= '0';
        esperar_ciclos(3);

        assert (salida_luz = '0' and salida_vent = '0' and depuracion_pc = x"00")
            report "ERROR Prueba 1: Las salidas o el PC no quedaron en 0 tras reinicio."
            severity error;
        report "OK Prueba 1: Reinicio verificado." severity note;

        -- Liberar reinicio (el lazo de 3 instrucciones toma 9 ciclos por vuelta; damos 15 de margen)
        reinicio_n <= '1';
        esperar_ciclos(15);

        -- Prueba 2: Modo manual
        interruptor_modo <= '0';

        -- Caso 2a: Solo luz encendida
        interruptor_luz  <= '1';
        interruptor_vent <= '0';
        esperar_ciclos(15);
        assert (salida_luz = '1' and salida_vent = '0')
            report "ERROR Prueba 2a: Se esperaba salida_luz=1, salida_vent=0."
            severity error;

        -- Caso 2b: Solo ventilador encendido
        interruptor_luz  <= '0';
        interruptor_vent <= '1';
        esperar_ciclos(15);
        assert (salida_luz = '0' and salida_vent = '1')
            report "ERROR Prueba 2b: Se esperaba salida_luz=0, salida_vent=1."
            severity error;

        -- Caso 2c: Ambos encendidos
        interruptor_luz  <= '1';
        interruptor_vent <= '1';
        esperar_ciclos(15);
        assert (salida_luz = '1' and salida_vent = '1')
            report "ERROR Prueba 2c: Se esperaba salida_luz=1, salida_vent=1."
            severity error;

        -- Caso 2d: Ambos apagados
        interruptor_luz  <= '0';
        interruptor_vent <= '0';
        esperar_ciclos(15);
        assert (salida_luz = '0' and salida_vent = '0')
            report "ERROR Prueba 2d: Se esperaba salida_luz=0, salida_vent=0."
            severity error;

        report "OK Prueba 2: Todas las combinaciones de modo manual funcionan." severity note;

        -- Prueba 3: Modo automatico (alternancia cada CICLOS_SIM_AUTO ciclos)
        interruptor_modo <= '1';
        interruptor_luz  <= '1';
        interruptor_vent <= '1';

        -- Esperar a que la CPU refleje el modo automatico (solo una salida activa)
        for i in 1 to 25 loop
            wait until rising_edge(reloj);
            exit when (salida_luz /= salida_vent);
        end loop;
        assert (salida_luz /= salida_vent)
            report "ERROR Prueba 3a: En modo automatico las salidas deben ser opuestas."
            severity error;

        -- Verificar primer cambio de turno
        estado_luz_anterior := salida_luz;
        cambio_detectado    := false;
        for i in 1 to (CICLOS_SIM_AUTO + 25) loop
            wait until rising_edge(reloj);
            if (salida_luz = not estado_luz_anterior) and (salida_vent = estado_luz_anterior) then
                cambio_detectado := true;
                exit;
            end if;
        end loop;
        assert cambio_detectado
            report "ERROR Prueba 3b: No se detecto el primer cambio de turno automatico."
            severity error;

        -- Verificar segundo cambio de turno para confirmar ciclo completo
        estado_luz_anterior := salida_luz;
        cambio_detectado    := false;
        for i in 1 to (CICLOS_SIM_AUTO + 25) loop
            wait until rising_edge(reloj);
            if (salida_luz = not estado_luz_anterior) and (salida_vent = estado_luz_anterior) then
                cambio_detectado := true;
                exit;
            end if;
        end loop;
        assert cambio_detectado
            report "ERROR Prueba 3c: No se detecto el segundo cambio de turno automatico."
            severity error;

        report "OK Prueba 3: Modo automatico alterna correctamente e ignora interruptores manuales." severity note;

        -- Fin de simulacion
        esperar_ciclos(10);
        report "=== SIMULACION COMPLETADA EXITOSAMENTE ===" severity note;
        sim_terminada <= true;
        wait;
    end process;

end simulacion;
