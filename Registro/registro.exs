Code.require_file("benchmark.ex", _DIR_)
#Code.require_file("usuario.ex", _DIR_)
defmodule Registro do

  def validar(%Usuario{email: email, edad: edad, nombre: nombre}) do
    :timer.sleep(Enum.random(3000..10000))
     cond do
      nombre == "" or is_nil(nombre) ->
          {email, {:error, ["nombre vacío"]}}

      edad < 0 ->
          {email, {:error, ["edad negativa"]}}

      not String.contains?(email, "@") ->
         {email, {:error, ["correo inválido"]}}

      true ->
         {email, :ok}
    end
  end

  def registro_secuencial(usuario) do
    Enum.map(usuario, &validar/1)
  end


  def registro_concurrente(registro) do
    registro
    |> Enum.map(fn usuario ->
      Task.async(fn -> validar(usuario) end)
    end)
    |> Task.await_many(:infinity)
  end

  def lista_usuarios do
    [
      %Usuario{email: "laura@gmail.com", edad: 18, nombre: "Laura"},
      %Usuario{email: "valen@gmail.com", edad: -20, nombre: "Valentina"},
      %Usuario{email: "diana@gmail.com", edad: 30, nombre: "Diana"},
      %Usuario{email: "tobygmail.com", edad: 9, nombre: "Toby"}
    ]
  end

  def iniciar do
    usuarios = lista_usuarios()

    IO.puts("\nValidación de #{length(usuarios)} usuarios...\n")

    tiempo_seq = Benchmark.determinar_tiempo_ejecucion({Registro, :registro_secuencial, [usuarios]})
    tiempo_conc = Benchmark.determinar_tiempo_ejecucion({Registro, :registro_concurrente, [usuarios]})

    speedup = tiempo_seq / tiempo_conc

   resultado = Registro.registro_concurrente(usuarios)
    IO.puts("\nResultados de validación:")
    Enum.each(resultado, fn {email, estado} ->
      IO.puts(" #{email} => #{inspect(estado)}")
    end)

    IO.puts("Ejecución secuencial: #{Float.round(tiempo_seq / 1_000_000, 3)} s")
    IO.puts("Ejecución concurrente: #{Float.round(tiempo_conc / 1_000_000, 3)} s")
    IO.puts("Speedup: #{Float.round(speedup, 2)}x\n")


  end
end
Registro.iniciar()
