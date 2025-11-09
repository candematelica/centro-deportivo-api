class RepositorioCanchas < AbstractRepository
  self.table_name = :canchas
  self.model_class = 'Cancha'

  def find_by_actividad(id_actividad)
    found_records = dataset.where(id_actividad:).all
    load_collection(found_records)
  end

  protected

  def load_object(a_hash)
    Cancha.new(a_hash[:id_actividad], a_hash[:id])
  end

  def changeset(cancha)
    {
      id_actividad: cancha.id_actividad
    }
  end
end
