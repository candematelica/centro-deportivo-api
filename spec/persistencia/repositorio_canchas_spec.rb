require 'spec_helper'

require_relative '../../dominio/cancha'
require_relative '../../persistencia/repositorio_canchas'

describe RepositorioCanchas, integration: true do
  it 'deberia guardar y asignar id si la actividad es nueva' do
    cancha = Cancha.new(1)
    described_class.new.save(cancha)
    expect(cancha.id).not_to be_nil
  end
end
