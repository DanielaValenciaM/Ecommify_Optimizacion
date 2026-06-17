// =====================================================
// Ecommify - Indices MongoDB (modulo analitico)
// Coleccion: products | Plataforma: MongoDB Atlas
// =====================================================

// -----------------------------------------------------
// INDICE 1: Compuesto siguiendo regla ESR
// (Equality, Sort, Range)
//   Equality: status, category.name
//   Sort:     computed.average_rating
//   Range:    price
// Impacto medido: docs examinados 1200 -> 40
//                 efficiency ratio  0.033 -> 1.000
// -----------------------------------------------------
db.products.createIndex(
  {
    status: 1,
    "category.name": 1,
    "computed.average_rating": -1,
    price: 1
  },
  { name: "idx_esr_catalog" }
);

// -----------------------------------------------------
// INDICE 2: Parcial
// Solo indexa productos activos con al menos un review.
// Tamano medido: 28 KB (vs 48 KB del indice completo)
// -----------------------------------------------------
db.products.createIndex(
  { "computed.average_rating": -1 },
  {
    name: "idx_partial_rated",
    partialFilterExpression: {
      status: "active",
      "computed.total_reviews": { $gt: 0 }
    }
  }
);

// -----------------------------------------------------
// INDICE 3: Texto (full-text search)
// Permite busqueda de texto completo sobre el nombre.
// -----------------------------------------------------
db.products.createIndex(
  { name: "text" },
  { name: "idx_text_name" }
);

// Indice de apoyo en reviews para el $lookup
db.reviews.createIndex({ product_id: 1 }, { name: "idx_reviews_product" });

// Verificar uso de indices
// db.products.aggregate([{ $indexStats: {} }]);
