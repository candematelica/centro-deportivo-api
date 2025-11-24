class ReservaFactory
  def self.crear(tipo, actividad_id, turno, usuario_id, cancha_id)
    case tipo
    when Reserva::RESERVA_ABIERTA
      ReservaAbierta.new(actividad_id, turno, usuario_id, cancha_id)
    when Reserva::RESERVA_CERRADA
      ReservaCerrada.new(actividad_id, turno, usuario_id, cancha_id)
    else
      raise TipoDeReservaInvalidoError
    end
  end
end
