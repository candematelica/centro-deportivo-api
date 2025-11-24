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
      expect(usuario.reputacion.puntaje).to eq(5)
    end

    it 'calcula la reputacion correctamente', :aggregate_failures do
      usuario1 = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman')
      usuario1.reputacion = Reputacion.new(10, 4, Date.new(2024, 6, 10))
      expect(usuario1.reputacion.puntaje).to eq(3.4)

      usuario2 = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman')
      usuario2.reputacion = Reputacion.new(21, 7, Date.new(2024, 6, 10))
      expect(usuario2.reputacion.puntaje).to eq(3.67)
    end
  end

  describe 'penalizacion' do
    it 'determina si el usuario esta penalizado', :aggregate_failures do
      usuario1 = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman')
      usuario1.reputacion = Reputacion.new(0, 0, Date.new(2024, 6, 10))
      expect(usuario1.reputacion.penalizado?).to be false

      usuario2 = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman')
      usuario2.reputacion = Reputacion.new(5, 0, Date.new(2024, 6, 10))
      expect(usuario2.reputacion.penalizado?).to be false

      usuario3 = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman')
      usuario3.reputacion = Reputacion.new(7, 5, Date.new(2024, 6, 10))
      expect(usuario3.reputacion.penalizado?).to be true
    end
  end

  describe 'despenalizar' do
    it 'despenaliza al usuario correctamente' do
      usuario1 = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman')
      usuario1.reputacion = Reputacion.new(10, 4, Date.new(2024, 6, 10))

      usuario1.despenalizar
      expect(usuario1.reputacion.puntaje).to eq(5)
      expect(usuario1.reputacion.penalizado?).to be(false)
    end
  end

  describe 'resetear_penalizacion_si_expiro' do
    it 'resetea la penalizacion si expiro' do
      usuario1 = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman')
      usuario1.reputacion = Reputacion.new(10, 4, Date.new(2024, 6, 10))
      usuario1.resetear_penalizacion_si_expiro(Date.new(2024, 7, 15))

      expect(usuario1.reputacion.puntaje).to eq(5)
      expect(usuario1.reputacion.penalizado?).to be(false)
    end
  end

  describe 'actulizar_fin_penalizacion' do
    it 'actualiza la fecha de fin de penalizacion' do
      usuario = described_class.new('acolman@fi.uba.ar', 'agustin', 'agustincolman')
      usuario.reputacion = Reputacion.new(10, 4, Date.new(2024, 6, 10))
      nueva_fecha = Date.new(2024, 12, 31)
      usuario.reputacion.fin_penalizacion = nueva_fecha
      expect(usuario.reputacion.fin_penalizacion).to eq(nueva_fecha)
    end
  end
end
