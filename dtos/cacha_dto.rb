class CanchaDto
  attr_accessor :id, :id_actividad

  def initialize(id, id_actividad)
    @id = id
    @id_actividad = id_actividad
  end

  def as_json(*_args)
    {
      id: @id,
      id_actividad: @id_actividad
    }
  end

  def to_json(*_args)
    as_json.to_json
  end

  def self.from_actividad(cancha)
    new(
      cancha.id,
      cancha.id_actividad
    )
  end
end
