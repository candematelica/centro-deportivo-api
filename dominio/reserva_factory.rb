class ReservaFactory
  def self.crear(tipo, actividad_id, turno, usuario_id, cancha_id)
    case tipo
    when ReservaAbierta::TIPO
      ReservaAbierta.new(actividad_id, turno, usuario_id, cancha_id)
    when ReservaCerrada::TIPO
      ReservaCerrada.new(actividad_id, turno, usuario_id, cancha_id)
    else
      raise TipoDeReservaInvalidoError
    end
  end
end
