require 'spec_helper'
require_relative '../../servicios/servicio_validador_disponibilidad_usuario'

describe ServicioValidadorDisponibilidadUsuario do
  let(:repositorios) do
    {
      usuarios: instance_double('RepositorioUsuarios'),
      reservas: instance_double('RepositorioReservas'),
      reservas_recurrentes: instance_double('RepositorioReservasRecurrentes'),
      participantes: instance_double('RepositorioParticipantesReserva')
    }
  end
  let(:servicio) do
    described_class.new(
      repositorios[:reservas_recurrentes],
      repositorios[:reservas],
      repositorios[:usuarios],
      repositorios[:participantes]
    )
  end

  it 'levanta error si el usuario tiene una reserva recurrente que se solapa con el nuevo turno' do
    usuario_id = 1
    turno = instance_double('TurnoRecurrente', horario: '10:00', dia_semana: 'Lunes')
    reserva_existente = instance_double('ReservaRecurrente')

    allow(repositorios[:reservas_recurrentes]).to receive(:find_by_usuario).with(usuario_id).and_return([reserva_existente])
    allow(reserva_existente).to receive(:se_solapa_con?).with(usuario_id, turno).and_return(true)
    expect do
      servicio.validar_disponibilidad(usuario_id, turno)
    end.to raise_error(ReservaSolapadaError)
  end
end
