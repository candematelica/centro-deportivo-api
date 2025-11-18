class BuscadorCanchasRecurrentesDisponibles
  def initialize(repositorio_canchas, repositorio_reservas, repositorio_reservas_recurrentes, dia_semana, actividad)
    @actividad = actividad
    @dia_semana = dia_semana
    @repositorio_canchas = repositorio_canchas
    @repositorio_reservas = repositorio_reservas
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes

    cargar_datos
  end

  def buscar(horario)
    @canchas.filter do |cancha|
      next false if hay_reserva_en_horario?(horario, cancha.id)
      next false if hay_reserva_recurrente_en_horario?(horario, cancha.id)

      true
    end
  end

  private

  def cargar_datos
    @canchas = @repositorio_canchas.find_by_actividad(@actividad.id)
    @reservas = @repositorio_reservas.find_by_confirmadas_en_dia_y_canchas(@dia_semana, @canchas)
    @reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_dia_semana_y_canchas(@dia_semana, @canchas)
  end

  def hay_reserva_en_horario?(horario, cancha_id)
    @reservas.any? { |reserva| reserva.cancha_id == cancha_id && reserva.turno.horario == horario }
  end

  def hay_reserva_recurrente_en_horario?(horario, cancha_id)
    @reservas_recurrentes.any? { |reserva_recurrente| reserva_recurrente.cancha_id == cancha_id && reserva_recurrente.horario == horario }
  end
end
