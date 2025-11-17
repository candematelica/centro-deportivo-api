require_relative '../../dominio/reserva_recurrente'

describe ReservaRecurrente do
  describe 'initialize' do
    it 'crea una instancia de ReservaRecurrente con datos válidos' do
      reserva = described_class.new(actividad_id: 1, usuario_id: 42, dia_semana: 'lunes', horario: '10:00', cancha_id: 1)
      expect(reserva).to have_attributes(actividad_id: 1, dia_semana: 'lunes', horario: '10:00', usuario_id: 42, cancha_id: 1)
    end

    it 'crea una instancia de ReservaRecurrente con todos los atributos' do
      reserva = described_class.new(
        id: 5, actividad_id: 1, usuario_id: 42, dia_semana: 'martes', cancha_id: 1,
        horario: '15:00', created_on: '01-01-2024', updated_on: '05-01-2024'
      )

      expect(reserva).to have_attributes(
        id: 5, actividad_id: 1, usuario_id: 42, dia_semana: 'martes', cancha_id: 1,
        horario: '15:00', created_on: '01-01-2024', updated_on: '05-01-2024'
      )
    end

    it 'no crea una instancia de ReservaRecurrente con día inválido', :aggregate_failures do
      expect do
        described_class.new(actividad_id: 1, usuario_id: 1, dia_semana: 'funday', horario: '10:00', cancha_id: 1)
      end.to raise_error(ArgumentError, 'Día de la semana inválido: funday')
    end
  end
end
