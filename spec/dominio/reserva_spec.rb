require 'spec_helper'
require_relative '../../dominio/reserva'
require_relative '../../dominio/turno'

describe Reserva do
  let(:actividad) { instance_double('Actividad', id: 1) }

  describe ReservaAbierta do
    it 'crear reserva abierta' do
      reserva = described_class.new(actividad, Turno.new('15:00', '16:00'), 43, 1)
      expect(reserva).to have_attributes(actividad:, turno: an_instance_of(Turno), usuario_id: 43, cancha_id: 1)
    end
  end

  describe ReservaCerrada do
    it 'crear reserva cerrada' do
      reserva = described_class.new(actividad, Turno.new('18:00', '19:00'), 44, 2)
      expect(reserva).to have_attributes(actividad:, turno: an_instance_of(Turno), usuario_id: 44, cancha_id: 2)
    end

    it 'se solapan dos reservas con mismo turno' do
      turno = Turno.new('10:00', '11:00')
      reserva1 = described_class.new(actividad, turno, 1, 1)
      reserva2 = described_class.new(actividad, turno, 1, 2)

      expect(reserva1.se_solapa_con?(reserva2)).to be true
    end
  end
end
