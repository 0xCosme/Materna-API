# Materna Front-End

Aplicação web institucional do projeto Materna.

## Integração com a API

O front usa `VITE_API_URL` como URL base completa da API, incluindo `/v1/materna`.
Sem essa variável, usa automaticamente `http://<host-atual>:9090/v1/materna`, que
corresponde à porta publicada pelo `docker-compose.yml`.

Para os uploads de imagens e documentos, configure também
`VITE_CLOUDINARY_CLOUD_NAME` e `VITE_CLOUDINARY_UPLOAD_PRESET`.