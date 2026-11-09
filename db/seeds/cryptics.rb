cryptics = [
  {
    source_id: "seed-001",
    statement: "Mi metido en el hogar da una prenda",
    enumeration: "(6)",
    answer: "CAMISA",
    cryptic_type: "contenedor",
    difficulty: "medio",
    definitions: [ "una prenda" ],
    indicators: [ "metido en" ],
    material: [ "Mi", "el hogar" ],
    hint: "Pensá en un sinónimo de 'hogar' y metele 'Mi' en el medio.",
    explanation: "'el hogar' es sinónimo de CASA; 'metido en' indica que hay que insertar MI dentro: CA-MI-SA = CAMISA."
  },
  {
    source_id: "seed-002",
    statement: "Pato rosado esconde un animal de las corridas",
    enumeration: "(4)",
    answer: "TORO",
    cryptic_type: "oculta",
    difficulty: "facil",
    definitions: [ "un animal de las corridas" ],
    indicators: [ "esconde" ],
    material: [ "Pato rosado" ],
    hint: "La respuesta está escondida dentro de las palabras del enunciado.",
    explanation: "TORO queda oculto entre el final de 'Pato' y el comienzo de 'rosado': pa-TO RO-sado."
  },
  {
    source_id: "seed-003",
    statement: "Amor loco da una fruta del bosque",
    enumeration: "(4)",
    answer: "MORA",
    cryptic_type: "anagrama",
    difficulty: "facil",
    definitions: [ "una fruta del bosque" ],
    indicators: [ "loco" ],
    material: [ "Amor" ],
    hint: "Reordená las letras de la primera palabra.",
    explanation: "'loco' indica anagrama: las letras de AMOR reordenadas forman MORA."
  },
  {
    source_id: "seed-004",
    statement: "Felino o herramienta para cambiar la rueda",
    enumeration: "(4)",
    answer: "GATO",
    cryptic_type: "doble_definicion",
    difficulty: "facil",
    definitions: [ "Felino", "herramienta para cambiar la rueda" ],
    indicators: [],
    material: [],
    hint: "Dos pistas distintas llevan a la misma palabra.",
    explanation: "'Felino' y 'herramienta para cambiar la rueda' son dos definiciones independientes de GATO."
  },
  {
    source_id: "seed-005",
    statement: "Al principio, ocho sapos observan un animal peludo",
    enumeration: "(3)",
    answer: "OSO",
    cryptic_type: "iniciales",
    difficulty: "medio",
    definitions: [ "un animal peludo" ],
    indicators: [ "Al principio" ],
    material: [ "ocho sapos observan" ],
    hint: "Fijate en la primera letra de cada palabra indicada.",
    explanation: "'Al principio' indica iniciales: Ocho, Sapos, Observan -> O-S-O = OSO."
  },
  {
    source_id: "seed-006",
    statement: "Rama de vuelta para querer",
    enumeration: "(4)",
    answer: "AMAR",
    cryptic_type: "inversion",
    difficulty: "medio",
    definitions: [ "querer" ],
    indicators: [ "de vuelta" ],
    material: [ "Rama" ],
    hint: "Leé la palabra clave al revés.",
    explanation: "'de vuelta' indica inversión: RAMA leída al revés es AMAR."
  },
  {
    source_id: "seed-007",
    statement: "Helado sin cabeza: corriente de agua",
    enumeration: "(3)",
    answer: "RÍO",
    cryptic_type: "supresion",
    difficulty: "avanzado",
    definitions: [ "corriente de agua" ],
    indicators: [ "sin cabeza" ],
    material: [ "Helado" ],
    hint: "Pensá en un sinónimo y sacale la primera letra.",
    explanation: "'Helado' es sinónimo de FRÍO; 'sin cabeza' indica que hay que quitarle la primera letra: FRÍO sin la F es RÍO."
  }
]

cryptics.each do |attributes|
  cryptic = Cryptic.find_or_initialize_by(source_id: attributes[:source_id])
  cryptic.assign_attributes(attributes.merge(active: true, daily_eligible: false, author: "Seeds"))
  cryptic.save!
end
