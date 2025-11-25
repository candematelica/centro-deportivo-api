require_relative '../../dominio/reserva_recurrente'

describe ReservaRecurrente do
  let(:actividad) { instance_double('Actividad', id: 1) }
  let(:usuario) { instance_double('Usuario', id: 42) }

  describe 'initialize' do
    it 'crea una instancia de ReservaRecurrente con datos válidos' do
      reserva = described_class.new(actividad:, usuario:, dia_semana: 'lunes', horario: '10:00', cancha_id: 1)
      expect(reserva).to have_attributes(actividad:, dia_semana: 'lunes', horario: '10:00', usuario:, cancha_id: 1)
    end

    it 'crea una instancia de ReservaRecurrente con todos los atributos' do
      reserva = described_class.new(
        actividad:, usuario:, dia_semana: 'martes', cancha_id: 1,
        horario: '15:00'
      )

      expect(reserva).to have_attributes(
        actividad:, usuario:, dia_semana: 'martes', cancha_id: 1,
        horario: '15:00'
      )
    end

    it 'no crea una instancia de ReservaRecurrente con día inválido', :aggregate_failures do
      expect do
        described_class.new(actividad:, usuario:, dia_semana: 'funday', horario: '10:00', cancha_id: 1)
      end.to raise_error(ArgumentError, 'Día de la semana inválido: funday')
    end
  end

  describe 'modificar_estado' do
    it 'modifica el estado de la reserva recurrente correctamente' do
      reserva = described_class.new(actividad:, usuario:, dia_semana: 'miercoles', horario: '12:00', cancha_id: 1)
      reserva.modificar_estado('cancelada', Time.new(2024, 5, 1, 10, 0, 0))

      expect(reserva.estado).to eq('cancelada')
      expect(reserva.estado_actualizado_en).to eq(Time.new(2024, 5, 1, 10, 0, 0))
    end
  end
end
