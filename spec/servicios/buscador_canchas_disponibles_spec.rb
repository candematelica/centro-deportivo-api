require_relative '../../servicios/buscador_canchas_disponibles'

describe BuscadorCanchasDisponibles do
  let(:repositorio_canchas) { instance_double('RepositorioCanchas') }
  let(:repositorio_reservas) { instance_double('RepositorioReservas') }
  let(:repositorio_reservas_recurrentes) { instance_double('RepositorioReservasRecurrentes') }
  let(:actividad) { instance_double('Actividad', id: 1) }
  let(:canchas) { [instance_double('Cancha', id: 1), instance_double('Cancha', id: 2)] }

  def registrar_doubles(reservas, reservas_recurrentes) # rubocop:disable Metrics/AbcSize
    allow(repositorio_canchas).to receive(:find_by_actividad).with(actividad.id).and_return(canchas)
    allow(repositorio_reservas).to receive(:find_by_fecha_cancha_ids)
      .with(canchas.map(&:id), Date.new(2025, 11, 17)).and_return(reservas)
    allow(repositorio_reservas_recurrentes).to receive(:find_by_dia_semana_y_canchas)
      .with(DiaSemana::LUNES, canchas).and_return(reservas_recurrentes)
  end

  describe 'buscar_vacias' do
    it 'devuelve todas las canchas disponibles para un horario dado' do
      registrar_doubles([], [])

      expect(described_class.new(
        repositorio_canchas,
        repositorio_reservas,
        repositorio_reservas_recurrentes,
        Date.new(2025, 11, 17),
        actividad
      ).buscar_vacias('10:00')).to match_array(canchas)
    end

    it 'excluye canchas con reservas existentes para un horario dado' do
      registrar_doubles([instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1, estado: Reserva::ESTADO_CONFIRMADA)], [])

      expect(described_class.new(
        repositorio_canchas,
        repositorio_reservas,
        repositorio_reservas_recurrentes,
        Date.new(2025, 11, 17),
        actividad
      ).buscar_vacias('10:00')).to match_array([canchas[1]])
    end

    it 'excluye canchas con reservas recurrentes existentes para un horario dado' do
      registrar_doubles([], [instance_double('ReservaRecurrente', horario: '10:00', cancha_id: 2, estado: ReservaRecurrente::ESTADO_ACTIVA)])

      expect(described_class.new(
        repositorio_canchas,
        repositorio_reservas,
        repositorio_reservas_recurrentes,
        Date.new(2025, 11, 17),
        actividad
      ).buscar_vacias('10:00')).to match_array([canchas[0]])
    end

    it 'excluye canchas con reservas y reservas recurrentes existentes para un horario dado' do
      registrar_doubles(
        [instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1, estado: Reserva::ESTADO_CONFIRMADA)],
        [instance_double('ReservaRecurrente', horario: '10:00', cancha_id: 2, estado: ReservaRecurrente::ESTADO_ACTIVA)]
      )

      expect(described_class.new(
        repositorio_canchas, repositorio_reservas,
        repositorio_reservas_recurrentes, Date.new(2025, 11, 17), actividad
      ).buscar_vacias('10:00')).to be_empty
    end
  end

  describe 'buscar_incompletas' do
    it 'devuelve canchas con reservas incompletas para un horario dado' do
      registrar_doubles([instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1, estado: Reserva::ESTADO_INCOMPLETA)], [])

      expect(described_class.new(
        repositorio_canchas,
        repositorio_reservas,
        repositorio_reservas_recurrentes,
        Date.new(2025, 11, 17),
        actividad
      ).buscar_incompletas('10:00')).to match_array([canchas[0]])
    end

    it 'no devuelve canchas sin reservas incompletas para un horario dado' do
      registrar_doubles([], [])

      expect(described_class.new(
        repositorio_canchas,
        repositorio_reservas,
        repositorio_reservas_recurrentes,
        Date.new(2025, 11, 17),
        actividad
      ).buscar_incompletas('10:00')).to be_empty
    end

    it 'no devuelve canchas con reservas confirmadas para un horario dado' do
      registrar_doubles([instance_double('Reserva', turno: instance_double('Turno', horario: '10:00'), cancha_id: 1, estado: Reserva::ESTADO_CONFIRMADA)], [])

      expect(described_class.new(
        repositorio_canchas,
        repositorio_reservas,
        repositorio_reservas_recurrentes,
        Date.new(2025, 11, 17),
        actividad
      ).buscar_incompletas('10:00')).to be_empty
    end
  end
end
