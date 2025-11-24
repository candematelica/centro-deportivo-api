require_relative '../../casos_de_uso/modificar_fin_penalizacion'

describe ModificarFinPenalizacion do
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:caso_de_uso) { described_class.new(repositorio_usuarios) }

  it 'actualiza la fecha de fin de penalización de un usuario' do
    usuario = Usuario.new('agustin', 'Agustin', 'agustin123')
    usuario.reputacion = Reputacion.new(10, 2, Date.new(2024, 6, 30))
    nuevo_fin_penalizacion = Date.new(2024, 12, 31)
    allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
    allow(repositorio_usuarios).to receive(:save).with(usuario)
    caso_de_uso.ejecutar(1, nuevo_fin_penalizacion)
    expect(usuario.reputacion.fin_penalizacion).to eq(nuevo_fin_penalizacion)
  end
end
