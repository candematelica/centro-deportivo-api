class Reserva
  attr_accessor :actividad_id, :fecha, :horario, :usuario_id, :cancha_id, :id, :created_on, :updated_on, :actividad

  # rubocop:disable Metrics/ParameterLists
  def initialize(actividad_id, fecha, horario, usuario_id, cancha_id, id = nil)
    @actividad_id = actividad_id
    @fecha = fecha
    @horario = horario
    @usuario_id = usuario_id
    @cancha_id = cancha_id
    @id = id
  end

  # rubocop:enable Metrics/ParameterLists
end
