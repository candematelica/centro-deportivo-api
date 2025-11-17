require_relative '../dominio/turno'

class Reserva
  ESTADO_ASISTIDA = 'asistida'.freeze
  ESTADO_CONFIRMADA = 'confirmada'.freeze
  ESTADO_CANCELADA = 'cancelada'.freeze
  ESTADO_AUSENTE = 'ausente'.freeze
  RESERVA_ABIERTA = 'abierta'.freeze
  RESERVA_CERRADA = 'cerrada'.freeze
  ESTADO_PENDIENTE = 'pendiente'.freeze

  attr_accessor :actividad_id, :turno, :usuario_id, :cancha_id, :id, :created_on, :updated_on, :actividad, :estado_actualizado_en, :tipo
  attr_reader :estado

  # rubocop:disable Metrics/ParameterLists
  def initialize(actividad_id, turno, usuario_id, cancha_id, tipo = RESERVA_CERRADA, id = nil, estado = ESTADO_CONFIRMADA, estado_actualizado_en = nil)
    @actividad_id = actividad_id
    @turno = turno
    @usuario_id = usuario_id
    @cancha_id = cancha_id
    @id = id
    @estado = estado
    @estado_actualizado_en = estado_actualizado_en
    @tipo = tipo
  end

  def modificar_estado(nuevo_estado, estado_actualizado_en = Time.now)
    @estado = nuevo_estado
    @estado_actualizado_en = estado_actualizado_en
  end

  def fecha
    @turno.fecha
  end

  def horario
    @turno.horario
  end
  # rubocop:enable Metrics/ParameterLists
end
