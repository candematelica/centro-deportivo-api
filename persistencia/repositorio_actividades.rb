require_relative './abstract_repository'

class RepositorioActividades < AbstractRepository
  self.table_name = :actividades
  self.model_class = 'Actividad'

  def find_by_nombre(nombre)
    found_record = dataset.where(nombre:).first
    return nil unless found_record

    load_object(found_record)
  end

  protected

  def load_object(a_hash)
    Actividad.new(a_hash[:nombre], a_hash[:participantes], a_hash[:precio], a_hash[:id])
  end

  def changeset(actividad)
    {
      nombre: actividad.nombre,
      participantes: actividad.participantes,
      precio: actividad.precio
    }
  end
end
