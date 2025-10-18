const tipoMasa = {0: 'Maíz Amarillo', 1: 'Maíz Blanco', 2: 'Arroz'};

const tipoRelleno = {
  0: 'Recado Rojo Cerdo',
  1: 'Negro Pollo',
  2: 'Chipilín Vegetariano',
  3: 'Mezcla Chuchito',
};

const tipoEnvoltura = {0: 'Hoja Plátano', 1: 'Tusa Maíz'};

const nivelPicante = {0: 'Sin Chile', 1: 'Suave', 2: 'Chapin'};

const presentacionTamal = {0: "Unidad", 1: "Media Docena", 2: "Docena"};

const tamanoBebida = {0: 'Vaso 12Oz', 1: 'Jarro 1L'};

const tipoBebida = {
  0: 'Atole de Elote',
  1: 'Atole Shuco',
  2: 'Pinol',
  3: 'Cacao Batido',
};

const endulzante = {0: 'Panela', 1: 'Miel', 2: 'Sin Azúcar'};

const topping = {0: 'Malvaviscos', 1: 'Canela', 2: 'Ralladura de Cacao'};

const presentacionBebida = {0: 'Vaso 12Oz', 1: 'Jarro 1L'};

const categoriasInventario = {
  0: "Materia Prima",
  1: "Empaques",
  2: "Combustibles",
};

const tipoMovimiento = {0: "Entrada", 1: "Salida", 2: "Merma"};

const tipoVenta = {0: 'Local', 1: 'Envio', 2: 'Mesa'};

const tipoPago = {0: 'Tarjeta', 1: 'Efectivo'};

const Map<int, String> unidadMedida = {
  0: "Libras",
  1: "Kilogramos",
  2: "Gramos",
  3: "Unidad",
  4: "Docena",
  5: "Litros",
  6: "Galones",
};

const Map<int, List<Map<String, dynamic>>> unidadesPorCategoria = {
  0: [
    {"value": 0, "label": "Libras (lb)"},
    {"value": 1, "label": "Kilogramos (kg)"},
    {"value": 2, "label": "Gramos (g)"},
    {"value": 3, "label": "Unidad"},
    {"value": 4, "label": "Docena"},
  ],
  1: [
    {"value": 3, "label": "Unidad"},
    {"value": 4, "label": "Docena"},
  ],
  2: [
    {"value": 5, "label": "Litros (lt)"},
    {"value": 6, "label": "Galones (gal)"},
  ],
  3: [
    {"value": 0, "label": "Libras (lb)"},
    {"value": 1, "label": "Kilogramos (kg)"},
    {"value": 2, "label": "Gramos (g)"},
    {"value": 3, "label": "Unidad"},
    {"value": 4, "label": "Docena"},
  ],
};
