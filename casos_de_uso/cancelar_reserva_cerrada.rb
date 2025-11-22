class CancelarReservaCerrada
  def initialize(repositorio_reservas)
    @repositorio_reservas = repositorio_reservas
  end

  def ejecutar(reserva_id)
    reserva = @repositorio_reservas.find(reserva_id)
    reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
    @repositorio_reservas.save(reserva)
    reserva
  end
end
