require_relative '../../casos_de_uso/cancelar_reserva_cerrada'
require_relative '../../dominio/reserva'
require_relative '../../dominio/turno'

describe CancelarReservaCerrada do
  let(:repositorio_reservas) { instance_double('RepositorioReservas') }
  let(:caso_de_uso) { described_class.new(repositorio_reservas) }

  it 'cancela una reserva existente' do
    reserva = Reserva.new(1, Turno.new('10:00', Date.new(2025, 1, 9)), 1, 1)
    allow(repositorio_reservas).to receive(:find).with(1).and_return(reserva)
    expect(repositorio_reservas).to receive(:save).with(reserva)
    caso_de_uso.ejecutar(1)
    expect(reserva.estado).to eq(Reserva::ESTADO_CANCELADA)
  end
end
