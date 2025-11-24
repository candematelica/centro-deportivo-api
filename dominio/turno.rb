class Turno
  attr_accessor :id, :horario, :fecha, :created_on, :updated_on

  def initialize(horario, fecha, id = nil)
    @horario = horario
    @fecha = fecha
    @id = id
  end

  # Los siguientes métodos permiten comparar dos objetos Turno, útil para tests en donde
  # no es relevante comparar la identidad sino sus atributos.
  def ==(other)
    return false unless other.is_a?(Turno)

    horario == other.horario && fecha == other.fecha
  end

  alias eql? ==

  def hash
    [horario, fecha].hash
  end
end
