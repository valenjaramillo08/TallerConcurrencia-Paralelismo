defmodule NodoServidorCarrera do
  Code.require_file("car.ex", __DIR__)
  Code.require_file("carrera.exs", __DIR__)
  @nombre_proceso :servicio_carrera

  def main do
    IO.puts("SERVIDOR node() = #{inspect(node())}")
    Process.register(self(), @nombre_proceso)
    IO.puts("SERVIDOR: proceso registrado como #{@nombre_proceso}")
    loop()
  end

  defp loop do
    receive do
      {from, {:carrera, :secuencial, autos}} ->
        send(from, {:ok, :secuencial, Carrera.carrera_secuencial(autos)})
        loop()

      {from, {:carrera, :concurrente, autos}} ->
        send(from, {:ok, :concurrente, Carrera.carrera_concurrente(autos)})
        loop()

      {from, :fin} ->
        send(from, :fin)
        loop()

      other ->
        IO.puts("SERVIDOR: mensaje desconocido #{inspect(other)}")
        loop()
    end
  end
end

NodoServidorCarrera.main()
