defmodule NodoClienteResenias do
  @nodo_servidor :"nodoservidor@192.168.18.159"
  @servicio {:servicio_resenias, @nodo_servidor}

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
      {:ok, %{t_seq: t_seq, t_conc: t_conc, speedup: speedup, msg: msg,
              ranking_seq: ranking_seq, ranking_conc: ranking_conc}} ->
        IO.puts("RESULTADOS:")
        IO.puts("Tiempo Secuencial:  #{t_seq} μs (#{Float.round(t_seq/1000, 2)} ms)")
        IO.puts("Tiempo Concurrente: #{t_conc} μs (#{Float.round(t_conc/1000, 2)} ms)")
        IO.puts("Speedup: #{speedup}x (concurrente vs secuencial)\n")
        IO.puts(msg)

        IO.puts("\nRanking SECUENCIAL (alfabético por resumen):")
        Enum.each(ranking_seq, fn {id, resumen} ->
          IO.puts("  #{id} - #{resumen}")
        end)

        IO.puts("\nRanking CONCURRENTE (alfabético por resumen):")
        Enum.each(ranking_conc, fn {id, resumen} ->
          IO.puts("  #{id} - #{resumen}")
        end)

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

NodoClienteResenias.main()
