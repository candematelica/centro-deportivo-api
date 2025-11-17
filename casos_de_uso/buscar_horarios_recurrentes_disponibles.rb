class BuscarHorariosRecurrentesDisponibles
  # TODO: Obtener desde alguna configuración dependiente de env
  HORA_APERTURA = 8
  HORA_CIERRE = 22

  def initialize(proveedor_fecha, repositorio_canchas, repositorio_actividades, repositorio_reservas_recurrentes)
    @repositorio_canchas = repositorio_canchas
    @repositorio_actividades = repositorio_actividades
    @proveedor_fecha = proveedor_fecha
    @repositorio_reservas = repositorio_reservas_recurrentes
  end

  def ejecutar(actividad_id, dia_semana)
    canchas = @repositorio_canchas.find_by_actividad(actividad_id)
    reservas_recurrentes = @repositorio_reservas.find_by_dia_semana_y_canchas(dia_semana, canchas)

    horarios_disponibles = []

    generar_horarios_habilitados.each do |horario|
      next if reservas_recurrentes.count { |reserva_recurrente| reserva_recurrente.horario == horario } >= canchas.size

      horarios_disponibles << horario
    end

    horarios_disponibles
  end

  private

  def generar_horarios_habilitados
    horarios = []

    (HORA_APERTURA..HORA_CIERRE).each do |hora|
      horarios << format('%02d:00', hora)
    end

    horarios
  end
end
