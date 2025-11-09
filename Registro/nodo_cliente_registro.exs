defmodule NodoClienteRegistro do
  @nodo_servidor :"nodoservidor@192.168.18.159"   # ← IP del servidor
  @servicio {:servicio_registro, @nodo_servidor}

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
        IO.puts("\nResultados de validación (concurrente remoto):")
        Enum.each(resultado, fn {email, estado} ->
          IO.puts("  #{email} => #{inspect(estado)}")
        end)

        IO.puts("\nEjecución secuencial:  #{Float.round(t_seq  / 1_000_000, 3)} s")
        IO.puts("Ejecución concurrente: #{Float.round(t_conc / 1_000_000, 3)} s")
        IO.puts("Speedup: #{Float.round(speedup, 2)}x\n")

      other ->
        IO.puts("CLIENTE: respuesta inesperada #{inspect(other)}")
    after
      60_000 -> IO.puts("CLIENTE: timeout esperando resultados (recuerda que validar duerme 3–10 s por usuario)")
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

NodoClienteRegistro.main()
