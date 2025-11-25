class ReservaRecurrente
  ESTADO_ACTIVA = 'activa'.freeze
  ESTADO_CANCELADA = 'cancelada'.freeze

  attr_reader :usuario, :actividad, :dia_semana, :horario, :cancha_id
  attr_accessor :id, :created_on, :updated_on, :proxima_fecha, :estado_actualizado_en, :estado

  # rubocop :disable Metrics/ParameterLists
  def initialize(usuario:, actividad:, dia_semana:, horario:, cancha_id:, estado: ESTADO_ACTIVA, estado_actualizado_en: nil)
    @id = id
    @usuario = usuario
    @actividad = actividad
    @dia_semana = dia_semana
    @horario = horario
    @cancha_id = cancha_id
    @created_on = created_on
    @updated_on = updated_on
    @estado = estado
    @estado_actualizado_en = estado_actualizado_en

    validar_atributos
  end
  # rubocop :enable Metrics/ParameterLists

  def modificar_estado(nuevo_estado, estado_actualizado_en = Time.now)
    @estado = nuevo_estado
    @estado_actualizado_en = estado_actualizado_en
  end

  def se_solapa_con?(usuario_id, turno)
    @usuario.id == usuario_id && mismo_turno_y_estado_no_cancelado?(turno) ? true : false
  end

  private

  # TODO: analizar posible modularizacion se repite en reserva
  def mismo_turno_y_estado_no_cancelado?(turno)
    @dia_semana == turno.dia_semana && @horario == turno.horario && @estado != ESTADO_CANCELADA
  end

  def validar_atributos
    raise ArgumentError, "Día de la semana inválido: #{@dia_semana}" unless DiaSemana::TODOS.include?(@dia_semana)
  end
end
