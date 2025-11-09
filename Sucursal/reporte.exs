Code.require_file("benchmark.ex", _DIR_)
#Code.require_file("sucursal.ex", _DIR_)
defmodule Reporte do

   def generar(%Sucursal{id: id, ventas: _ventas}) do
    :timer.sleep(Enum.random(50..120))
    IO.puts("Reporte listo Sucursal #{id}")
    {id, "reporte generado"}
  end

  def reporte_secuencial(sucursal) do
    Enum.map(sucursal, &generar/1)
  end


  def reporte_concurrente(resenas) do
    resenas
    |> Enum.map(fn sucursal ->
      Task.async(fn -> generar(sucursal) end)
    end)
    |> Task.await_many()
  end

   def lista_sucursales do
    [
      %Sucursal{id: "S1", ventas: [100, 200, 150]},
      %Sucursal{id: "S2", ventas: [80, 120, 90]},
      %Sucursal{id: "S3", ventas: [400, 300, 500]},
      %Sucursal{id: "S4", ventas: [60, 70, 100]}
    ]
  end

  def iniciar do
    sucursales = lista_sucursales()

    IO.puts("\nReportes de #{length(sucursales)} sucursales...\n")

    tiempo_seq = Benchmark.determinar_tiempo_ejecucion({Reporte, :reporte_secuencial, [sucursales]})
    tiempo_conc = Benchmark.determinar_tiempo_ejecucion({Reporte, :reporte_concurrente, [sucursales]})

    speedup = tiempo_seq / tiempo_conc

    resultado = Reporte.reporte_concurrente(sucursales)
    IO.puts("\nSucursales:")
    Enum.each(resultado, fn {id, ventas} ->
    IO.puts(" Reporte listo de sucursal #{id}: #{ventas}")
    end)

    IO.puts("Ejecución secuencial: #{Float.round(tiempo_seq / 1_000_000, 3)} s")
    IO.puts("Ejecución concurrente: #{Float.round(tiempo_conc / 1_000_000, 3)} s")
    IO.puts("Speedup: #{Float.round(speedup, 2)}x\n")


  end

end 
Reporte.iniciar()
