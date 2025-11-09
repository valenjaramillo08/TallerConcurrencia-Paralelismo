Code.require_file("benchmark.ex", _DIR_)
defmodule Moderacion do

    def moderar(%Comentario{id: id, texto: texto}) do
    :timer.sleep(Enum.random(5..12))

    palabras_prohibidas = ["hp", "mrka", "coca", "marihuana", "heroina", "sexo", "armas", "matar"]
    link = texto =~ ~r/http|www|\.com|\.co/

    longitud = String.length(texto) > 120

    contiene_prohibidas =
      texto
      |> String.downcase()
      |> String.split()
      |> Enum.any?(&(&1 in palabras_prohibidas))

    estado =
      cond do
        contiene_prohibidas -> :rechazado
        link -> :rechazado
        longitud -> :rechazado
        true -> :aprobado
      end

    {id, estado}
  end

  def moderacion_secuencial(moderacion) do
    Enum.map(moderacion, &moderar/1)
  end

  def moderacion_concurrente(moderacion) do
    moderacion
    |> Enum.map(fn comentario ->
      Task.async(fn -> moderar(comentario) end)
    end)
    |> Task.await_many()
  end

    def lista_comentarios do
    [
      %Comentario{id: "123", texto: "Excelente"},
      %Comentario{id: "456", texto: "mi web www.estafa.com"},
      %Comentario{id: "789", texto: "La coca es mala"},
      %Comentario{id: "246", texto: "aqui se venden armas"},
      %Comentario{id: "369", texto: "Lamentablemente, tu comentario no puede ser aceptado en nuestra plataforma. Tras ser evaluado por el sistema de moderación, se identificó que el contenido publicado incumple las normas establecidas para la participación segura y responsable dentro de este espacio. Nuestro objetivo es garantizar conversaciones respetuosas, constructivas y libres de material que pueda resultar ofensivo, peligroso o inapropiado para otros usuarios.
El comentario presentado contiene elementos que vulneran estas reglas, ya sea por el uso de lenguaje prohibido, la promoción de actividades ilegales, la difusión de información engañosa o cualquier otro tipo de contenido que represente un riesgo para la comunidad. Por esta razón, y siguiendo las políticas internas de convivencia, el mensaje no será visible públicamente ni formará parte del historial de publicaciones aceptadas.
Te invitamos a revisar nuevamente nuestras directrices de uso y a modificar tu aporte para que pueda ser compartido sin inconvenientes. Valoramos tu participación y esperamos que puedas continuar contribuyendo con comentarios adecuados, respetuosos y alineados con los principios que rigen este espacio digital."}
    ]
  end

  def iniciar do
    comentarios = lista_comentarios()

    IO.puts("\nmoderacion de #{length(comentarios)} comentarios...\n")

    tiempo_seq = Benchmark.determinar_tiempo_ejecucion({Moderacion, :moderacion_secuencial, [comentarios]})
    tiempo_conc = Benchmark.determinar_tiempo_ejecucion({Moderacion, :moderacion_concurrente, [comentarios]})

    speedup = tiempo_seq / tiempo_conc

    resultado = Moderacion.moderacion_concurrente(comentarios)
    IO.puts("\n aprovacion o rechazo de comentarios:")
    Enum.each(resultado, fn {id, texto} ->
      IO.puts("#{id}: #{texto}")
    end)

    IO.puts("Ejecución secuencial: #{Float.round(tiempo_seq / 1_000_000, 3)} s")
    IO.puts("Ejecución concurrente: #{Float.round(tiempo_conc / 1_000_000, 3)} s")
    IO.puts("Speedup: #{Float.round(speedup, 2)}x\n")


  end
end
Moderacion.iniciar()
