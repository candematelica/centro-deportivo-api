require 'spec_helper'

require_relative '../../casos_de_uso/agregar_usuario_reserva_abierta'
# rubocop:disable RSpec/MultipleMemoizedHelpers
describe AgregarUsuarioReservaAbierta do
  let(:repositorio_reservas) { instance_double('RepositorioReservas') }
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:repositorio_participaciones) { instance_double('RepositorioParticipantesReserva') }
  let(:repositorio_actividades) { instance_double('RepositorioActividades') }
  let(:centro_deportivo) { instance_double('CentroDeportivo') }

  let(:caso_de_uso) do
    described_class.new(
      repositorio_reservas,
      repositorio_usuarios,
      repositorio_participaciones,
      repositorio_actividades,
      centro_deportivo
    )
  end

  # rubocop:disable RSpec/ExampleLength
  # ruby
  it 'agrega un usuario a una reserva abierta' do
    reserva_participada = instance_double('Reserva', id: 2, actividad_id: 10)
    usuario = instance_double('Usuario', id: 2)
    actividad = instance_double('Actividad', id: 10, participantes: 2)

    allow(repositorio_reservas).to receive(:find).with(2).and_return(reserva_participada)
    allow(repositorio_usuarios).to receive(:find).with(2).and_return(usuario)
    allow(centro_deportivo).to receive(:verificar_reputacion_usuario).with(2).and_return(nil)
    participantes = [instance_double('Usuario', id: 3)]
    allow(centro_deportivo).to receive(:obtener_participantes_de_reserva).with(2).and_return(participantes)
    allow(repositorio_participaciones).to receive(:save).and_return(nil)
    allow(centro_deportivo).to receive(:actualizar_estado_reserva).with(2).and_return(nil)
    allow(repositorio_actividades).to receive(:find).with(10).and_return(actividad)
    allow(reserva_participada).to receive(:actividad=).with(actividad)

    expect(caso_de_uso.ejecutar(2, 2)).to eq(reserva_participada)
  end
  # rubocop:enable RSpec/ExampleLength
end
# rubocop:enable RSpec/MultipleMemoizedHelpers
