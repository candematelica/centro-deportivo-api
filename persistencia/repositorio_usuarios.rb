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

  def load_object(a_hash)
    Usuario.new(a_hash[:email], a_hash[:nombre], a_hash[:username], a_hash[:id], a_hash[:reputacion_reservas_totales], a_hash[:reputacion_reservas_ausentes], a_hash[:fin_penalizacion])
  end

  def changeset(usuario)
    {
      email: usuario.email,
      nombre: usuario.nombre,
      username: usuario.username,
      reputacion_reservas_totales: usuario.reputacion_reservas_totales,
      reputacion_reservas_ausentes: usuario.reputacion_reservas_ausentes,
      fin_penalizacion: usuario.fin_penalizacion
    }
  end
end
