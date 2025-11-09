defmodule NodoClientePreparar do
  @nodo_servidor :"nodoservidor@192.168.18.159"
  @servicio {:servicio_preparar, @nodo_servidor}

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
        IO.puts("\n==== RESULTADOS (remoto) ====")
        IO.puts("Tiempo Secuencial:  #{t_seq} μs (#{Float.round(t_seq/1000, 2)} ms)")
        IO.puts("Tiempo Concurrente: #{t_conc} μs (#{Float.round(t_conc/1000, 2)} ms)")
        IO.puts("Speedup: #{speedup}× (concurrente vs secuencial)\n")
        IO.puts(msg)

        IO.puts("\nRanking SECUENCIAL (por ms asc):")
        Enum.each(ranking_seq, fn {item, prep_ms} -> IO.puts("  #{item} - #{prep_ms} ms") end)

        IO.puts("\nRanking CONCURRENTE (por ms asc):")
        Enum.each(ranking_conc, fn {item, prep_ms} -> IO.puts("  #{item} - #{prep_ms} ms") end)

      other ->
        IO.puts("CLIENTE: respuesta inesperada #{inspect(other)}")
    after
      30_000 ->
        IO.puts("CLIENTE: timeout esperando resultados")
    end

    # Cierra la sesión limpiamente (opcional)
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

NodoClientePreparar.main()
