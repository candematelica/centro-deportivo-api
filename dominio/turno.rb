class Turno
  attr_accessor :id, :horario, :fecha, :created_on, :updated_on

  def initialize(horario, fecha, id = nil)
    @horario = horario
    @fecha = fecha
    @id = id
  end
end
