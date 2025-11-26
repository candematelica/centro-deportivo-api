def obtener_usuario_por_username(username)
  response = faraday.get("/usuarios/por-username/#{username}")

  return nil if response.status == 404

  expect(response.status).to eq(200)
  JSON.parse(response.body, symbolize_names: true)
end

def obtener_otro_usuario_registrado(usuario_id_excluido)
  get '/usuarios'
  expect(last_response.status).to eq(200)
  usuarios = JSON.parse(last_response.body, symbolize_names: true)
  usuarios.find { |u| u[:id] != usuario_id_excluido }
end
