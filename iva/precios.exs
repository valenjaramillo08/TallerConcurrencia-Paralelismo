Code.require_file("producto.ex", __DIR__)
Code.require_file("benchmark.ex", __DIR__)

defmodule Precios do

  def calcular_precio(%Producto{nombre: nombre, precio_sin_iva: precio_sin_iva, iva: iva}) do
    :timer.sleep(1)
    precio_final = precio_sin_iva * (1 + iva)
    {nombre, precio_final}
  end


  def precios_secuencial(lista) do
    Enum.map(lista, &calcular_precio/1)
  end


  def precios_concurrente(lista) do
    lista
    |> Enum.map(fn producto ->
      Task.async(fn -> calcular_precio(producto) end)
    end)
    |> Task.await_many()
  end

  def lista_productos do
    [
      %Producto{nombre: "Laptop", stock: 10, precio_sin_iva: 3500.0, iva: 0.19},
      %Producto{nombre: "Mouse", stock: 50, precio_sin_iva: 80.0, iva: 0.19},
      %Producto{nombre: "Teclado", stock: 30, precio_sin_iva: 120.0, iva: 0.19},
      %Producto{nombre: "Monitor", stock: 20, precio_sin_iva: 900.0, iva: 0.19},
      %Producto{nombre: "Impresora", stock: 15, precio_sin_iva: 1100.0, iva: 0.19}
    ]
  end

  def iniciar do
    productos = lista_productos()

    IO.puts("\nCalculando precios de #{length(productos)} productos...\n")

    tiempo_seq = Benchmark.determinar_tiempo_ejecucion({Precios, :precios_secuencial, [productos]})
    tiempo_conc = Benchmark.determinar_tiempo_ejecucion({Precios, :precios_concurrente, [productos]})

    speedup = Benchmark.calcular_speedup(tiempo_conc, tiempo_seq) |> Float.round(2)

    IO.puts("Ejecución secuencial: #{Float.round(tiempo_seq / 1_000_000, 3)} s")
    IO.puts("Ejecución concurrente: #{Float.round(tiempo_conc / 1_000_000, 3)} s")
    IO.puts("Speedup: #{Float.round(speedup, 2)}x\n")

    IO.puts("Ejemplo de resultados:")
    precios_concurrente(productos)
    |> Enum.each(fn {nombre, precio} ->
      IO.puts("  #{nombre}: $#{Float.round(precio, 2)}")
    end)

    msg = Benchmark.generar_mensaje(tiempo_conc, tiempo_seq)
    IO.puts("\n" <> msg)
  end
end


Precios.iniciar()
