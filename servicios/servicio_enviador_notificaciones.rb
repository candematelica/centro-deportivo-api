# La implementación propuesta de envío de notificaciones depende de una obtención "manual"
# por parte del bot, resultando en este clase "simple", sin embargo para abstraer esa
# decisión técnica se crea este service igualmente para ocultar los detalles de implementación
# de los UseCases, y permitir que en el futuro se pueda cambiar la forma en que se envían las
# notificaciones sin impactar en los casos de uso.
class ServicioEnviadorNotificaciones
  def initialize(repositorio_notificaciones)
    @repositorio_notificaciones = repositorio_notificaciones
  end

  def enviar(notificacion)
    @repositorio_notificaciones.save(notificacion)
  end
end
