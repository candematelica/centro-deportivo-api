class ReservaDto
  attr_reader :id, :actividad_id, :fecha, :horario, :usuario_id, :cancha_id, :actividad

  # rubocop:disable Metrics/ParameterLists
  def initialize(id, actividad_id, fecha, horario, usuario_id, cancha_id, actividad)
    @id = id
    @actividad_id = actividad_id
    @fecha = fecha
    @horario = horario
    @usuario_id = usuario_id
    @cancha_id = cancha_id
    @actividad = actividad
  end

  # rubocop:enable Metrics/ParameterLists

  def self.from_reserva(reserva)
    new(
      reserva.id,
      reserva.actividad_id,
      reserva.fecha,
      reserva.horario,
      reserva.usuario_id,
      reserva.cancha_id,
      reserva.actividad ? ActividadDto.from_actividad(reserva.actividad).as_json : nil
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
      actividad: @actividad
    }
  end
end
