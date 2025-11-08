class ActividadDto
  attr_accessor :id, :nombre, :participantes, :precio

  def initialize(id, nombre, participantes, precio)
    @id = id
    @nombre = nombre
    @participantes = participantes
    @precio = precio
  end

  def as_json(*_args)
    {
      id: @id,
      nombre: @nombre,
      participantes: @participantes,
      precio: @precio
    }
  end

  def to_json(*_args)
    as_json.to_json
  end

  def self.from_actividad(actividad)
    new(
      actividad.id,
      actividad.nombre,
      actividad.participantes,
      actividad.precio
    )
  end
end
