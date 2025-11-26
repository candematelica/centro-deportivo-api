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
  let(:usuario) { instance_double('Usuario', id: 1) }
  let(:turno) { instance_double('TurnoRecurrente', horario: '10:00', dia_semana: 'Lunes') }
  let(:reserva_existente) do
    r = instance_double('ReservaRecurrente')
    allow(r).to receive(:usuario).and_return(usuario)
    allow(r).to receive(:dia_semana).and_return(turno.dia_semana)
    allow(r).to receive(:horario).and_return(turno.horario)
    allow(r).to receive(:estado).and_return('activa')
    r
  end

  before(:each) do
    allow(repositorios[:reservas_recurrentes]).to receive(:find_by_usuario).with(1).and_return([reserva_existente])
  end

  it 'levanta error si el usuario tiene una reserva recurrente que se solapa con el nuevo turno' do
    expect do
      servicio.validar_disponibilidad(1, turno)
    end.to raise_error(ReservaSolapadaError)
  end

  it 'levanta error para reserva puntual solapada (flujo abierta)' do
    turno = instance_double('Turno') # same object used in reservation so `==` works with doubles
    reserva = instance_double('Reserva', turno:, usuario_id: 1, estado: 'confirmada')

    allow(repositorios[:reservas]).to receive(:find_by_usuario).with(1).and_return([reserva])
    allow(repositorios[:participantes]).to receive(:find_by_usuario).with(1).and_return([])

    expect { servicio.validar_disponibilidad(1, turno) }.to raise_error(ReservaSolapadaError)
  end

  it 'levanta error para reserva recurrente solapada con un turno unico' do
    turno = instance_double('TurnoRecurrente', dia_semana: 'miercoles', horario: '10:00') # same object used in reservation so == works with doubles
    reserva = instance_double('Reserva', turno:, usuario_id: 1, estado: 'confirmada')

    allow(repositorios[:reservas]).to receive(:find_by_usuario).with(1).and_return([reserva])
    allow(repositorios[:reservas_recurrentes]).to receive(:find_by_usuario).with(1).and_return([])

    expect { servicio.validar_disponibilidad(1, turno) }.to raise_error(ReservaSolapadaError)
  end
end

# CASOS:
# abierta - abierta
# recurrente - recurrente
# abierta - recurrente
# recurrente - cerrada
# cerrada - cerrada
