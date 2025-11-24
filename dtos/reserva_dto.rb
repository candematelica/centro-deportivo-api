class ReservaDto
  attr_reader :id, :actividad, :fecha, :horario, :usuario_id, :cancha_id, :tipo, :estado, :estado_actualizado_en, :participantes_inscriptos

  # rubocop:disable Metrics/ParameterLists
  def initialize(id, actividad, fecha, horario, usuario_id, cancha_id, tipo, estado, estado_actualizado_en, participantes_inscriptos = nil)
    @id = id
    @actividad = actividad
    @fecha = fecha
    @horario = horario
    @usuario_id = usuario_id
    @cancha_id = cancha_id
    @tipo = tipo
    @estado = estado
    @estado_actualizado_en = estado_actualizado_en
    @participantes_inscriptos = participantes_inscriptos
  end
  # rubocop:enable Metrics/ParameterLists

  def self.from_reserva(reserva, participantes_inscriptos = nil)
    new(
      reserva.id,
      ActividadDto.from_actividad(reserva.actividad).as_json,
      reserva.turno.fecha,
      reserva.turno.horario,
      reserva.usuario_id,
      reserva.cancha_id,
      reserva.tipo,
      reserva.estado,
      reserva.estado_actualizado_en,
      participantes_inscriptos
    )
  end

  def to_json(*_args)
    as_json.to_json
  end

  def as_json(*_args)
    base = {
      id: @id,
      fecha: @fecha,
      horario: @horario,
      usuario_id: @usuario_id,
      cancha_id: @cancha_id,
      tipo: @tipo,
      actividad: @actividad,
      estado: @estado,
      estado_actualizado_en: @estado_actualizado_en,
      # TODO: Eliminarlo cuando ya no se use, a favor de actividad.id directamente
      actividad_id: @actividad[:id]
    }
    base[:participantes_inscriptos] = @participantes_inscriptos if @participantes_inscriptos
    base
  end
end
