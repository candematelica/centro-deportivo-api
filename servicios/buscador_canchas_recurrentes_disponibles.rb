class BuscadorCanchasRecurrentesDisponibles
  def initialize(repositorio_canchas, repositorio_reservas, repositorio_reservas_recurrentes, dia_semana, actividad)
    @actividad = actividad
    @dia_semana = dia_semana
    @repositorio_canchas = repositorio_canchas
    @repositorio_reservas = repositorio_reservas
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes

    cargar_datos
  end

  def buscar_vacias(horario)
    @canchas.filter do |cancha|
      next false if hay_reserva_confirmada_en_horario?(horario, cancha.id)
      next false if hay_reserva_recurrente_en_horario?(horario, cancha.id)

      true
    end
  end

  def buscar_incompletas(horario)
    @canchas.filter do |cancha|
      hay_reserva_incompleta_en_horario?(horario, cancha.id)
    end
  end

  private

  def cargar_datos
    @canchas = @repositorio_canchas.find_by_actividad(@actividad.id)
    @reservas = @repositorio_reservas.find_by_dia_y_canchas(@dia_semana, @canchas)
    @reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_dia_semana_y_canchas(@dia_semana, @canchas)
  end

  def hay_reserva_confirmada_en_horario?(horario, cancha_id)
    @reservas.any? { |reserva| reserva.cancha_id == cancha_id && reserva.turno.horario == horario && reserva.estado == Reserva::ESTADO_CONFIRMADA }
  end

  def hay_reserva_recurrente_en_horario?(horario, cancha_id)
    @reservas_recurrentes.any? { |reserva_recurrente| reserva_recurrente.cancha_id == cancha_id && reserva_recurrente.horario == horario }
  end

  def hay_reserva_incompleta_en_horario?(horario, cancha_id)
    @reservas.any? { |reserva| reserva.cancha_id == cancha_id && reserva.turno.horario == horario && reserva.estado == Reserva::ESTADO_INCOMPLETA }
  end
end
