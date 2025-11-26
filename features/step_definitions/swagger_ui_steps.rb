Cuando('solicito la especificación de la API con estándar OpenAPI') do
  @response = faraday.get('/openapi.json')
end

Entonces('la recibo exitosamente y sigue el estándar versión {string}') do |version_estandar|
  openapi = JSON.parse(@response.body)
  expect(@response.status).to eq 200
  expect(openapi['openapi'].start_with?(version_estandar)).to be true
  expect(openapi['info']['title'].empty?).not_to be true
end

Cuando('solicito la interfaz Swagger') do
  @response = faraday.get('/swagger')
end

Entonces('la recibo exitosamente') do
  swagger_page = @response.body
  expect(@response.status).to eq 200
  expect(swagger_page).to include('SwaggerUI')
end
