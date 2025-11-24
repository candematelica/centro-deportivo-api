class ReservaFactory
  def self.crear(tipo, actividad, turno, usuario_id, cancha_id)
    case tipo
    when ReservaAbierta::TIPO
      ReservaAbierta.new(actividad, turno, usuario_id, cancha_id)
    when ReservaCerrada::TIPO
      ReservaCerrada.new(actividad, turno, usuario_id, cancha_id)
    else
      raise TipoDeReservaInvalidoError
    end
  end
end
