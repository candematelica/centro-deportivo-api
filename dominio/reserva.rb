require_relative '../dominio/turno'

class Reserva
  ESTADO_ASISTIDA = 'asistida'.freeze
  ESTADO_CONFIRMADA = 'confirmada'.freeze
  ESTADO_CANCELADA = 'cancelada'.freeze
  ESTADO_AUSENTE = 'ausente'.freeze
  RESERVA_ABIERTA = 'abierta'.freeze
  RESERVA_CERRADA = 'cerrada'.freeze
  ESTADO_INCOMPLETA = 'incompleta'.freeze

  attr_accessor :actividad_id, :turno, :usuario_id, :cancha_id, :id, :created_on, :updated_on, :actividad, :estado_actualizado_en, :estado

  def initialize(actividad_id, turno, usuario_id, cancha_id)
    @actividad_id = actividad_id
    @turno = turno
    @usuario_id = usuario_id
    @cancha_id = cancha_id
    @estado = ESTADO_CONFIRMADA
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

  def tipo
    raise NotImplementedError, 'Este método debe ser implementado en las subclases'
  end
end

class ReservaAbierta < Reserva
  def initialize(actividad_id, turno, usuario_id, cancha_id)
    super(actividad_id, turno, usuario_id, cancha_id)
    @estado = ESTADO_INCOMPLETA
  end

  def tipo
    RESERVA_ABIERTA
  end
end

class ReservaCerrada < Reserva
  def tipo
    RESERVA_CERRADA
  end
end
