class CancelarReservaRecurrente
  def initialize(repositorio_reservas_recurrentes)
    @repositorio_reservas_recurrentes = repositorio_reservas_recurrentes
  end

  def ejecutar(reserva_id)
    reserva = @repositorio_reservas_recurrentes.find(reserva_id)
    reserva.modificar_estado(Reserva::ESTADO_CANCELADA)
    @repositorio_reservas_recurrentes.save(reserva)
    reserva
  end
end
