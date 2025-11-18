# TODO: Renombrar id_actividad->actividad_id para uniformidad
class Cancha
  attr_accessor :id_actividad, :id, :created_on, :updated_on

  def initialize(id_actividad, id = nil)
    @id_actividad = id_actividad
    @id = id
  end
end
