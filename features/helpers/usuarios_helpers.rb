def obtener_usuario_por_username(username)
  app.settings.centro_deportivo.obtener_usuario_por_username(username)
end

def obtener_otro_usuario_registrado(usuario_id_excluido)
  get '/usuarios'
  expect(last_response.status).to eq(200)
  usuarios = JSON.parse(last_response.body, symbolize_names: true)
  usuarios.find { |u| u[:id] != usuario_id_excluido }
end
