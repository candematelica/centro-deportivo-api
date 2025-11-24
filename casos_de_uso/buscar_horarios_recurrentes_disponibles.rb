class BuscarHorariosRecurrentesDisponibles
  # TODO: Obtener desde alguna configuración dependiente de env, unificar con centro_deportivo
  HORA_APERTURA = 8
  HORA_CIERRE = 22

  def initialize(repositorio_actividades, servicio_buscador_canchas_disponibles)
    @repositorio_actividades = repositorio_actividades
    @servicio_buscador_canchas_disponibles = servicio_buscador_canchas_disponibles
  end

  def ejecutar(actividad_id, dia_semana)
    actividad = @repositorio_actividades.find(actividad_id)

    horarios_disponibles = []

    generar_horarios_habilitados.each do |horario|
      next if @servicio_buscador_canchas_disponibles.obtener_canchas_recurrentes_disponibles(actividad, TurnoRecurrente.new(horario, dia_semana)).empty?

      horarios_disponibles << horario
    end

    horarios_disponibles
  end

  private

  # TODO: Extraer a configuración modelada, quizás un método Configuracion.obtener_horarios_habilitados
  # Además, modelar como clase Horario (o modelar hora+minuto en Turno/TurnoRecurrente), ya que no es
  # apropiado modelar como string y formatear adentro de la lógica de negocio.
  def generar_horarios_habilitados
    horarios = []

    (HORA_APERTURA..HORA_CIERRE).each do |hora|
      horarios << format('%02d:00', hora)
    end

    horarios
  end
end
