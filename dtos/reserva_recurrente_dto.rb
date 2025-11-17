class ReservaRecurrenteDto
  attr_accessor :id, :usuario, :actividad, :dia_semana, :horario

  def initialize(id:, usuario:, actividad:, dia_semana:, horario:)
    @id = id
    @usuario = usuario
    @actividad = actividad
    @dia_semana = dia_semana
    @horario = horario
  end

  def as_json(*_args)
    {
      id: @id,
      usuario: @usuario,
      actividad: @actividad,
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
      usuario: UsuarioDto.from_usuario(reserva_recurrente.usuario),
      actividad: ActividadDto.from_actividad(reserva_recurrente.actividad),
      dia_semana: reserva_recurrente.dia_semana,
      horario: reserva_recurrente.horario
    )
  end
end
