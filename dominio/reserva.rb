require_relative '../dominio/turno'

class Reserva
  ESTADO_ASISTIDA = 'asistida'.freeze
  ESTADO_CONFIRMADA = 'confirmada'.freeze
  ESTADO_CANCELADA = 'cancelada'.freeze
  ESTADO_AUSENTE = 'ausente'.freeze
  RESERVA_ABIERTA = 'abierta'.freeze
  RESERVA_CERRADA = 'cerrada'.freeze
  ESTADO_PENDIENTE = 'pendiente'.freeze
  ESTADO_INCOMPLETA = 'incompleta'.freeze
  ESTADO_COMPLETA = 'completa'.freeze # revisar estado cofirmada, pediente y completa

  attr_accessor :actividad_id, :turno, :usuario_id, :cancha_id, :id, :created_on, :updated_on, :actividad, :estado_actualizado_en, :tipo
  attr_reader :estado

  # rubocop:disable Metrics/ParameterLists
  def initialize(actividad_id, turno, usuario_id, cancha_id, id = nil, estado = ESTADO_CONFIRMADA, estado_actualizado_en = nil)
    @actividad_id = actividad_id
    @turno = turno
    @usuario_id = usuario_id
    @cancha_id = cancha_id
    @id = id
    @estado = estado
    @estado_actualizado_en = estado_actualizado_en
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

class ReservaAbierta < Reserva
  # rubocop:disable Metrics/ParameterLists
  def initialize(actividad_id, turno, usuario_id, cancha_id, id = nil, estado = ESTADO_PENDIENTE, estado_actualizado_en = nil)
    super(actividad_id, turno, usuario_id, cancha_id, id, estado, estado_actualizado_en)
  end
  # rubocop:enable Metrics/ParameterLists

  def tipo
    RESERVA_ABIERTA
  end
end

class ReservaCerrada < Reserva
  # rubocop :disable Metrics/ParameterLists
  def initialize(actividad_id, turno, usuario_id, cancha_id, id = nil, estado = ESTADO_CONFIRMADA, estado_actualizado_en = nil)
    super(actividad_id, turno, usuario_id, cancha_id, id, estado, estado_actualizado_en)
  end
  # rubocop :enable Metrics/ParameterLists

  def tipo
    RESERVA_CERRADA
  end
end
