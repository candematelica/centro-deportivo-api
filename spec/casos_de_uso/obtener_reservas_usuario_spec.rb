require_relative '../../casos_de_uso/obtener_reservas_usuario'
require_relative '../../dominio/reserva'

describe ObtenerReservasUsuario do
  describe '#ejecutar' do
    let(:repositorios) do
      {
        reservas: instance_double('RepositorioReservas'),
        usuarios: instance_double('RepositorioUsuarios'),
        participaciones: instance_double('RepositorioParticipaciones'),
        actividades: instance_double('RepositorioActividades')
      }
    end
    let(:centro_deportivo) { instance_double('CentroDeportivo') }

    let(:caso_de_uso) do
      described_class.new(
        repositorios[:reservas],
        repositorios[:usuarios],
        repositorios[:participaciones],
        repositorios[:actividades],
        centro_deportivo
      )
    end

    let(:actividades) do
      [
        instance_double('Actividad1', id: 10),
        instance_double('Actividad2', id: 20)
      ]
    end

    before(:each) do
      allow(repositorios[:actividades]).to receive(:find).with(10).and_return(actividades[0])
      allow(repositorios[:actividades]).to receive(:find).with(20).and_return(actividades[1])
    end

    it 'obtiene las reservas realizadas y participadas por un usuario' do
      usuario_id = 1
      reserva_realizada = instance_double('Reserva', id: 1, actividad: actividades[0])
      reserva_participada = instance_double('Reserva', id: 2, actividad: actividades[1])

      configurar_mocks_para_reservas(usuario_id, reserva_realizada, reserva_participada, actividades[0], actividades[1])
      resultado = caso_de_uso.ejecutar(usuario_id)

      expect(resultado).to contain_exactly(reserva_realizada, reserva_participada)
    end

    it 'obtiene las reservas participadas por un usuario cuando no tiene reservas realizadas' do
      usuario = instance_double('Usuario', id: 2)
      reserva_participada = instance_double('Reserva', id: 2, actividad: actividades[1])
      allow(reserva_participada).to receive(:actividad=)
      allow(repositorios[:reservas]).to receive(:find_by_usuario).with(2).and_return([])
      allow(repositorios[:participaciones]).to receive(:find_by_usuario).with(2).and_return([instance_double('ParticipanteReserva', reserva: reserva_participada, participante: usuario)])
      allow(repositorios[:reservas]).to receive(:find).with(2).and_return(reserva_participada)
      allow(repositorios[:actividades]).to receive(:find).with(20).and_return(instance_double('Actividad', id: 20))
      allow(centro_deportivo).to receive(:actualizar_estado_asistencia_reservas).and_return(nil)

      resultado = caso_de_uso.ejecutar(2)
      expect(resultado).to contain_exactly(reserva_participada)
    end

    private

    def configurar_mocks_para_reservas(usuario_id, reserva_realizada, reserva_participada, actividad_tenis, actividad_futbol)
      configurar_reservas(reserva_realizada, reserva_participada)
      configurar_repositorio_reservas(usuario_id, reserva_realizada, reserva_participada)
      configurar_participaciones(usuario_id)
      configurar_actividades(actividad_tenis, actividad_futbol)
      configurar_centro_deportivo
    end

    def configurar_reservas(reserva_realizada, reserva_participada)
      allow(reserva_realizada).to receive(:actividad=)
      allow(reserva_participada).to receive(:actividad=)
    end

    def configurar_repositorio_reservas(usuario_id, reserva_realizada, reserva_participada)
      allow(repositorios[:reservas]).to receive(:find_by_usuario).with(usuario_id).and_return([reserva_realizada])
      allow(repositorios[:reservas]).to receive(:find).with(2).and_return(reserva_participada)
    end

    def configurar_participaciones(usuario_id)
      participacion = instance_double('ParticipanteReserva', reserva: instance_double('Reserva', id: 2))
      allow(repositorios[:participaciones]).to receive(:find_by_usuario).with(usuario_id).and_return([participacion])
    end

    def configurar_actividades(actividad_tenis, actividad_futbol)
      allow(repositorios[:actividades]).to receive(:find).with(10).and_return(actividad_tenis)
      allow(repositorios[:actividades]).to receive(:find).with(20).and_return(actividad_futbol)
    end

    def configurar_centro_deportivo
      allow(centro_deportivo).to receive(:actualizar_estado_asistencia_reservas).and_return(nil)
    end
  end
end
