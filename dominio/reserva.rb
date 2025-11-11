class Reserva
  attr_accessor :actividad_id, :fecha, :horario, :usuario_id, :cancha_id, :id, :created_on, :updated_on, :actividad, :estado, :estado_actualizado_en

  # rubocop:disable Metrics/ParameterLists
  def initialize(actividad_id, fecha, horario, usuario_id, cancha_id, id = nil, estado = 'Pendiente', estado_actualizado_en = nil)
    @actividad_id = actividad_id
    @fecha = fecha
    @horario = horario
    @usuario_id = usuario_id
    @cancha_id = cancha_id
    @id = id
    @estado = estado
    @estado_actualizado_en = estado_actualizado_en
  end

  def modificar_estado(nuevo_estado)
    @estado = nuevo_estado
    @estado_actualizado_en = Time.now
  end

  # rubocop:enable Metrics/ParameterLists
end
