class BuscadorCanchasDisponibles
  def initialize(repositorio_canchas, repositorio_reservas, repositorio_reservas_recurrentes, fecha, actividad)
    @actividad = actividad
    @fecha = fecha
    @repositorio_canchas = repositorio_canchas
    @repositorio_reservas = repositorio_reservas
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes

    cargar_datos
  end

  # Obtiene las canchas disponibles para un horario dado.
  def buscar_vacias(horario)
    @canchas.filter do |cancha|
      next false if hay_reserva_confirmada_en_horario?(horario, cancha.id)
      next false if hay_reserva_incompleta_en_horario?(horario, cancha.id)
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
    @reservas = @repositorio_reservas.find_by_fecha_cancha_ids(@canchas.map(&:id), @fecha).filter do |reserva|
      reserva.estado == Reserva::ESTADO_CONFIRMADA || reserva.estado == Reserva::ESTADO_INCOMPLETA
    end
    @reservas_recurrentes = @repositorio_reservas_recurrentes.find_by_dia_semana_y_canchas(obtener_dia_semana(@fecha), @canchas).filter do |reserva|
      reserva.estado == ReservaRecurrente::ESTADO_ACTIVA
    end
  end

  def obtener_dia_semana(fecha)
    dias = [DiaSemana::DOMINGO, DiaSemana::LUNES, DiaSemana::MARTES, DiaSemana::MIERCOLES, DiaSemana::JUEVES, DiaSemana::VIERNES, DiaSemana::SABADO]
    dias[fecha.wday]
  end

  def hay_reserva_confirmada_en_horario?(horario, cancha_id)
    @reservas.any? { |reserva| reserva.cancha_id == cancha_id && reserva.turno.horario == horario && reserva.estado == Reserva::ESTADO_CONFIRMADA }
  end

  def hay_reserva_recurrente_en_horario?(horario, cancha_id)
    @reservas_recurrentes.any? do |reserva_recurrente|
      reserva_recurrente.estado == ReservaRecurrente::ESTADO_ACTIVA && reserva_recurrente.cancha_id == cancha_id && reserva_recurrente.horario == horario
    end
  end

  def hay_reserva_incompleta_en_horario?(horario, cancha_id)
    @reservas.any? { |reserva| reserva.cancha_id == cancha_id && reserva.turno.horario == horario && reserva.estado == Reserva::ESTADO_INCOMPLETA }
  end
end
