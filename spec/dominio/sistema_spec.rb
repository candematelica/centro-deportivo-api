require 'spec_helper'
require_relative '../../dominio/sistema'
require_relative '../../dominio/usuario'

describe Sistema do
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:sistema) { described_class.new(repositorio_usuarios) }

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
end
