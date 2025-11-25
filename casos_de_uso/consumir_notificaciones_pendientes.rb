class ConsumirNotificacionesPendientes
  def initialize(repositorio_notificaciones)
    @repositorio_notificaciones = repositorio_notificaciones
  end

  def ejecutar
    notificaciones_pendientes = @repositorio_notificaciones.find_by_estado(Notificacion::ESTADO_PENDIENTE)

    @repositorio_notificaciones.actualizar_estado_multiple(notificaciones_pendientes, Notificacion::ESTADO_ENVIADA)

    notificaciones_pendientes
  end
end
