class NotificacionDto
  attr_reader :id, :tipo, :estado, :usuario, :reserva

  def initialize(id:, tipo:, estado:, usuario:, reserva: nil)
    @id = id
    @tipo = tipo
    @estado = estado
    @usuario = usuario
    @reserva = reserva
  end

  def self.from_notificacion(notificacion)
    reserva_dto = (ReservaDto.from_reserva(notificacion.reserva) if notificacion.respond_to?(:reserva))

    new(
      id: notificacion.id,
      tipo: notificacion.tipo,
      estado: notificacion.estado,
      usuario: UsuarioDto.from_usuario(notificacion.usuario),
      reserva: reserva_dto
    )
  end

  def to_json(*_args)
    as_json.to_json
  end

  def as_json(*_args)
    base = {
      id: @id,
      tipo: @tipo,
      estado: @estado,
      usuario: @usuario.as_json
    }
    base[:reserva] = @reserva.as_json if @reserva
    base
  end
end
