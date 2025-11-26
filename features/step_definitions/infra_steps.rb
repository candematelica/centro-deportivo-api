require_relative '../../lib/version'

Cuando('pido get version') do
  @response = faraday.get '/version'
end

Entonces('obtengo la version de la api') do
  expect(@response.status).to be == 200
  expect(JSON.parse(@response.body)['version']).to eq Version.current
end

Entonces('la respuesta es de tipo json') do
  expect(@response.headers['Content-Type']).to eq 'application/json'
end
