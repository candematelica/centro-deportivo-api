require 'spec_helper'
require_relative '../../dominio/usuario'

describe Usuario do
  it 'crea una instancia de Usuario' do
    email = 'acolman@fi.uba.ar'
    nombre = 'agustin'
    username = 'agustincolman'
    usuario = described_class.new(email, nombre, username)
    expect(usuario).to have_attributes(email:, nombre:, username:)
  end

  describe 'reputacion' do
    it 'tiene reputacion inicial de 5 si no tiene reservas' do
      usuario = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman')
      expect(usuario.reputacion).to eq(5)
    end

    it 'calcula la reputacion correctamente', :aggregate_failures do
      usuario1 = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman', nil, 10, 4)
      expect(usuario1.reputacion).to eq(3.4)

      usuario2 = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman', nil, 21, 7)
      expect(usuario2.reputacion).to eq(3.67)
    end
  end

  describe 'penalizacion' do
    it 'determina si el usuario esta penalizado', :aggregate_failures do
      expect(described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman', 1, 0, 0).penalizado?).to be false
      expect(described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman', 1, 5, 0).penalizado?).to be false
      expect(described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman', 1, 7, 5).penalizado?).to be true
    end
  end

  describe 'despenalizar' do
    it 'despenaliza al usuario correctamente' do
      usuario1 = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman', nil, 10, 4)
      usuario1.despenalizar
      expect(usuario1.reputacion).to eq(5)
      expect(usuario1.penalizado?).to be(false)
    end
  end

  describe 'resetear_penalizacion_si_expiro' do
    it 'resetea la penalizacion si expiro' do
      usuario1 = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman', nil, 10, 4)
      usuario1.fin_penalizacion = Date.new(2024, 6, 10)
      usuario1.resetear_penalizacion_si_expiro(Date.new(2024, 7, 15))

      expect(usuario1.reputacion).to eq(5)
      expect(usuario1.penalizado?).to be(false)
    end
  end

  describe 'actulizar_fin_penalizacion' do
    it 'actualiza la fecha de fin de penalizacion' do
      usuario = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman', nil, 10, 4)
      nueva_fecha = Date.new(2024, 12, 31)
      usuario.actualizar_fin_penalizacion(nueva_fecha)
      expect(usuario.fin_penalizacion).to eq(nueva_fecha)
    end
  end
end
