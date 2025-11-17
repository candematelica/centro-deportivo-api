class CrearReservaRecurrente
  def initialize(proveedor_fecha, reservas_recurrentes_repo, actividades_repo)
    @proveedor_fecha = proveedor_fecha
    @reservas_recurrentes_repo = reservas_recurrentes_repo
    @actividades_repo = actividades_repo
  end

  def ejecutar(usuario_id, actividad_id, dia_semana, horario)
    actividad = @actividades_repo.find(actividad_id)

    reserva_recurrente = ReservaRecurrente.new(
      usuario_id:,
      actividad_id: actividad.id,
      dia_semana:,
      horario:,
      cancha_id: 1
    )

    @reservas_recurrentes_repo.save(reserva_recurrente)

    reserva_recurrente
  end
end
