require_relative '../../casos_de_uso/obtener_notificaciones'

describe ObtenerNotificaciones do
  let(:repositorio_notificaciones) { instance_double('RepositorioNotificaciones') }
  let(:caso_de_uso) { described_class.new(repositorio_notificaciones) }

  let(:notificaciones) do
    [
      instance_double('Notificacion', id: Notificacion::ESTADO_ENVIADA),
      instance_double('Notificacion', id: Notificacion::ESTADO_PENDIENTE)
    ]
  end

  describe '#ejecutar' do
    it 'deberia obtener todas las notificaciones si no se pasa estado' do
      allow(repositorio_notificaciones).to receive(:all).and_return(notificaciones)

      resultado = caso_de_uso.ejecutar

      expect(resultado).to eq(notificaciones)
    end

    it 'deberia obtener las notificaciones por estado enviada' do
      allow(repositorio_notificaciones).to receive(:find_by_estado).with(Notificacion::ESTADO_ENVIADA).and_return([notificaciones[0]])

      resultado = caso_de_uso.ejecutar(Notificacion::ESTADO_ENVIADA)

      expect(resultado).to eq([notificaciones[0]])
    end

    it 'deberia obtener las notificaciones por estado pendiente' do
      allow(repositorio_notificaciones).to receive(:find_by_estado).with(Notificacion::ESTADO_PENDIENTE).and_return([notificaciones[1]])

      resultado = caso_de_uso.ejecutar(Notificacion::ESTADO_PENDIENTE)

      expect(resultado).to eq([notificaciones[1]])
    end
  end
end
