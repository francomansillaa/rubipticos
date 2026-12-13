require "test_helper"

class CrypticTest < ActiveSupport::TestCase
  include CrypticValidatorTestHelper

  def valid_cryptic_attributes
    {
      source_id: "cr-013",
      statement: "Mi metido en el hogar da una prenda",
      enumeration: "(6)",
      answer: "CAMISA",
      definitions: [ "una prenda" ],
      indicators: [ "metido en" ],
      material: [ "Mi", "el hogar" ],
      cryptic_type: "contenedor",
      difficulty: "medio",
      hint: "El hogar es una palabra de cuatro letras. Partila al medio y meté MI.",
      explanation: "MI dentro de CASA (el hogar): CA + MI + SA = CAMISA.",
      author: "Cátedra"
    }
  end

  test "a cryptic with valid attributes is valid" do
    assert build_cryptic.valid?
  end

  test "statement is required" do
    cryptic = build_cryptic(statement: nil)
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:statement], "no puede estar en blanco"
  end

  test "answer is required" do
    cryptic = build_cryptic(answer: nil)
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:answer], "no puede estar en blanco"
  end

  test "cryptic_type is required" do
    cryptic = build_cryptic(cryptic_type: nil)
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:cryptic_type], "no puede estar en blanco"
  end

  test "difficulty is required" do
    cryptic = build_cryptic(difficulty: nil)
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:difficulty], "no puede estar en blanco"
  end

  test "enumeration is required" do
    cryptic = build_cryptic(enumeration: nil)
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:enumeration], "no puede estar en blanco"
  end

  test "source_id is required" do
    cryptic = build_cryptic(source_id: nil)
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:source_id], "no puede estar en blanco"
  end

  test "source_id must be unique" do
    build_cryptic.save!
    duplicate = build_cryptic(source_id: valid_cryptic_attributes[:source_id])
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:source_id], "ya está en uso"
  end

  test "cryptic_type outside the allowed list is invalid" do
    cryptic = build_cryptic(cryptic_type: "inexistente")
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:cryptic_type], "no está incluido en la lista"
  end

  test "difficulty outside the allowed list is invalid" do
    cryptic = build_cryptic(difficulty: "inexistente")
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:difficulty], "no está incluido en la lista"
  end

  test "enumeration that does not match the answer length is invalid" do
    cryptic = build_cryptic(enumeration: "(5)")
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:enumeration], "no coincide con la longitud de la respuesta"
  end

  test "enumeration without any digits is invalid" do
    cryptic = build_cryptic(enumeration: "()")
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:enumeration], "tiene que incluir al menos un número"
  end

  test "enumeration made only of letters is invalid" do
    cryptic = build_cryptic(enumeration: "(abc)")
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:enumeration], "tiene que incluir al menos un número"
  end

  test "enumeration length ignores accents in the answer" do
    cryptic = build_cryptic(
      statement: "Vehículo que viaja al revés (6)",
      answer: "CAMIÓN",
      enumeration: "(6)",
      definitions: [],
      indicators: [],
      material: []
    )
    assert cryptic.valid?
  end

  test "enumeration sums all numbers for multi-word answers" do
    cryptic = build_cryptic(
      statement: "Corre rápido hacia el hogar (5,6)",
      answer: "CORRE RAPIDO",
      enumeration: "(5,6)",
      definitions: [],
      indicators: [],
      material: []
    )
    assert cryptic.valid?
  end

  test "definitions elements must appear in the statement" do
    cryptic = build_cryptic(definitions: [ "no está en el enunciado" ])
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:definitions], "tiene que aparecer en el enunciado"
  end

  test "indicators elements must appear in the statement" do
    cryptic = build_cryptic(indicators: [ "no está en el enunciado" ])
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:indicators], "tiene que aparecer en el enunciado"
  end

  test "material elements must appear in the statement" do
    cryptic = build_cryptic(material: [ "no está en el enunciado" ])
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "tiene que aparecer en el enunciado"
  end

  test "a list with multiple missing elements adds a single error" do
    cryptic = build_cryptic(material: [ "no está", "tampoco está" ])
    assert_not cryptic.valid?
    assert_equal 1, cryptic.errors[:material].count
  end

  test "double definition with a single definition is invalid" do
    cryptic = build_cryptic(
      statement: "una prenda (6)",
      cryptic_type: "doble_definicion",
      definitions: [ "una prenda" ],
      indicators: [],
      material: []
    )
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:definitions], "tiene que tener exactamente 2 elementos cuando el tipo es doble definición"
  end

  test "double definition with exactly two definitions is valid" do
    cryptic = build_cryptic(
      statement: "una prenda y un animal (6)",
      cryptic_type: "doble_definicion",
      definitions: [ "una prenda", "un animal" ],
      indicators: [],
      material: []
    )
    assert cryptic.valid?
  end

  test "a list that is not an array is invalid" do
    cryptic = build_cryptic(material: "el hogar")
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "tiene que ser una lista"
  end

  test "active scope excludes inactive cryptics" do
    assert_includes Cryptic.active, cryptics(:medio)
    assert_not_includes Cryptic.active, cryptics(:medio_inactivo)
  end

  test "unplayed_by excludes cryptics the player already has a game for" do
    assert_not_includes Cryptic.unplayed_by(players(:ana)), cryptics(:facil)
    assert_includes Cryptic.unplayed_by(players(:ana)), cryptics(:facil_dos)
  end

  test "unplayed_by excludes a cryptic whose game ended in surrendered" do
    player = Player.create!(token: "unplayed-by-surrendered", name: "Jugador Rendido")
    cryptic = build_cryptic(source_id: "unplayed-by-surrendered")
    cryptic.save!
    player.games.create!(cryptic: cryptic, status: :surrendered, started_at: Time.current,
                          finished_at: Time.current, points: 0)

    assert_not_includes Cryptic.unplayed_by(player), cryptic
  end

  test "destroying a cryptic with games is restricted" do
    assert_raises(ActiveRecord::DeleteRestrictionError) { cryptics(:facil).destroy! }
  end

  test "authors lists the distinct authors present in the catalog, sorted" do
    build_cryptic(source_id: "cryptic-authors-list", author: "Autor de prueba").save!
    build_cryptic(source_id: "cryptic-authors-blank", author: "").save!
    build_cryptic(source_id: "cryptic-authors-nil", author: nil).save!

    authors = Cryptic.authors

    assert_includes authors, "Autor de prueba"
    assert_equal authors.uniq, authors
    assert_equal authors.sort, authors
    assert_empty authors.select(&:blank?)
  end

  test "ransackable_attributes only exposes the listing filters" do
    assert_equal %w[ difficulty cryptic_type active author ], Cryptic.ransackable_attributes
    assert_empty Cryptic.ransackable_associations
    assert_empty Cryptic.ransackable_scopes
  end

  test "ransack filters by difficulty, type, status and author" do
    advanced = build_cryptic(source_id: "ransack-advanced", difficulty: "avanzado", cryptic_type: "homofono",
                             author: "Autora Ransack", active: false)
    advanced.save!

    assert_includes Cryptic.ransack(difficulty_eq: "avanzado").result, advanced
    assert_includes Cryptic.ransack(cryptic_type_eq: "homofono").result, advanced
    assert_includes Cryptic.ransack(active_eq: "false").result, advanced
    assert_not_includes Cryptic.ransack(active_eq: "true").result, advanced
    assert_equal [ advanced ], Cryptic.ransack(author_eq: "Autora Ransack").result.to_a
  end

  test "ransack ignores blank values and attributes outside the allowlist" do
    assert_equal Cryptic.count, Cryptic.ransack(difficulty_eq: "", active_eq: "").result.count
    assert_equal Cryptic.count, Cryptic.ransack(answer_cont: "zzz", source_id_eq: "zzz").result.count
  end
end
