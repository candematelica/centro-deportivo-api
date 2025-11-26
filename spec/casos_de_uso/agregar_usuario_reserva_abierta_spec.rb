require 'spec_helper'

require_relative '../../casos_de_uso/agregar_usuario_reserva_abierta'

describe AgregarUsuarioReservaAbierta do
  def repositorios
    @repositorios ||= {
      reservas: instance_double('RepositorioReservas'),
      usuarios: instance_double('RepositorioUsuarios'),
      participantes: instance_double('RepositorioParticipantesReserva')
    }
  end
  let(:servicio_enviador_notificaciones) { instance_double('ServicioEnviadorNotificaciones') }
  let(:servicio_validador_disponibilidad_usuario) { instance_double('ServicioValidadorDisponibilidadUsuario') }
  let(:caso_de_uso) do
    described_class.new(
      repositorios[:reservas],
      repositorios[:usuarios],
      repositorios[:participantes],
      servicio_enviador_notificaciones,
      servicio_validador_disponibilidad_usuario
    )
  end

  let(:usuario) { instance_double('Usuario', id: 2) }
  let(:reserva) { instance_double('ReservaAbierta', id: 10, actividad: instance_double('Actividad', id: 5, participantes: 3), usuario_id: 5) }

  before(:each) do
    allow(usuario).to receive(:penalizado?).and_return(false)
    allow(repositorios[:reservas]).to receive(:find).with(10).and_return(reserva)
    allow(repositorios[:usuarios]).to receive(:find).with(2).and_return(usuario)
    allow(repositorios[:participantes]).to receive(:find_by_reserva).with(10).and_return([])
    allow(reserva).to receive(:turno).and_return(instance_double('Turno', horario: '19:00', fecha: 2025 - 11 - 15))
    allow(servicio_validador_disponibilidad_usuario).to receive(:validar_disponibilidad)
  end

  describe 'ejecutar' do
    it 'no agrega un usuario penalizado a una reserva abierta' do
      allow(usuario).to receive(:penalizado?).and_return(true)

      expect do
        caso_de_uso.ejecutar(1, 2)
      end.to raise_error(UsuarioPenalizadoError)
    end

    it 'agrega un usuario a una reserva abierta incompleta' do
      expect(repositorios[:participantes]).to receive(:save).with(
        have_attributes(
          reserva:,
          participante: usuario
        )
      )

      expect(caso_de_uso.ejecutar(10, 2)).to eq(reserva)
    end

    # rubocop:disable RSpec/ExampleLength
    it 'agrega un usuario y confirma una reserva abierta completa' do
      participantes_iniciales = [
        instance_double('ParticipanteReserva', participante: instance_double('Usuario', id: 3)),
        instance_double('ParticipanteReserva', participante: instance_double('Usuario', id: 4))
      ]
      participantes_finales = participantes_iniciales + [instance_double('ParticipanteReserva', participante: usuario)]
      allow(repositorios[:participantes]).to receive(:find_by_reserva).with(10).and_return(
        participantes_iniciales,
        participantes_iniciales,
        participantes_finales
      )
      allow(reserva).to receive(:modificar_estado).with(Reserva::ESTADO_CONFIRMADA)
      allow(repositorios[:reservas]).to receive(:save).with(reserva)
      allow(repositorios[:participantes]).to receive(:save)
      allow(reserva).to receive(:turno)

      # El nuevo participante también será notificado.
      participantes_finales.each do |participante|
        expect(servicio_enviador_notificaciones).to receive(:enviar).with(
          have_attributes(
            tipo: NotificacionReservaAbiertaCompletada::TIPO,
            usuario: participante.participante,
            reserva:
          )
        )
      end

      expect(caso_de_uso.ejecutar(10, 2)).to eq(reserva)
    end

    it 'no agrega un usuario si el usuario ya es participante de la reserva' do
      allow(repositorios[:reservas]).to receive(:find).with(10).and_return(reserva)
      allow(reserva).to receive(:modificar_estado).with(Reserva::ESTADO_CONFIRMADA)
      allow(repositorios[:reservas]).to receive(:save).with(reserva)
      allow(repositorios[:participantes]).to receive(:save)
      usuario2 = instance_double('Usuario', id: 5)
      allow(usuario2).to receive(:penalizado?).and_return(false)
      allow(repositorios[:usuarios]).to receive(:find).with(5).and_return(usuario2)

      # Simular que el usuario (id: 5) ya figura entre los participantes
      participante_existente = instance_double('ParticipanteReserva', participante: instance_double('Usuario', id: 5))
      allow(repositorios[:participantes]).to receive(:find_by_reserva).with(10).and_return([participante_existente])

      expect { caso_de_uso.ejecutar(10, 5) }.to raise_error(ReservaSolapadaError)
    end
    # rubocop:enable RSpec/ExampleLength
  end
end
