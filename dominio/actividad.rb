class Actividad
  attr_reader :nombre, :participantes, :precio, :updated_on, :created_on
  attr_accessor :id

  def initialize(nombre, participantes, precio, id = nil)
    @id = id
    @nombre = nombre
    @participantes = participantes
    @precio = precio
  end
end
