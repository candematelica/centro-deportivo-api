require 'integration_helper'
require_relative '../../dominio/actividad'
require_relative '../../persistencia/repositorio_actividades'

describe RepositorioActividades, integration: true do
  let(:repositorio) { described_class.new }

  it 'deberia guardar y asignar id si la actividad es nueva' do
    actividad = Actividad.new('Tenis', 2, 1000.0)
    repositorio.save(actividad)
    expect(actividad.id).not_to be_nil
  end

  it 'deberia recuperar todas' do
    cantidad_de_actividades_iniciales = repositorio.all.size
    repositorio.save(Actividad.new('Tenis', 2, 1000.0))
    repositorio.save(Actividad.new('Fútbol 5', 10, 2500.0))

    actividades = repositorio.all
    expect(actividades.size).to be(cantidad_de_actividades_iniciales + 2)

    expect(actividades).to include(
      have_attributes(nombre: 'Tenis', participantes: 2, precio: 1000.0),
      have_attributes(nombre: 'Fútbol 5', participantes: 10, precio: 2500.0)
    )
  end

  describe 'find_by_nombre' do
    it 'deberia recuperar las actividades por nombre' do
      repositorio.save(Actividad.new('Fútbol 5', 10, 2500.0))
      repositorio.save(Actividad.new('Tenis', 2, 1000.0))
      actividad_futbol = repositorio.find_by_nombre('Fútbol 5')
      actividad_tenis = repositorio.find_by_nombre('Tenis')
      expect(actividad_futbol).to have_attributes(nombre: 'Fútbol 5', participantes: 10, precio: 2500.0)
      expect(actividad_tenis).to have_attributes(nombre: 'Tenis', participantes: 2, precio: 1000.0)
    end
  end
end
