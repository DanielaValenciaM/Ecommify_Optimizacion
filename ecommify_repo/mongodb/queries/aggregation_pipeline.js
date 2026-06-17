// =====================================================
// Ecommify - Aggregation Pipeline optimizado MongoDB
// Calcula value_score (relacion calidad-precio) por producto
// 6 stages: $match, $project, $lookup, $addFields, $addFields, $sort
// =====================================================

// -----------------------------------------------------
// PIPELINE OPTIMIZADO
// Tecnicas aplicadas:
//   1. $match temprano: filtra usando idx_esr_catalog antes de operaciones costosas
//   2. $project temprano: reduce campos antes del $lookup
//   3. Sin $unwind + $group: se calcula con $size y $avg sobre el array
//   4. allowDiskUse: true para pipelines que excedan 100MB de RAM
// -----------------------------------------------------
db.products.aggregate([
  // 1. Filtrado temprano (usa indice)
  { $match: { status: "active", "category.name": "sports_leisure" } },

  // 2. Proyeccion temprana (reduce datos antes del lookup)
  { $project: { name: 1, "category.name": 1, price: 1 } },

  // 3. Join con reviews (solo sobre productos ya filtrados)
  {
    $lookup: {
      from: "reviews",
      localField: "_id",
      foreignField: "product_id",
      as: "reviews"
    }
  },

  // 4. Transformacion: metricas del array sin unwind
  {
    $addFields: {
      avg_review: { $avg: "$reviews.score" },
      num_reviews: { $size: "$reviews" }
    }
  },

  // 5. Calculo del value_score
  {
    $addFields: {
      value_score: {
        $multiply: [
          { $ifNull: ["$avg_review", 0] },
          { $divide: [1000, { $add: ["$price", 1] }] }
        ]
      }
    }
  },

  // 6. Ordenamiento
  { $sort: { value_score: -1 } }
], { allowDiskUse: true });


// -----------------------------------------------------
// Consultas de ejemplo que aprovechan los indices
// -----------------------------------------------------

// Catalogo: categoria + estado, ordenado por rating, rango de precio (usa idx_esr_catalog)
db.products.find(
  { "category.name": "computers_accessories", status: "active", price: { $gte: 100, $lte: 1000 } }
).sort({ "computed.average_rating": -1 });

// Busqueda full-text (usa idx_text_name)
db.products.find(
  { $text: { $search: "computers" } },
  { name: 1, price: 1, score: { $meta: "textScore" } }
).sort({ score: { $meta: "textScore" } }).limit(5);

// Validar plan de ejecucion
// db.products.find({ ... }).explain("executionStats");
