require 'spec_helper'

require_relative '../../dominio/cancha'
require_relative '../../persistencia/repositorio_canchas'

describe RepositorioCanchas, integration: true do
  let(:repositorio) { described_class.new }

  it 'deberia guardar y asignar id si la actividad es nueva' do
    cancha = Cancha.new(1)
    repositorio.save(cancha)
    expect(cancha.id).not_to be_nil
  end

  describe 'find_by_actividad' do
    it 'deberia recuperar las canchas por id_actividad' do
      repositorio.save(Cancha.new(42))
      repositorio.save(Cancha.new(42))
      repositorio.save(Cancha.new(99))

      canchas_encontradas = repositorio.find_by_actividad(42)

      expect(canchas_encontradas.size).to eq(2)
      expect(canchas_encontradas).to include(
        have_attributes(id_actividad: 42),
        have_attributes(id_actividad: 42)
      )
    end
  end
end
