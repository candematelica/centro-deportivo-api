class ProveedorPronosticoClimaTest
  attr_reader :pronosticos

  def initialize
    @pronosticos = {}
  end

  def obtener_pronostico(turno)
    @pronosticos[turno] || PronosticoClimaApto.new
  end

  def agregar_pronostico(turno, pronostico)
    @pronosticos[turno] = pronostico
  end

  def limpiar_pronosticos
    @pronosticos = {}
  end
end
