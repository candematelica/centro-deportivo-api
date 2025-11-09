class RepositorioCanchas < AbstractRepository
  self.table_name = :canchas
  self.model_class = 'Cancha'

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
