import swaggerJsdoc from "swagger-jsdoc";

export const swaggerSpec = swaggerJsdoc({
  definition: {
    openapi: "3.0.0",
    info: {
      title: "Gitar Shop API",
      version: "1.0.0",
      description: "Dokumentasi API toko gitar",
    },
    servers: [{ url: "/api" }],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: "http",
          scheme: "bearer",
          bearerFormat: "JWT",
        },
      },
    },
    paths: {
      "/guitars": {
        get: {
          summary: "Melihat katalog gitar",
          parameters: [
            {
              in: "query",
              name: "search",
              schema: { type: "string" },
            },
            {
              in: "query",
              name: "category_id",
              schema: { type: "integer" },
            },
          ],
          responses: {
            "200": { description: "Daftar gitar" },
            "500": { description: "Gagal mengambil data gitar" },
          },
        },
        post: {
          summary: "Menambahkan gitar (admin)",
          security: [{ bearerAuth: [] }],
          requestBody: {
            required: true,
            content: {
              "multipart/form-data": {
                schema: {
                  type: "object",
                  required: ["name", "category_id", "price", "stock"],
                  properties: {
                    name: { type: "string", minLength: 3 },
                    category_id: { type: "integer" },
                    price: { type: "number", minimum: 0 },
                    stock: { type: "integer", minimum: 0 },
                    description: { type: "string" },
                    image: { type: "string", format: "binary" },
                  },
                },
              },
            },
          },
          responses: {
            "201": { description: "Gitar berhasil ditambahkan" },
            "400": { description: "Data gitar atau file gambar tidak valid" },
            "401": { description: "Token tidak valid atau tidak tersedia" },
            "403": { description: "Akses khusus admin" },
            "413": { description: "Ukuran gambar melebihi batas" },
            "500": { description: "Gagal menambahkan gitar" },
          },
        },
      },
      "/guitars/{id}": {
        get: {
          summary: "Melihat detail gitar",
          parameters: [
            {
              in: "path",
              name: "id",
              required: true,
              schema: { type: "integer" },
            },
          ],
          responses: {
            "200": { description: "Detail gitar" },
            "404": { description: "Gitar tidak ditemukan" },
          },
        },
        put: {
          summary: "Memperbarui gitar (admin)",
          security: [{ bearerAuth: [] }],
          parameters: [
            {
              in: "path",
              name: "id",
              required: true,
              schema: { type: "integer" },
            },
          ],
          requestBody: {
            content: {
              "multipart/form-data": {
                schema: {
                  type: "object",
                  properties: {
                    name: { type: "string" },
                    category_id: { type: "integer" },
                    price: { type: "number" },
                    stock: { type: "integer" },
                    description: { type: "string" },
                    image: { type: "string", format: "binary" },
                  },
                },
              },
            },
          },
          responses: {
            "200": { description: "Gitar berhasil diperbarui" },
            "401": { description: "Token tidak valid atau tidak tersedia" },
            "403": { description: "Akses khusus admin" },
            "404": { description: "Gitar tidak ditemukan" },
          },
        },
        delete: {
          summary: "Menghapus gitar (admin)",
          security: [{ bearerAuth: [] }],
          parameters: [
            {
              in: "path",
              name: "id",
              required: true,
              schema: { type: "integer" },
            },
          ],
          responses: {
            "200": { description: "Gitar berhasil dihapus" },
            "401": { description: "Token tidak valid atau tidak tersedia" },
            "403": { description: "Akses khusus admin" },
          },
        },
      },
      "/profile": {
        get: {
          summary: "Melihat profil pengguna",
          security: [{ bearerAuth: [] }],
          responses: {
            "200": { description: "Data profil" },
            "401": { description: "Token tidak valid atau tidak tersedia" },
          },
        },
        put: {
          summary: "Memperbarui profil pengguna",
          security: [{ bearerAuth: [] }],
          requestBody: {
            content: {
              "multipart/form-data": {
                schema: {
                  type: "object",
                  properties: {
                    name: { type: "string" },
                    image: { type: "string", format: "binary" },
                  },
                },
              },
            },
          },
          responses: {
            "200": { description: "Profil berhasil diperbarui" },
            "400": { description: "Tidak ada perubahan atau file tidak valid" },
            "401": { description: "Token tidak valid atau tidak tersedia" },
          },
        },
      },
    },
  },
  apis: [],
});
