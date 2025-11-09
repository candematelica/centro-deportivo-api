require 'spec_helper'
require_relative '../../dominio/cancha'

describe Cancha do
  it 'crea una instancia de Cancha' do
    id_actividad = 1
    cancha = described_class.new(id_actividad)
    expect(cancha).to have_attributes(id_actividad:)
  end
end
