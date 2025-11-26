# TODO: Renombrar id_actividad->actividad_id para uniformidad
class Cancha
  # TODO: Referenciar a objeto Actividad en lugar de solo su IDs, o,
  # que Cancha no tenga referencia a Actividad, y sea Actividad que contenga
  # todas sus canchas.
  attr_accessor :id_actividad, :id, :created_on, :updated_on

  def initialize(id_actividad, id = nil)
    @id_actividad = id_actividad
    @id = id
  end
end
