require 'spec_helper'
require_relative '../../dominio/sistema'
require_relative '../../dominio/usuario'
require_relative '../../dominio/actividad'

describe Sistema do
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:repositorio_actividades) { instance_double('RepositorioActividades') }
  let(:sistema) { described_class.new(repositorio_usuarios, repositorio_actividades) }

  describe '#crear_usuario' do
    it 'crea un nuevo usuario y lo guarda en el repositorio' do
      email = 'usuario@example.com'
      nombre = 'Usuario Ejemplo'
      username = 'usuario123'
      allow(repositorio_usuarios).to receive(:save)
      usuario = sistema.crear_usuario(email, nombre, username)
      expect(usuario).to have_attributes(email:, nombre:, username:)
    end
  end

  describe 'crear_actividad' do
    it 'crea una nueva actividad y la persiste' do
      nombre = 'Tenis'
      participantes = 2
      precio = 1000.0
      allow(repositorio_actividades).to receive(:save)
      actividad = sistema.crear_actividad(nombre, participantes, precio)
      expect(actividad).to have_attributes(nombre:, participantes:, precio:)
    end
  end

  describe 'buscar_actividades' do
    it 'devuelve todas las actividades' do
      actividad1 = Actividad.new('Tenis', 2, 1000.0)
      actividad2 = Actividad.new('Fútbol 5', 10, 2500.0)
      allow(repositorio_actividades).to receive(:all).and_return([actividad1, actividad2])
      actividades = sistema.buscar_actividades
      expect(actividades).to contain_exactly(actividad1, actividad2)
    end
  end
end
