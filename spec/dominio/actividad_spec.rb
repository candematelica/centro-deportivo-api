require 'spec_helper'
require_relative '../../dominio/actividad'

describe Actividad do
  it 'crea una instancia de Actividad' do
    nombre = 'Tenis'
    participantes = 2
    precio = 1000.0
    actividad = described_class.new(nombre, participantes, precio)
    expect(actividad).to have_attributes(nombre:, participantes:, precio:)
  end
end
