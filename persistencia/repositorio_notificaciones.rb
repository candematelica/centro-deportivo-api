class RepositorioNotificaciones < AbstractRepository
  self.table_name = :notificaciones
  self.model_class = 'Notificacion'

  def initialize(repositorio_usuarios, repositorio_reservas)
    super()
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_reservas = repositorio_reservas
  end

  def find_by_estado(estado)
    found_records = dataset.where(estado:).all
    load_collection(found_records)
  end

  def actualizar_estado_multiple(notificaciones, nuevo_estado)
    ids = notificaciones.map(&:id)
    dataset.where(id: ids).update(estado: nuevo_estado)
  end

  protected

  def load_object(a_hash)
    # TODO: Esto representa un problema de N+1 consultas (o 2N+1 incluyendo las reservas),
    # para el propósito de este TP manteniendo el uso del abstract_repository "básico" provisto
    # lo dejamos así, pero en la vida real es conveniente resolverlo de una mejor manera.
    usuario = @repositorio_usuarios.find(a_hash[:usuario_id])

    notificacion = NotificacionFactory.crear_notificacion_por_tipo(
      a_hash[:tipo],
      usuario,
      a_hash[:estado],
      reserva: a_hash[:reserva_id] ? @repositorio_reservas.find(a_hash[:reserva_id]) : nil
    )
    notificacion.id = a_hash[:id]
    notificacion
  end

  def changeset(notificacion)
    {
      usuario_id: notificacion.usuario.id,
      tipo: notificacion.tipo,
      estado: notificacion.estado,
      reserva_id: notificacion.respond_to?(:reserva) ? notificacion.reserva.id : nil
    }
  end
end
