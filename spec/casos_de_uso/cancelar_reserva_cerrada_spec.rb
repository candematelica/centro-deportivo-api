require_relative '../../casos_de_uso/cancelar_reserva_cerrada'
require_relative '../../dominio/reserva_factory'
require_relative '../../dominio/reserva'
require_relative '../../dominio/turno'
require_relative '../../dominio/usuario'
require_relative '../../proveedor/proveedor_fecha_test'

describe CancelarReservaCerrada do
  let(:repositorios) do
    {
      reservas: instance_double('RepositorioReservas'),
      usuarios: instance_double('RepositorioUsuarios')
    }
  end
  let(:proveedor_fecha) { ProveedorFechaTest.new }
  let(:caso_de_uso) { described_class.new(repositorios[:reservas], repositorios[:usuarios], proveedor_fecha) }
  let(:usuario) { Usuario.new('dani@fi.ar', 'Dani', 'dani') }
  let(:actividad) { Actividad.new('Tenis', 4, 300) }

  it 'cancela una reserva existente' do
    reserva = ReservaCerrada.new(actividad, Turno.new('10:00', Date.new(2025, 1, 9)), 1, 1)
    usuario = instance_double('Usuario', id: 1)
    allow(repositorios[:reservas]).to receive(:find).with(1).and_return(reserva)
    allow(repositorios[:usuarios]).to receive(:find).with(1).and_return(usuario)
    allow(usuario).to receive(:incrementar_ausencia)
    allow(repositorios[:usuarios]).to receive(:save).with(usuario) # <-- agregar esto
    expect(repositorios[:reservas]).to receive(:save).with(reserva)
    caso_de_uso.ejecutar(1)
    expect(reserva.estado).to eq(Reserva::ESTADO_CANCELADA)
  end

  it 'cancelar una reserva existente el mismo día disminuye reputación' do
    fecha_actual = proveedor_fecha.obtener_fecha_actual
    reserva_cerrada = ReservaCerrada.new(actividad, Turno.new('10:00', fecha_actual), 42, 1)
    usuario = instance_double('Usuario', id: 42)
    allow(repositorios[:reservas]).to receive(:find).with(1).and_return(reserva_cerrada)
    allow(repositorios[:usuarios]).to receive(:find).with(42).and_return(usuario)
    allow(usuario).to receive(:incrementar_ausencia)
    allow(repositorios[:usuarios]).to receive(:save).with(usuario)
    expect(repositorios[:reservas]).to receive(:save).with(reserva_cerrada)
    caso_de_uso.ejecutar(1)
    expect(reserva_cerrada.estado).to eq(Reserva::ESTADO_CANCELADA)
  end

  it 'cancelar reserva con menos de 24 horas de anticipación afecta reputación' do
    proveedor_fecha.today = Date.new(2025, 1, 7)
    reserva_cerrada = ReservaCerrada.new(actividad, Turno.new('10:00', Date.new(2025, 1, 9)), 42, 1)
    allow(repositorios[:reservas]).to receive(:find).with(1).and_return(reserva_cerrada)
    allow(repositorios[:usuarios]).to receive(:find).with(42).and_return(usuario)
    allow(repositorios[:usuarios]).to receive(:save).with(usuario)
    expect(repositorios[:reservas]).to receive(:save).with(reserva_cerrada)
    proveedor_fecha.today = Date.new(2025, 1, 8)
    proveedor_fecha.now = Time.new(2025, 1, 8, 10, 1, 0)
    caso_de_uso.ejecutar(1)
    expect(usuario.reputacion.puntaje).to eq(1.0)
  end
end
