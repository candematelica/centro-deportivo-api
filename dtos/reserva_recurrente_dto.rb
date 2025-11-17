class ReservaRecurrenteDto
  attr_accessor :id, :usuario_id, :actividad_id, :dia_semana, :horario

  def initialize(id:, usuario_id:, actividad_id:, dia_semana:, horario:)
    @id = id
    @usuario_id = usuario_id
    @actividad_id = actividad_id
    @dia_semana = dia_semana
    @horario = horario
  end

  def as_json(*_args)
    {
      id: @id,
      usuario_id: @usuario_id,
      actividad_id: @actividad_id,
      dia_semana: @dia_semana,
      horario: @horario
    }
  end

  def to_json(*_args)
    as_json.to_json
  end

  def self.from_reserva_recurrente(reserva_recurrente)
    new(
      id: reserva_recurrente.id,
      usuario_id: reserva_recurrente.usuario_id,
      actividad_id: reserva_recurrente.actividad_id,
      dia_semana: reserva_recurrente.dia_semana,
      horario: reserva_recurrente.horario
    )
  end
end
