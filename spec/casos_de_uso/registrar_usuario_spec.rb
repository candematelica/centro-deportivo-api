require_relative '../../casos_de_uso/registrar_usuario'

describe RegistrarUsuario do
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:caso_de_uso) { described_class.new(repositorio_usuarios) }

  describe 'ejecutar' do
    it 'registra un nuevo usuario correctamente' do
      expect(repositorio_usuarios).to receive(:save) do |usuario|
        expect(usuario).to have_attributes(
          email: 'test@example.com',
          nombre: 'Test User',
          username: 'testuser',
          telegram_chat_id: '123456789'
        )
      end

      caso_de_uso.ejecutar('test@example.com', 'Test User', 'testuser', '123456789')
    end
  end
end
