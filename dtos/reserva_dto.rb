class ReservaDto
  attr_reader :id, :actividad_id, :fecha, :horario, :usuario_id, :cancha_id, :tipo, :actividad, :estado, :estado_actualizado_en, :participantes_inscriptos

  # rubocop:disable Metrics/ParameterLists
  def initialize(id, actividad_id, fecha, horario, usuario_id, cancha_id, tipo, actividad, estado, estado_actualizado_en, participantes_inscriptos = nil)
    @id = id
    @actividad_id = actividad_id
    @fecha = fecha
    @horario = horario
    @usuario_id = usuario_id
    @cancha_id = cancha_id
    @tipo = tipo
    @actividad = actividad
    @estado = estado
    @estado_actualizado_en = estado_actualizado_en
    @participantes_inscriptos = participantes_inscriptos
  end
  # rubocop:enable Metrics/ParameterLists

  def self.from_reserva(reserva, participantes_inscriptos = nil)
    new(
      reserva.id,
      reserva.actividad_id,
      reserva.turno.fecha,
      reserva.turno.horario,
      reserva.usuario_id,
      reserva.cancha_id,
      reserva.tipo,
      reserva.actividad ? ActividadDto.from_actividad(reserva.actividad).as_json : nil,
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
      actividad_id: @actividad_id,
      fecha: @fecha,
      horario: @horario,
      usuario_id: @usuario_id,
      cancha_id: @cancha_id,
      tipo: @tipo,
      actividad: @actividad,
      estado: @estado,
      estado_actualizado_en: @estado_actualizado_en
    }
    base[:participantes_inscriptos] = @participantes_inscriptos if @participantes_inscriptos
    base
  end
end
