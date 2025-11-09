defmodule NodoClienteDescuentos do
  @nodo_servidor :"nodoservidor@192.168.18.159"  # ← IP del SERVIDOR
  @servicio {:servicio_descuentos, @nodo_servidor}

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
      {:ok, %{t_sec: t_sec, t_conc: t_conc, speedup: speed, msg: msg, seq: seq, conc: conc}} ->
        IO.puts("Totales con mejor descuento (una sola regla):")
        IO.puts("Tiempo secuencial:  #{t_sec} μs (#{Float.round(t_sec/1000, 1)} ms)")
        IO.puts("Tiempo concurrente: #{t_conc} μs (#{Float.round(t_conc/1000, 1)} ms)")
        IO.puts("Speedup: #{Float.round(speed, 2)}x (concurrente vs secuencial)\n")
        IO.puts(msg <> "\n")

        IO.puts("— Detalle por carrito (secuencial) —")
        Enum.each(seq, fn {id, total, regla} ->
          IO.puts("Carrito #{id}: $#{total}  |  regla aplicada: #{etiqueta(regla)}")
        end)

        IO.puts("\n— Detalle por carrito (concurrente) —")
        Enum.each(conc, fn {id, total, regla} ->
          IO.puts("Carrito #{id}: $#{total}  |  regla aplicada: #{etiqueta(regla)}")
        end)

      other ->
        IO.puts("CLIENTE: respuesta inesperada #{inspect(other)}")
    after
      30_000 -> IO.puts("CLIENTE: timeout esperando resultados")
    end

    send(@servicio, {self(), :fin})
    esperar_fin()
  end

  # Mapea el átomo a etiqueta legible (igual que en tu módulo)
  defp etiqueta(:ninguno),   do: "sin descuento"
  defp etiqueta(:bogo),      do: "2x1"
  defp etiqueta(:categoria), do: "% por categoría"
  defp etiqueta(:cupon),     do: "cupón aplicado"
  defp etiqueta(otra),       do: to_string(otra)

  defp esperar_fin do
    receive do
      :fin -> IO.puts("CLIENTE: fin recibido.")
      _    -> esperar_fin()
    after
      5_000 -> IO.puts("CLIENTE: timeout esperando :fin")
    end
  end
end

NodoClienteDescuentos.main()
