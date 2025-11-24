class ObtenerNotificaciones
  def initialize(repositorio_notificaciones)
    @repositorio_notificaciones = repositorio_notificaciones
  end

  def ejecutar(estado = nil)
    return @repositorio_notificaciones.all if estado.nil?

    @repositorio_notificaciones.find_by_estado(estado)
  end
end
