require "test_helper"

module Admin
  class SynchronizationsControllerTest < ActionDispatch::IntegrationTest
    setup do
      @admin = users(:one)
      @score_editor = users(:two)
    end

    teardown do
      CrypticSynchronizer.define_singleton_method(:call, @original_call) if @original_call
    end

    test "an unauthenticated visitor is redirected to the login page" do
      get admin_synchronizations_path

      assert_redirected_to new_session_path
    end

    test "a score editor cannot see the synchronizations" do
      sign_in_as(@score_editor)

      get admin_synchronizations_path

      assert_redirected_to admin_scoring_path
      assert_equal I18n.t("admin.authorization.forbidden"), flash[:alert]
    end

    test "a score editor cannot synchronize" do
      sign_in_as(@score_editor)
      calls = stub_synchronizer(unchanged_result)

      post admin_synchronizations_path

      assert_redirected_to admin_scoring_path
      assert_empty calls
    end

    test "the index shows the synchronization history" do
      Synchronization.delete_all
      create_synchronization!(version: "v-one")
      create_synchronization!(version: "v-two")
      sign_in_as(@admin)

      get admin_synchronizations_path

      assert_response :success
      assert_select "tbody tr", count: 2
      assert_select "td", text: "v-one"
      assert_select "td", text: @admin.email_address
    end

    test "the index shows an empty message without synchronizations" do
      Synchronization.delete_all
      sign_in_as(@admin)

      get admin_synchronizations_path

      assert_select "p", text: I18n.t("admin.synchronizations.index.empty")
    end

    test "the show page lists the report of a synchronization" do
      report = {
        "created" => [ "cr-900" ],
        "updated" => [],
        "deactivated" => [ "cr-001" ],
        "rejected" => [
          { "id" => "cr-104", "reasons" => [ "Respuesta no puede estar en blanco" ] },
          { "id" => nil, "reasons" => [ "Falta el id" ] }
        ]
      }
      synchronization = create_synchronization!(version: "v-report", report: report)
      sign_in_as(@admin)

      get admin_synchronization_path(synchronization)

      assert_response :success
      assert_select "span.badge", text: "cr-900"
      assert_select "span.badge", text: "cr-001"
      assert_select "td", text: "cr-104"
      assert_select "td", text: "Respuesta no puede estar en blanco"
      assert_select "td", text: I18n.t("admin.synchronizations.show.no_id")
    end

    test "the show page says nothing was rejected when the report has no rejections" do
      synchronization = create_synchronization!(version: "v-clean")
      sign_in_as(@admin)

      get admin_synchronization_path(synchronization)

      assert_select "p", text: I18n.t("admin.synchronizations.show.no_rejected")
    end

    test "an admin synchronizes and is taken to the report" do
      synchronization = create_synchronization!(version: "v-new")
      calls = stub_synchronizer(synchronized_result(synchronization))
      sign_in_as(@admin)

      post admin_synchronizations_path

      assert_redirected_to admin_synchronization_path(synchronization)
      assert_equal I18n.t("admin.synchronizations.create.synchronized"), flash[:notice]
      assert_equal [ { user: @admin } ], calls
    end

    test "an admin is told when there are no changes" do
      stub_synchronizer(unchanged_result)
      sign_in_as(@admin)

      post admin_synchronizations_path

      assert_redirected_to admin_synchronizations_path
      assert_equal I18n.t("admin.synchronizations.create.unchanged"), flash[:notice]
    end

    test "an admin is told why the synchronization failed" do
      sign_in_as(@admin)

      %i[ missing_source_url fetch_failed invalid_catalog ].each do |error|
        stub_synchronizer(failed_result(error))

        post admin_synchronizations_path

        assert_redirected_to admin_synchronizations_path
        assert_equal I18n.t("admin.synchronizations.create.failed.#{error}"), flash[:alert]
      end
    end

    test "the show page responds not found for an unknown synchronization" do
      sign_in_as(@admin)

      get admin_synchronization_path(id: 0)

      assert_response :not_found
    end

    test "a score editor cannot see a synchronization report" do
      sign_in_as(@score_editor)

      get admin_synchronization_path(id: 0)

      assert_redirected_to admin_scoring_path
    end

    private
      def stub_synchronizer(result)
        calls = []
        @original_call ||= CrypticSynchronizer.method(:call)
        CrypticSynchronizer.define_singleton_method(:call) do |**args|
          calls << args
          result
        end
        calls
      end

      def synchronized_result(synchronization)
        CrypticSynchronizer::Result.new(success?: true, status: :synchronized, error: nil, synchronization: synchronization)
      end

      def unchanged_result
        CrypticSynchronizer::Result.new(success?: true, status: :unchanged, error: nil, synchronization: nil)
      end

      def failed_result(error)
        CrypticSynchronizer::Result.new(success?: false, status: :failed, error: error, synchronization: nil)
      end

      def create_synchronization!(version:, report: {})
        Synchronization.create!(
          user: @admin,
          version: version,
          created_count: 1,
          updated_count: 0,
          deactivated_count: 0,
          rejected_count: 0,
          report: report
        )
      end
  end
end
