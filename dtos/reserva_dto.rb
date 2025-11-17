class ReservaDto
  attr_reader :id, :actividad_id, :fecha, :horario, :usuario_id, :cancha_id, :tipo, :actividad, :estado, :estado_actualizado_en

  # rubocop:disable Metrics/ParameterLists
  def initialize(id, actividad_id, fecha, horario, usuario_id, cancha_id, tipo, actividad, estado, estado_actualizado_en)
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
  end

  # rubocop:enable Metrics/ParameterLists

  def self.from_reserva(reserva)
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
      reserva.estado_actualizado_en
    )
  end

  def to_json(*_args)
    as_json.to_json
  end

  def as_json(*_args)
    {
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
  end
end
