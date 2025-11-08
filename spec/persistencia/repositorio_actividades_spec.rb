require 'integration_helper'
require_relative '../../dominio/actividad'
require_relative '../../persistencia/repositorio_actividades'

describe RepositorioActividades, integration: true do
  it 'deberia guardar y asignar id si la actividad es nueva' do
    actividad = Actividad.new('Tenis', 2, 1000.0)
    described_class.new.save(actividad)
    expect(actividad.id).not_to be_nil
  end
end
