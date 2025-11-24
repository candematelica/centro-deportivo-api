require_relative './abstract_repository'

class RepositorioUsuarios < AbstractRepository
  self.table_name = :usuarios
  self.model_class = 'Usuario'
  def find_by_username(username)
    found_record = dataset.where(username:).first
    return nil unless found_record

    load_object(found_record)
  end

  protected

  def load_object(a_hash) # rubocop:disable Metrics/AbcSize
    usuario = Usuario.new(a_hash[:email], a_hash[:nombre], a_hash[:username])

    usuario.id = a_hash[:id]
    usuario.created_on = a_hash[:created_on]
    usuario.updated_on = a_hash[:updated_on]
    usuario.reputacion = Reputacion.new(a_hash[:reputacion_reservas_totales], a_hash[:reputacion_reservas_ausentes], a_hash[:fin_penalizacion])
    usuario.telegram_chat_id = a_hash[:telegram_chat_id]

    usuario
  end

  def changeset(usuario)
    {
      email: usuario.email,
      nombre: usuario.nombre,
      username: usuario.username,
      reputacion_reservas_totales: usuario.reputacion.reservas_totales,
      reputacion_reservas_ausentes: usuario.reputacion.reservas_ausentes,
      fin_penalizacion: usuario.reputacion.fin_penalizacion,
      telegram_chat_id: usuario.telegram_chat_id
    }
  end
end
