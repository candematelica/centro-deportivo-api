require_relative '../../casos_de_uso/cancelar_reserva_recurrente'
require_relative '../../dominio/usuario'
require_relative '../../dominio/reserva_recurrente'
require_relative '../../proveedor/proveedor_fecha_test'

describe CancelarReservaRecurrente do
  let(:repositorio_reservas_recurrentes) { instance_double('RepositorioReservasRecurrentes') }
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:proveedor_fecha) { ProveedorFechaTest.new }
  let(:caso_de_uso) { described_class.new(repositorio_reservas_recurrentes, repositorio_usuarios, proveedor_fecha) }
  let(:usuario) { Usuario.new('dani@fi.ar', 'Dani', 'dani') }

  it 'cancela una reserva recurrente exitosamente' do
    proveedor_fecha.today = Date.new(2025, 1, 6)
    usuario = instance_double('Usuario', id: 42)
    reserva_recurrente = instance_double('ReservaRecurrente', id: 1, proxima_fecha: Date.new(2025, 1, 8), horario: '10:00', usuario:)
    allow(repositorio_reservas_recurrentes).to receive(:find).with(1).and_return(reserva_recurrente)
    allow(repositorio_usuarios).to receive(:find).with(42).and_return(usuario)
    allow(usuario).to receive(:incrementar_ausencia)
    allow(repositorio_usuarios).to receive(:save).with(usuario)
    expect(reserva_recurrente).to receive(:modificar_estado).with(Reserva::ESTADO_CANCELADA)
    expect(repositorio_reservas_recurrentes).to receive(:save).with(reserva_recurrente)

    expect(caso_de_uso.ejecutar(1)).to eq(reserva_recurrente)
  end

  it 'cancelar reserva recurrente con menos de 24 horas de anticipación afecta reputación' do # rubocop:disable RSpec/ExampleLength
    proveedor_fecha.today = Date.new(2025, 11, 23)
    proveedor_fecha.now = Time.new(2025, 11, 23, 10, 1, 0)
    usuario.id = 1
    reserva_recurrente = ReservaRecurrente.new(usuario:, actividad: Actividad.new('Tenis', 2, 1000), dia_semana: 'lunes', horario: '10:00', cancha_id: 1)
    reserva_recurrente.proxima_fecha = Date.new(2025, 11, 24) # Día siguiente
    allow(repositorio_reservas_recurrentes).to receive(:find).with(1).and_return(reserva_recurrente)
    allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuario)
    allow(repositorio_usuarios).to receive(:save).with(usuario)
    expect(repositorio_reservas_recurrentes).to receive(:save).with(reserva_recurrente)

    caso_de_uso.ejecutar(1)

    expect(usuario.reputacion.puntaje).to eq(1.0)
  end
end
