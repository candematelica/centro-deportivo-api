require_relative '../../casos_de_uso/obtener_reservas_recurrentes_de_usuario'
require_relative '../../dominio/reserva_recurrente'

describe ObtenerReservasRecurrentesDeUsuario do
  let(:reservas_recurrentes_repo) { instance_double('RepositorioReservasRecurrentes') }
  let(:caso_de_uso) { described_class.new(reservas_recurrentes_repo) }
  let(:usuario) { instance_double('Usuario', id: 1) }
  let(:actividad) { instance_double('Actividad', id: 1) }

  describe '#ejecutar' do
    it 'obtiene todas las reservas recurrentes de un usuario' do # rubocop:disable RSpec/ExampleLength
      reserva1 = instance_double('ReservaRecurrente',
                                 id: 1,
                                 usuario:,
                                 actividad:,
                                 dia_semana: ReservaRecurrente::DIA_LUNES,
                                 horario: '15:00',
                                 cancha_id: 1)
      reserva2 = instance_double('ReservaRecurrente',
                                 id: 2,
                                 usuario:,
                                 actividad:,
                                 dia_semana: ReservaRecurrente::DIA_MARTES,
                                 horario: '16:00',
                                 cancha_id: 2)

      allow(reservas_recurrentes_repo).to receive(:find_by_usuario).with(1).and_return([reserva1, reserva2])

      resultado = caso_de_uso.ejecutar(1)
      expect(resultado).to eq([reserva1, reserva2])
      expect(resultado.size).to eq(2)
    end

    it 'retorna un array vacío cuando el usuario no tiene reservas recurrentes' do
      allow(reservas_recurrentes_repo).to receive(:find_by_usuario).with(999).and_return([])

      resultado = caso_de_uso.ejecutar(999)

      expect(resultado).to eq([])
      expect(resultado).to be_empty
    end
  end
end
