class BuscarHorariosRecurrentesDisponibles
  # TODO: Obtener desde alguna configuración dependiente de env, unificar con centro_deportivo
  HORA_APERTURA = 8
  HORA_CIERRE = 22

  def initialize(proveedor_fecha, repositorio_canchas, repositorio_actividades, repositorio_reservas_recurrentes, repositorio_reservas)
    @repositorio_canchas = repositorio_canchas
    @repositorio_actividades = repositorio_actividades
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
    @repositorio_reservas = repositorio_reservas
  end

  def ejecutar(actividad_id, dia_semana)
    actividad = @repositorio_actividades.find(actividad_id)
    buscador_canchas = BuscadorCanchasRecurrentesDisponibles.new(
      @repositorio_canchas,
      @repositorio_reservas,
      @repositorio_reservas_recurrentes,
      dia_semana,
      actividad
    )

    horarios_disponibles = []

    generar_horarios_habilitados.each do |horario|
      next if buscador_canchas.buscar_vacias(horario).empty? && buscador_canchas.buscar_incompletas(horario).empty?

      horarios_disponibles << horario
    end

    horarios_disponibles
  end

  private

  # TODO: Extraer a configuración modelada, quizás un método Configuracion.obtener_horarios_habilitados
  def generar_horarios_habilitados
    horarios = []

    (HORA_APERTURA..HORA_CIERRE).each do |hora|
      horarios << format('%02d:00', hora)
    end

    horarios
  end
end
