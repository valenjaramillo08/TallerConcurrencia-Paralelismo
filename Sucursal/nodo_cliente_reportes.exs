defmodule NodoClienteReportes do
  @nodo_servidor :"nodoservidor@192.168.18.159"   
  @servicio {:servicio_reportes, @nodo_servidor}

  def main do
    IO.puts("CLIENTE node() = #{inspect(node())}")
    IO.puts("CLIENTE: conectando a #{inspect(@nodo_servidor)}")

    case Node.connect(@nodo_servidor) do
      true  -> IO.puts("CLIENTE: conectado."); run()
      false -> IO.puts("CLIENTE: no se pudo conectar (cookie/puertos/red).")
      :ignored -> IO.puts("CLIENTE: :ignored (arranca con --name y --cookie).")
    end
  end

  defp run do
    send(@servicio, {self(), :run})

    receive do
      {:ok, %{t_seq: t_seq, t_conc: t_conc, speedup: speedup, resultado: resultado}} ->
        IO.puts("\nSucursales (resultado concurrente):")
        Enum.each(resultado, fn {id, msg} ->
          IO.puts("  Reporte listo de sucursal #{id}: #{msg}")
        end)

        IO.puts("\nEjecución secuencial:  #{Float.round(t_seq  / 1_000_000, 3)} s")
        IO.puts("Ejecución concurrente: #{Float.round(t_conc / 1_000_000, 3)} s")
        IO.puts("Speedup: #{Float.round(speedup, 2)}x\n")

      other ->
        IO.puts("CLIENTE: respuesta inesperada #{inspect(other)}")
    after
      30_000 -> IO.puts("CLIENTE: timeout esperando resultados")
    end

    send(@servicio, {self(), :fin})
    esperar_fin()
  end

  defp esperar_fin do
    receive do
      :fin -> IO.puts("CLIENTE: fin recibido.")
      _    -> esperar_fin()
    after
      5_000 -> IO.puts("CLIENTE: timeout esperando :fin")
    end
  end
end

NodoClienteReportes.main()
