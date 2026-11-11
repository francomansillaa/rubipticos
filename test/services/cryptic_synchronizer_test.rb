require "test_helper"
require "socket"

class CrypticSynchronizerTest < ActiveSupport::TestCase
  test "creates new cryptics and records the synchronization with the correct counts and report" do
    Cryptic.update_all(active: false)

    result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json))

    assert result.success?
    assert_equal :synchronized, result.status
    sync = result.synchronization
    assert_equal users(:one), sync.user
    assert_equal "2026-10-26.1", sync.version
    assert_equal 2, sync.created_count
    assert_equal 0, sync.updated_count
    assert_equal 0, sync.deactivated_count
    assert_equal 3, sync.rejected_count

    assert_equal %w[cr-005 cr-006], sync.report["created"].sort
    assert_equal [], sync.report["updated"]
    assert_equal [], sync.report["deactivated"]

    rejected_ids = sync.report["rejected"].map { |entry| entry["id"] }
    assert_equal [ "cr-104", "cr-105", nil ], rejected_ids

    missing_answer = sync.report["rejected"].find { |entry| entry["id"] == "cr-104" }
    assert_equal [ "Respuesta no puede estar en blanco" ], missing_answer["reasons"]

    bad_enums = sync.report["rejected"].find { |entry| entry["id"] == "cr-105" }
    assert_equal 2, bad_enums["reasons"].size

    assert Cryptic.find_by(source_id: "cr-005").active?
    assert Cryptic.find_by(source_id: "cr-006").active?
  end

  test "updates a cryptic that changed and does not count an identical one as updated" do
    entries = [
      cryptic_entry(cryptics(:facil_dos)),
      cryptic_entry(cryptics(:facil_tres), ayuda: "Pista actualizada para la prueba.")
    ]

    result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json(entries: entries, version: "test-update")))

    assert result.success?
    assert_equal 0, result.synchronization.created_count
    assert_equal 1, result.synchronization.updated_count
    assert_equal [ "cr-003" ], result.synchronization.report["updated"]
    assert_equal "Pista actualizada para la prueba.", cryptics(:facil_tres).reload.hint
  end

  test "running twice with the same version returns unchanged and does not create another synchronization" do
    entries = [ cryptic_entry(cryptics(:facil_dos)) ]
    body = catalog_json(entries: entries, version: "same-version")

    first = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(body))
    assert_equal :synchronized, first.status

    count_before = Synchronization.count
    second = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(body))

    assert second.success?
    assert_equal :unchanged, second.status
    assert_nil second.synchronization
    assert_equal count_before, Synchronization.count
  end

  test "running with a different version but the same content creates nothing new" do
    Cryptic.update_all(active: false)
    entries = [ cryptic_entry_from_hash(id: "cr-900", statement: "Lo que sale del horno es un carbohidrato", enumeracion: "(3)", respuesta: "PAN", definiciones: [ "un carbohidrato" ], indicadores: [], material: [], tipo: "charada", dificultad: "facil") ]

    first = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json(entries: entries, version: "v1")))
    assert_equal 1, first.synchronization.created_count

    second = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json(entries: entries, version: "v2")))

    assert second.success?
    assert_equal :synchronized, second.status
    assert_equal 0, second.synchronization.created_count
    assert_equal 0, second.synchronization.updated_count
    assert_equal 0, second.synchronization.deactivated_count
  end

  test "an invalid cryptic is rejected with its id and reason while the rest are processed" do
    entries = [
      cryptic_entry_from_hash(id: "cr-901", statement: "Lo que sale del horno es un carbohidrato", enumeracion: "(3)", respuesta: "PAN", definiciones: [ "un carbohidrato" ], indicadores: [], material: [], tipo: "charada", dificultad: "facil"),
      cryptic_entry_from_hash(id: "cr-902", statement: "Entrada sin respuesta", enumeracion: "(4)", definiciones: [], indicadores: [], material: [], tipo: "charada", dificultad: "facil")
    ]

    result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json(entries: entries, version: "v-invalid")))

    assert result.success?
    assert_equal 1, result.synchronization.created_count
    assert_equal 1, result.synchronization.rejected_count
    rejected = result.synchronization.report["rejected"].first
    assert_equal "cr-902", rejected["id"]
    assert_equal [ "Respuesta no puede estar en blanco" ], rejected["reasons"]
    assert Cryptic.exists?(source_id: "cr-901")
    assert_not Cryptic.exists?(source_id: "cr-902")
  end

  test "an entry without id is rejected" do
    entry = cryptic_entry_from_hash(id: nil, statement: "Entrada sin id", enumeracion: "(4)", respuesta: "MATE", definiciones: [], indicadores: [], material: [], tipo: "charada", dificultad: "facil")
    entry.delete("id")

    result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json(entries: [ entry ], version: "v-missing-id")))

    assert result.success?
    assert_equal 1, result.synchronization.rejected_count
    rejected = result.synchronization.report["rejected"].first
    assert_nil rejected["id"]
    assert_equal [ I18n.t("cryptic_synchronizer.rejection_reasons.missing_id") ], rejected["reasons"]
  end

  test "an entry that is not a hash is rejected with the not_a_hash reason while the rest are processed" do
    valid_entry = cryptic_entry_from_hash(id: "cr-960", statement: "Lo que sale del horno es un carbohidrato", enumeracion: "(3)", respuesta: "PAN", definiciones: [ "un carbohidrato" ], indicadores: [], material: [], tipo: "charada", dificultad: "facil")

    result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json(entries: [ "esto no es un objeto", valid_entry ], version: "v-not-a-hash")))

    assert result.success?
    assert_equal 1, result.synchronization.created_count
    rejected = result.synchronization.report["rejected"].first
    assert_nil rejected["id"]
    assert_equal [ I18n.t("cryptic_synchronizer.rejection_reasons.not_a_hash") ], rejected["reasons"]
    assert Cryptic.exists?(source_id: "cr-960")
  end

  test "a cryptic no longer present is deactivated while an invalid one that is present is not" do
    Cryptic.update_all(active: false)
    absent = Cryptic.create!(baseline_attributes(source_id: "cr-910"))
    present_invalid = Cryptic.create!(baseline_attributes(source_id: "cr-911"))

    entry = cryptic_entry_from_hash(id: "cr-911", statement: present_invalid.statement, enumeracion: present_invalid.enumeration, definiciones: present_invalid.definitions, indicadores: present_invalid.indicators, material: present_invalid.material, tipo: present_invalid.cryptic_type, dificultad: present_invalid.difficulty)

    result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json(entries: [ entry ], version: "v-deactivate")))

    assert result.success?
    assert_not absent.reload.active?
    assert present_invalid.reload.active?
    assert_equal [ "cr-910" ], result.synchronization.report["deactivated"]
    rejected_ids = result.synchronization.report["rejected"].map { |rejection| rejection["id"] }
    assert_includes rejected_ids, "cr-911"
  end

  test "does not reactivate a cryptic an admin disabled by hand even if it is present and valid" do
    disabled = Cryptic.create!(baseline_attributes(source_id: "cr-920", active: false))
    entry = cryptic_entry_from_hash(id: "cr-920", statement: disabled.statement, enumeracion: disabled.enumeration, respuesta: disabled.answer, definiciones: disabled.definitions, indicadores: disabled.indicators, material: disabled.material, tipo: disabled.cryptic_type, dificultad: disabled.difficulty, ayuda: "Pista nueva")

    result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json(entries: [ entry ], version: "v-no-reactivate")))

    assert result.success?
    assert_equal 1, result.synchronization.updated_count
    assert_not disabled.reload.active?
    assert_equal "Pista nueva", disabled.hint
  end

  test "an empty catalog is treated as invalid and deactivates nothing" do
    Cryptic.update_all(active: false)
    present = Cryptic.create!(baseline_attributes(source_id: "cr-940"))

    result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json(entries: [])))

    assert_not result.success?
    assert_equal :failed, result.status
    assert_equal :invalid_catalog, result.error
    assert present.reload.active?
  end

  test "a duplicate id in the catalog is rejected and not counted as created or updated" do
    entry = cryptic_entry_from_hash(id: "cr-950", statement: "Lo que sale del horno es un carbohidrato", enumeracion: "(3)", respuesta: "PAN", definiciones: [ "un carbohidrato" ], indicadores: [], material: [], tipo: "charada", dificultad: "facil")

    result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json(entries: [ entry, entry ], version: "v-duplicate")))

    assert result.success?
    assert_equal 1, result.synchronization.created_count
    assert_equal 0, result.synchronization.updated_count
    assert_equal 1, result.synchronization.rejected_count
    rejected = result.synchronization.report["rejected"].first
    assert_equal "cr-950", rejected["id"]
    assert_equal [ I18n.t("cryptic_synchronizer.rejection_reasons.duplicate_id") ], rejected["reasons"]
  end

  test "a source url without a host makes the synchronization fail" do
    settings(:one).update!(source_url: "http://")

    result = CrypticSynchronizer.call(user: users(:one))

    assert_not result.success?
    assert_equal :failed, result.status
    assert_equal :fetch_failed, result.error
  end

  test "passes the configured source url to the fetcher" do
    received_url = nil
    fetcher = ->(url) { received_url = url; catalog_json }

    CrypticSynchronizer.call(user: users(:one), fetcher: fetcher)

    assert_equal settings(:one).source_url, received_url
  end

  test "rolls back everything when recording the synchronization fails" do
    Cryptic.update_all(active: false)
    entries = [ cryptic_entry_from_hash(id: "cr-930", statement: "Lo que sale del horno es un carbohidrato", enumeracion: "(3)", respuesta: "PAN", definiciones: [ "un carbohidrato" ], indicadores: [], material: [], tipo: "charada", dificultad: "facil") ]
    cryptics_before = cryptics_snapshot

    error = assert_raises(StandardError) do
      with_synchronization_create_failing do
        CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json(entries: entries, version: "v-rollback")))
      end
    end

    assert_equal "boom", error.message
    assert_not Cryptic.exists?(source_id: "cr-930")
    assert_equal cryptics_before, cryptics_snapshot
  end

  test "a timeout failure does not touch the database" do
    assert_no_db_changes do
      result = CrypticSynchronizer.call(user: users(:one), fetcher: raising_fetcher(Timeout::Error))

      assert_not result.success?
      assert_equal :failed, result.status
      assert_equal :fetch_failed, result.error
    end
  end

  test "a connection error failure does not touch the database" do
    assert_no_db_changes do
      result = CrypticSynchronizer.call(user: users(:one), fetcher: raising_fetcher(SocketError))

      assert_not result.success?
      assert_equal :fetch_failed, result.error
    end
  end

  test "a non 2xx response does not touch the database" do
    assert_no_db_changes do
      result = CrypticSynchronizer.call(user: users(:one), fetcher: raising_fetcher(CrypticSynchronizer::FetchError))

      assert_not result.success?
      assert_equal :fetch_failed, result.error
    end
  end

  test "an unparseable response does not touch the database" do
    assert_no_db_changes do
      result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning("esto no es json {"))

      assert_not result.success?
      assert_equal :invalid_catalog, result.error
    end
  end

  test "a catalog without the expected shape does not touch the database" do
    assert_no_db_changes do
      result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning({ "foo" => "bar" }.to_json))

      assert_not result.success?
      assert_equal :invalid_catalog, result.error
    end
  end

  test "returns an error without touching anything when there is no setting" do
    Setting.delete_all

    assert_no_db_changes do
      result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json))

      assert_not result.success?
      assert_equal :missing_source_url, result.error
    end
  end

  test "returns an error without touching anything when the setting has no source url" do
    settings(:one).update!(source_url: "")

    assert_no_db_changes do
      result = CrypticSynchronizer.call(user: users(:one), fetcher: fetcher_returning(catalog_json))

      assert_not result.success?
      assert_equal :missing_source_url, result.error
    end
  end

  private
    def fetcher_returning(body)
      ->(_url) { body }
    end

    def with_synchronization_create_failing
      Synchronization.define_singleton_method(:create!) { |*, **| raise StandardError, "boom" }
      yield
    ensure
      Synchronization.singleton_class.send(:remove_method, :create!)
    end

    def raising_fetcher(error_class)
      ->(_url) { raise error_class }
    end

    def cryptics_snapshot
      Cryptic.order(:id).pluck(:id, :active, :hint, :updated_at)
    end

    def synchronizations_snapshot
      Synchronization.order(:id).pluck(:id)
    end

    def assert_no_db_changes
      cryptics_before = cryptics_snapshot
      synchronizations_before = synchronizations_snapshot

      yield

      assert_equal cryptics_before, cryptics_snapshot
      assert_equal synchronizations_before, synchronizations_snapshot
    end

    def catalog_json(entries: default_entries, version: "2026-10-26.1")
      {
        "version" => version,
        "generado" => "2026-10-26",
        "fuente" => "Cátedra de Ruby on Rails",
        "cripticos" => entries
      }.to_json
    end

    def default_entries
      JSON.parse(file_fixture("cryptic_catalog.json").read)["cripticos"]
    end

    def cryptic_entry(cryptic, **overrides)
      {
        "id" => cryptic.source_id,
        "enunciado" => cryptic.statement,
        "enumeracion" => cryptic.enumeration,
        "respuesta" => cryptic.answer,
        "definiciones" => cryptic.definitions,
        "indicadores" => cryptic.indicators,
        "material" => cryptic.material,
        "tipo" => cryptic.cryptic_type,
        "dificultad" => cryptic.difficulty,
        "ayuda" => cryptic.hint,
        "explicacion" => cryptic.explanation,
        "autor" => cryptic.author
      }.merge(overrides.stringify_keys)
    end

    def cryptic_entry_from_hash(id:, statement:, enumeracion:, tipo:, dificultad:, definiciones:, indicadores:, material:, respuesta: nil, ayuda: nil)
      {
        "id" => id,
        "enunciado" => statement,
        "enumeracion" => enumeracion,
        "respuesta" => respuesta,
        "definiciones" => definiciones,
        "indicadores" => indicadores,
        "material" => material,
        "tipo" => tipo,
        "dificultad" => dificultad,
        "ayuda" => ayuda,
        "explicacion" => "Explicación de prueba.",
        "autor" => "Cátedra"
      }
    end

    def baseline_attributes(source_id:, active: true)
      {
        source_id: source_id,
        statement: "Lo que sale del horno es un carbohidrato",
        enumeration: "(3)",
        answer: "PAN",
        definitions: [ "un carbohidrato" ],
        indicators: [],
        material: [],
        cryptic_type: "charada",
        difficulty: "facil",
        active: active
      }
    end
end

class CrypticSynchronizerDefaultFetcherTest < ActiveSupport::TestCase
  def teardown
    @server&.close
    @server_thread&.join
  end

  test "returns the response body on a 200 response" do
    start_server { |socket| respond(socket, "200 OK", "cuerpo de prueba") }

    body = CrypticSynchronizer::DEFAULT_FETCHER.call(server_url)

    assert_equal "cuerpo de prueba", body
  end

  test "raises FetchError with the status on a non 2xx response" do
    start_server { |socket| respond(socket, "500 Internal Server Error", "") }

    error = assert_raises(CrypticSynchronizer::FetchError) do
      CrypticSynchronizer::DEFAULT_FETCHER.call(server_url)
    end

    assert_equal "unexpected HTTP status 500", error.message
  end

  test "raises FetchError for a url without a host" do
    assert_raises(CrypticSynchronizer::FetchError) do
      CrypticSynchronizer::DEFAULT_FETCHER.call("http://")
    end
  end

  test "raises FetchError for a non http scheme" do
    assert_raises(CrypticSynchronizer::FetchError) do
      CrypticSynchronizer::DEFAULT_FETCHER.call("ftp://example.com/catalog")
    end
  end

  private
    def start_server(&handler)
      @server = TCPServer.new("127.0.0.1", 0)
      @port = @server.addr[1]

      @server_thread = Thread.new do
        socket = @server.accept
        begin
          read_request(socket)
          handler.call(socket)
        ensure
          socket.close
        end
      end
    end

    def read_request(socket)
      loop do
        line = socket.gets
        break if line.nil? || line == "\r\n"
      end
    end

    def respond(socket, status_line, body)
      socket.write("HTTP/1.1 #{status_line}\r\nContent-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n#{body}")
    end

    def server_url
      "http://127.0.0.1:#{@port}/catalog"
    end
end
