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

  attr_reader :usuario_id, :actividad_id, :dia_semana, :horario, :cancha_id
  attr_accessor :id, :created_on, :updated_on

  def initialize(usuario_id:, actividad_id:, dia_semana:, horario:, cancha_id:, id: nil, created_on: nil, updated_on: nil) # rubocop:disable Metrics/ParameterLists
    @id = id
    @usuario_id = usuario_id
    @actividad_id = actividad_id
    @dia_semana = dia_semana
    @horario = horario
    @cancha_id = cancha_id
    @created_on = created_on
    @updated_on = updated_on

    validar_atributos
  end

  private

  def validar_atributos
    raise ArgumentError, "Día de la semana inválido: #{@dia_semana}" unless DIAS_VALIDOS.include?(@dia_semana)
  end
end
