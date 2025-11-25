require_relative '../dominio/turno'

class Reserva
  ESTADO_ASISTIDA = 'asistida'.freeze
  ESTADO_CONFIRMADA = 'confirmada'.freeze
  ESTADO_CANCELADA = 'cancelada'.freeze
  ESTADO_AUSENTE = 'ausente'.freeze
  ESTADO_INCOMPLETA = 'incompleta'.freeze

  attr_accessor :actividad, :turno, :usuario_id, :cancha_id, :id, :created_on, :updated_on, :estado_actualizado_en, :estado, :pariticipantes

  def initialize(actividad, turno, usuario_id, cancha_id)
    @actividad = actividad
    @turno = turno
    @usuario_id = usuario_id
    @cancha_id = cancha_id
    @estado = ESTADO_CONFIRMADA
    @pariticipantes = []
    @pariticipantes << usuario_id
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

  def agregar_participante(participante_id)
    @pariticipantes << participante_id unless @pariticipantes.include?(participante_id)
  end

  def tipo
    raise NotImplementedError, 'Este método debe ser implementado en las subclases'
  end

  def se_solapa_con?(usuario_id, turno)
    raise NotImplementedError, 'Este método debe ser implementado en las subclases'
  end

  private

  def mismo_turno_y_estado_no_cancelado?(turno)
    @turno == turno && @estado != ESTADO_CANCELADA
  end
end

class ReservaAbierta < Reserva
  TIPO = 'abierta'.freeze

  def initialize(actividad, turno, usuario_id, cancha_id)
    super(actividad, turno, usuario_id, cancha_id)
    @estado = ESTADO_INCOMPLETA
  end

  def tipo
    TIPO
  end

  def se_solapa_con?(usuario_id, turno)
    mismo_turno_y_estado_no_cancelado?(turno) && @pariticipantes.include?(usuario_id) ? true : false
  end
end

class ReservaCerrada < Reserva
  TIPO = 'cerrada'.freeze

  def tipo
    TIPO
  end

  def se_solapa_con?(usuario_id, turno)
    @usuario_id == usuario_id && mismo_turno_y_estado_no_cancelado?(turno) ? true : false
  end
end
