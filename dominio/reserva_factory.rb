class ReservaFactory
  # rubocop :disable Metrics/ParameterLists
  def self.crear(tipo, actividad_id, turno, usuario_id, cancha_id, id = nil, estado = nil, estado_actualizado_en = nil)
    case tipo
    when Reserva::RESERVA_ABIERTA
      estado ||= Reserva::ESTADO_INCOMPLETA
      ReservaAbierta.new(actividad_id, turno, usuario_id, cancha_id, id, estado, estado_actualizado_en)
    when Reserva::RESERVA_CERRADA
      estado ||= Reserva::ESTADO_CONFIRMADA
      ReservaCerrada.new(actividad_id, turno, usuario_id, cancha_id, id, estado, estado_actualizado_en)
    else
      raise TipoDeReservaInvalidoError
    end
  end
  # rubocop :enable Metrics/ParameterLists
end
