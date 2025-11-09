Code.require_file("benchmark.ex", _DIR_)

defmodule Plantilla do

   def render(%Tpl{id: id, nombre: plantilla, vars: vars}) do
    html =Enum.reduce(vars, plantilla, fn {k, v}, acc ->
        String.replace(acc, "{{" <> k <> "}}", v)
      end)
    factor_ms = 5
    Process.sleep(String.length(plantilla) * factor_ms)
    {id, html}
  end

  def plantilla_secuencial(tpl) do
    Enum.map(tpl, &render/1)
  end


  def plantilla_concurrente(tpl) do
    tpl
    |> Enum.map(fn tpl ->
      Task.async(fn -> render(tpl) end)
    end)
    |> Task.await_many()
  end

    def lista_plantillas do
    [
      %Tpl{id: "A1", nombre: "Hola {{user}}, tu saldo es {{saldo}}.", vars: %{"user" => "Laura", "saldo" => "$50"}},
      %Tpl{id: "B2", nombre: "Bienvenida {{user}} al sistema.", vars: %{"user" => "Ana"}},
      %Tpl{id: "C3", nombre: "Producto: {{p}} / Precio: {{precio}}", vars: %{"p" => "Laptop", "precio" => "1200"}},
      %Tpl{id: "D4", nombre: "Reporte generado para {{user}} en fecha {{fecha}}.", vars: %{"user" => "Carlos", "fecha" => "2025-11-07"}}
    ]
  end

  def iniciar do
    plantillas = lista_plantillas()

    IO.puts("\nTransformacion de #{length(plantillas)} plantillas...\n")

    tiempo_seq = Benchmark.determinar_tiempo_ejecucion({Plantilla, :plantilla_secuencial, [plantillas]})
    tiempo_conc = Benchmark.determinar_tiempo_ejecucion({Plantilla, :plantilla_concurrente, [plantillas]})

    speedup = tiempo_seq / tiempo_conc

    resultado = Plantilla.plantilla_concurrente(plantillas)
    IO.puts("\nPlantillas:")
    Enum.each(resultado, fn {id, html} ->
      IO.puts("#{id}: #{html}")
    end)

    IO.puts("Ejecución secuencial: #{Float.round(tiempo_seq / 1_000_000, 3)} s")
    IO.puts("Ejecución concurrente: #{Float.round(tiempo_conc / 1_000_000, 3)} s")
    IO.puts("Speedup: #{Float.round(speedup, 2)}x\n")


  end
end
Plantilla.iniciar()
