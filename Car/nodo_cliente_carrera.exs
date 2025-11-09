defmodule NodoClienteCarrera do

  Code.require_file("car.ex", __DIR__)
  Code.require_file("carrera.exs", __DIR__)
  # Configura aquí las IPs
  @nodo_servidor :"nodoservidor@192.168.18.159"   # IP del servidor
  @servicio {:servicio_carrera, @nodo_servidor}

  def main() do
    IO.puts("CLIENTE node() = #{inspect(node())}")
    IO.puts("CLIENTE: intentando conectar a #{inspect(@nodo_servidor)}")

    case Node.connect(@nodo_servidor) do
      true     -> IO.puts("CLIENTE: conectado."); iniciar_produccion()
      false    -> IO.puts("CLIENTE: no se pudo conectar (cookie/puertos/ACL).")
      :ignored -> IO.puts("CLIENTE: :ignored (arranca con --name y --cookie).")
    end
  end

  defp iniciar_produccion do
    autos = Carrera.lista_autos()

    send(@servicio, {self(), {:carrera, :secuencial, autos}})
    imprimir(:secuencial)

    send(@servicio, {self(), {:carrera, :concurrente, autos}})
    imprimir(:concurrente)

    send(@servicio, {self(), :fin})
    esperar_fin()
  end

  defp imprimir(tipo) do
    receive do
      {:ok, ^tipo, ranking} ->
        IO.puts("\nRanking #{tipo}:")
        Enum.each(ranking, fn {piloto, tiempo} -> IO.puts("  #{piloto} - #{tiempo} ms") end)

      otro ->
        IO.puts("CLIENTE: respuesta inesperada #{inspect(otro)}")
        imprimir(tipo)
    after
      30_000 -> IO.puts("CLIENTE: timeout esperando #{tipo}")
    end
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

NodoClienteCarrera.main()
