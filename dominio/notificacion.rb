class Notificacion
  attr_accessor :id, :created_on, :updated_on, :estado
  attr_reader :tipo, :usuario

  ESTADO_PENDIENTE = 'pendiente'.freeze
  ESTADO_ENVIADA = 'enviada'.freeze

  def initialize(tipo, usuario, estado = ESTADO_PENDIENTE)
    @tipo = tipo
    @usuario = usuario

    # Estado puede ser enviado como nil por las subclases (para no duplicar el default en múltiples lugares),
    # y el "param default" no aplica con nil explícitos, por tanto se hace doble fallback acá.
    @estado = estado || ESTADO_PENDIENTE
  end
end

class NotificacionReservaAbiertaCompletada < Notificacion
  TIPO = 'reserva_abierta_completada'.freeze

  attr_reader :reserva

  def initialize(usuario, reserva, estado = nil)
    super(TIPO, usuario, estado)
    @reserva = reserva
  end
end

class NotificacionReservaAbiertaCancelada < Notificacion
  TIPO = 'reserva_abierta_cancelada'.freeze

  attr_reader :reserva

  def initialize(usuario, reserva, estado = nil)
    super(TIPO, usuario, estado)
    @reserva = reserva
  end
end

class NotificacionFactory
  def self.crear_notificacion_por_tipo(tipo, usuario, estado, **otros)
    case tipo
    when NotificacionReservaAbiertaCompletada::TIPO
      NotificacionReservaAbiertaCompletada.new(usuario, otros[:reserva], estado)
    when NotificacionReservaAbiertaCancelada::TIPO
      NotificacionReservaAbiertaCancelada.new(usuario, otros[:reserva], estado)
    else
      raise "Tipo de notificación desconocido: #{tipo}"
    end
  end
end
