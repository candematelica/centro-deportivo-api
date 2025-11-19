class ReservaRecurrenteDto
  attr_accessor :id, :usuario, :actividad, :dia_semana, :horario, :cancha_id, :proxima_fecha

  def initialize(id:, usuario:, actividad:, dia_semana:, horario:, cancha_id:, proxima_fecha:) # rubocop:disable Metrics/ParameterLists
    @id = id
    @usuario = usuario
    @actividad = actividad
    @dia_semana = dia_semana
    @horario = horario
    @cancha_id = cancha_id
    @proxima_fecha = proxima_fecha
  end

  def as_json(*_args)
    {
      id: @id,
      usuario: @usuario.as_json,
      actividad: @actividad.as_json,
      dia_semana: @dia_semana,
      horario: @horario,
      cancha_id: @cancha_id,
      proxima_fecha: @proxima_fecha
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
      horario: reserva_recurrente.horario,
      cancha_id: reserva_recurrente.cancha_id,
      proxima_fecha: reserva_recurrente.proxima_fecha
    )
  end
end
