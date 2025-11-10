class ReservaDto
  attr_reader :id, :actividad_id, :fecha, :horario, :usuario_id, :cancha_id

  # rubocop:disable Metrics/ParameterLists
  def initialize(id, actividad_id, fecha, horario, usuario_id, cancha_id)
    @id = id
    @actividad_id = actividad_id
    @fecha = fecha
    @horario = horario
    @usuario_id = usuario_id
    @cancha_id = cancha_id
  end
  # rubocop:enable Metrics/ParameterLists

  def self.from_reserva(reserva)
    new(
      reserva.id,
      reserva.actividad_id,
      reserva.fecha,
      reserva.horario,
      reserva.usuario_id,
      reserva.cancha_id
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
      cancha_id: @cancha_id
    }
  end
end
