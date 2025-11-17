require 'integration_helper'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_reservas'

describe RepositorioReservas, integration: true do
  let(:repositorio) { described_class.new }

  it 'deberia guardar y asignar id si el usuario es nuevo' do
    reserva = Reserva.new(1, Date.today, '18:00', 1, 1)
    repositorio.save(reserva)
    expect(reserva.id).not_to be_nil
  end

  describe 'find_by_fecha_horario_cancha_ids' do
    it 'deberia recuperar las reservas por cancha_ids, fecha y horario' do
      repositorio.save(Reserva.new(1, Date.new(2025, 11, 9), '14:30', 1, 1))
      repositorio.save(Reserva.new(1, Date.new(2025, 11, 9), '14:30', 2, 2))
      repositorio.save(Reserva.new(1, Date.new(2025, 11, 9), '14:30', 3, 3))

      reservas_encontradas = repositorio.find_by_fecha_horario_cancha_ids([1, 2], Date.new(2025, 11, 9), '14:30')

      expect(reservas_encontradas.size).to eq(2)
      expect(reservas_encontradas).to include(
        have_attributes(usuario_id: 1, cancha_id: 1),
        have_attributes(usuario_id: 2, cancha_id: 2)
      )
    end
  end

  describe 'find_by_fecha_cancha_ids' do
    it 'deberia recuperar las reservas por cancha_ids y fecha' do
      repositorio.save(Reserva.new(1, Date.new(2025, 11, 10), '10:00', 1, 1))
      repositorio.save(Reserva.new(1, Date.new(2025, 11, 10), '11:00', 2, 2))
      repositorio.save(Reserva.new(1, Date.new(2025, 11, 11), '12:00', 3, 3))

      reservas_encontradas = repositorio.find_by_fecha_cancha_ids([1, 2], Date.new(2025, 11, 10))

      expect(reservas_encontradas.size).to eq(2)
      expect(reservas_encontradas).to include(
        have_attributes(usuario_id: 1, cancha_id: 1),
        have_attributes(usuario_id: 2, cancha_id: 2)
      )
    end
  end

  describe 'find_by_usuario' do
    it 'deberia recuperar las reservas por usuario_id' do
      repositorio.save(Reserva.new(1, Date.new(2025, 11, 12), '15:00', 1, 1))
      repositorio.save(Reserva.new(2, Date.new(2025, 11, 12), '16:00', 1, 2))

      reservas_encontradas = repositorio.find_by_usuario(1)

      expect(reservas_encontradas.size).to eq(2)
      expect(reservas_encontradas).to include(
        have_attributes(fecha: Date.new(2025, 11, 12), horario: '15:00'),
        have_attributes(fecha: Date.new(2025, 11, 12), horario: '16:00')
      )
    end
  end

  describe 'find_by_actividad_id' do
    it 'debería recuperar las reservas por actividad_id' do
      repositorio.save(Reserva.new(1, Date.new(2025, 11, 13), '18:00', 1, 1))
      repositorio.save(Reserva.new(1, Date.new(2025, 11, 14), '19:00', 2, 2))
      repositorio.save(Reserva.new(2, Date.new(2025, 11, 15), '20:00', 3, 3))

      reservas_encontradas = repositorio.find_by_actividad_id(1)

      expect(reservas_encontradas.size).to eq(2)
      expect(reservas_encontradas).to include(
        have_attributes(fecha: Date.new(2025, 11, 13), horario: '18:00'),
        have_attributes(fecha: Date.new(2025, 11, 14), horario: '19:00')
      )
    end
  end
end
