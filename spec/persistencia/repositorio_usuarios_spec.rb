require 'integration_helper'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_usuarios'

describe RepositorioUsuarios, integration: true do
  let(:repo) { described_class.new }

  it 'deberia guardar y asignar id si el usuario es nuevo' do
    juan = Usuario.new('juan@test.com', 'Juan', 'juan123')
    described_class.new.save(juan)
    expect(juan.id).not_to be_nil
  end

  it 'deberia recuperar todos los datos del usuario guardado' do
    juan = Usuario.new('juan@test.com', 'Juan', 'juan123')
    juan.reputacion = Reputacion.new(5, 2, nil)
    repo.save(juan)
    usuario_recuperado = repo.find(juan.id)
    expect(usuario_recuperado).to have_attributes(
      id: juan.id, email: 'juan@test.com', nombre: 'Juan',
      username: 'juan123', reputacion: have_attributes(reservas_totales: 5, reservas_ausentes: 2, fin_penalizacion: nil)
    )
  end

  it 'deberia recuperar todos' do
    repositorio = described_class.new
    cantidad_de_usuarios_iniciales = repositorio.all.size
    juan = Usuario.new('juan@test.com', 'Juan', 'juan123')
    repositorio.save(juan)
    expect(repositorio.all.size).to be(cantidad_de_usuarios_iniciales + 1)
  end

  it 'deberia buscar por username' do
    repositorio = described_class.new
    juan = Usuario.new('juan@test.com', 'Juan', 'juan123')
    repositorio.save(juan)
    usuario_encontrado = repositorio.find_by_username('juan123')
    expect(usuario_encontrado).to have_attributes(
      id: juan.id, email: 'juan@test.com', nombre: 'Juan',
      username: 'juan123'
    )
  end
end
