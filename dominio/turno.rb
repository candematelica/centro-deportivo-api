class Turno
  attr_accessor :horario, :fecha

  def initialize(horario, fecha)
    @horario = horario
    @fecha = fecha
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

class TurnoRecurrente
  attr_accessor :horario, :dia_semana

  def initialize(horario, dia_semana)
    @horario = horario
    @dia_semana = dia_semana
  end

  # Los siguientes métodos permiten comparar dos objetos TurnoRecurrente, útil para tests en donde
  # no es relevante comparar la identidad sino sus atributos.
  def ==(other)
    return false unless other.is_a?(TurnoRecurrente)

    horario == other.horario && dia_semana == other.dia_semana
  end

  alias eql? ==

  def hash
    [horario, dia_semana].hash
  end
end
