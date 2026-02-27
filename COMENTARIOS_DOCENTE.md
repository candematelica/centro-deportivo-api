Les dejamos el feedback de su TP2.
Estas tres semanas hicieron un muy buen trabajo:


✅ Cubrieron todas las funcionalidades del MVP


✅ Tuvieron una excelente comunicación durante las tres iteraciones.


✅ En líneas generales realizaron muy buenas presentaciones de fin de iteración.


✅ Mantuvieron plannings muy organizadas y productivas


✅ Incorporaron una capa de “casos de uso” que mejoró la separación de responsabilidades y alivió bastante a centro_deportivo.


✅ Tienen varios objetos de dominio.


✅ Respetaron arquitectura hexagonal.


Por otro lado, algunos puntos a mejorar:


🟡 La lógica de negocio quedó repartida entre servicios, casos de uso y centro_deportivo, lo que dificulta la cohesión.


🟡 Algunas rutas no son del todo RESTful
(por ejemplo: PUT /reservas/:id/estado/cancelada o PUT /reservas/:id/estado/ausente).


🟡 Algunos commits son demasiado grandes y podrían haberse dividido en varios más pequeños. Algunos ejemplos son:


ce5e2c95: Como mínimo podrían haber separado el commit en obtener_canchas_recurrentes_disponibles
y obtener_cancha_recurrente_a_asignar.


8343a4d1: Como mínimo podrían haber separado por un lado el repositorio y por el otro las notificaciones.




🟡 Tienen commits donde definen los steps para todos los escenarios de una US en lugar de definir solo los del escenario a desarrollar.


🟠 Durante la tercera iteración, al notificarles un error en la consulta de mis_reservas, la corrección tardó en llegar y nos lo seguíamos encontrando durante la validación de varias US.


❌ Un punto importante: están aprovechando el momento de obtener mis reservas para actualizarles el estado.


El trabajo se encuentra aprobado, ¡felicitaciones!

NOTA: 7