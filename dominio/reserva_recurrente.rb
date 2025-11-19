class ReservaRecurrente
  DIA_LUNES = 'lunes'.freeze
  DIA_MARTES = 'martes'.freeze
  DIA_MIERCOLES = 'miercoles'.freeze
  DIA_JUEVES = 'jueves'.freeze
  DIA_VIERNES = 'viernes'.freeze
  DIA_SABADO = 'sabado'.freeze
  DIA_DOMINGO = 'domingo'.freeze
  DIAS_VALIDOS = [
    DIA_LUNES,
    DIA_MARTES,
    DIA_MIERCOLES,
    DIA_JUEVES,
    DIA_VIERNES,
    DIA_SABADO,
    DIA_DOMINGO
  ].freeze
  ESTADO_ACTIVA = 'activa'.freeze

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

  private

  def validar_atributos
    raise ArgumentError, "Día de la semana inválido: #{@dia_semana}" unless DIAS_VALIDOS.include?(@dia_semana)
  end
end
