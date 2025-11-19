require_relative '../../casos_de_uso/cancelar_reserva_recurrente'

describe CancelarReservaRecurrente do
  let(:repositorio_reservas_recurrentes) { instance_double('RepositorioReservasRecurrentes') }
  let(:caso_de_uso) { described_class.new(repositorio_reservas_recurrentes) }

  it 'cancela una reserva recurrente exitosamente' do
    reserva_recurrente = instance_double('ReservaRecurrente', id: 1)
    allow(repositorio_reservas_recurrentes).to receive(:find).with(1).and_return(reserva_recurrente)
    expect(reserva_recurrente).to receive(:modificar_estado).with(Reserva::ESTADO_CANCELADA)
    expect(repositorio_reservas_recurrentes).to receive(:save).with(reserva_recurrente)

    resultado = caso_de_uso.ejecutar(1)

    expect(resultado).to eq(reserva_recurrente)
  end
end
