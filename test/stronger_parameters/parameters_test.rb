# frozen_string_literal: true

require_relative "../test_helper"

SingleCov.covered! uncovered: 3 # Covered in test/controller_test.rb

describe StrongerParameters::Parameters do
  def self.delegates_to(method, **options)
    it "delegates to #{method} with #{options.inspect}" do
      expected = Object.new
      factory = ->(**actual_options) do
        actual_options.must_equal options
        expected
      end
      ActionController::Parameters.stub(method, factory) do
        assert_same expected, subject
      end
    end
  end

  describe ".anything" do
    subject { ActionController::Parameters.anything }

    permits "1"
    permits 1
    permits []
  end

  describe ".present" do
    subject { ActionController::Parameters.present }

    permits "a"
    rejects ""

    it "allows the parameter to be omitted" do
      params({}).permit(value: subject).to_h.must_equal({})
    end

    it "rejects an omitted parameter when required" do
      assert_rejects(:value) { params({}).permit(value: subject.required) }
    end

    describe "combined with a string constraint" do
      subject { ActionController::Parameters.string & ActionController::Parameters.present }

      permits "hello"
      rejects ""
      rejects " \t\n"
      rejects 123
      rejects nil
    end

    describe "combined with an array constraint" do
      subject { ActionController::Parameters.array(ActionController::Parameters.integer) & ActionController::Parameters.present }

      permits ["1"], as: [1]
      rejects []
      rejects ["invalid"]
      rejects nil
    end
  end

  describe ".nil" do
    subject { ActionController::Parameters.nil }

    permits nil
    rejects 1
    rejects false
  end

  describe ".string" do
    subject { ActionController::Parameters.string }

    permits "a"
    rejects 1
  end

  describe ".regexp" do
    subject { ActionController::Parameters.regexp(/foo/) }

    permits "xfoox"
    rejects "bar"
  end

  describe ".lte" do
    subject { ActionController::Parameters.lte(4) }

    permits 4
    rejects 5
  end

  describe ".gt" do
    subject { ActionController::Parameters.gt(4) }

    permits 5
    rejects 4
  end

  describe ".gte" do
    subject { ActionController::Parameters.gte(4) }

    permits 4
    rejects 3
  end

  describe ".enumeration" do
    subject { ActionController::Parameters.enumeration(1, 2) }

    permits 1
    permits 2
    rejects 4
  end

  describe ".boolean" do
    subject { ActionController::Parameters.boolean }

    permits true
    permits false
    rejects nil
    permits 1, as: true
  end

  describe ".float" do
    subject { ActionController::Parameters.float }

    permits 1.0
    rejects "X"
  end

  describe ".array" do
    subject { ActionController::Parameters.array(ActionController::Parameters.id) }

    permits [1, 2]
    rejects ["X"]
    rejects "X"
  end

  describe ".size" do
    subject { ActionController::Parameters.size(1..2) }

    permits [1, 2]
    rejects []
  end

  describe ".csv" do
    subject { ActionController::Parameters.csv(ActionController::Parameters.integer) }

    permits "1, 2", as: [1, 2]
    rejects "1, X"
  end

  describe ".map" do
    subject { ActionController::Parameters.map(foo: ActionController::Parameters.id) }

    permits({foo: 1}, as: {"foo" => 1})
    rejects 1
  end

  describe ".nil_string" do
    subject { ActionController::Parameters.nil_string }

    permits "undefined", as: nil
    rejects 1
  end

  describe ".date" do
    subject { ActionController::Parameters.date }

    permits "01.01.2016", as: Date.parse("2016-01-01")
    rejects 1
  end

  describe ".date_iso8601" do
    subject { ActionController::Parameters.date_iso8601 }

    permits "2016-01-01", as: Date.iso8601("2016-01-01")
    rejects 1

    delegates_to :date, format: :iso8601

    it "passes through existing Date values unchanged" do
      value = Date.new(2018, 4, 12)
      assert_same value, params(value:).permit(value: subject)[:value]
    end
  end

  describe ".time" do
    subject { ActionController::Parameters.time }

    permits "2016-01-01 00:00:00 +0000", as: Time.parse("2016-01-01 00:00:00 +0000")
    rejects 1
  end

  describe ".time_iso8601" do
    subject { ActionController::Parameters.time_iso8601 }

    permits "2016-01-01T00:00:00Z", as: Time.iso8601("2016-01-01T00:00:00Z")
    rejects 1

    delegates_to :time, format: :iso8601

    it "passes through existing Time values unchanged" do
      value = Time.iso8601("2018-04-12T08:53:18+05:45")
      assert_same value, params(value:).permit(value: subject)[:value]
    end
  end

  describe ".datetime" do
    subject { ActionController::Parameters.datetime }

    permits "2016-01-01 00:00:00 +0000", as: Time.parse("2016-01-01 00:00:00 +0000")
    rejects 1
  end

  describe ".datetime_iso8601" do
    subject { ActionController::Parameters.datetime_iso8601 }

    permits "2016-01-01T00:00:00Z", as: DateTime.iso8601("2016-01-01T00:00:00Z")
    rejects 1

    delegates_to :datetime, format: :iso8601

    it "passes through existing DateTime values unchanged" do
      value = DateTime.iso8601("2018-04-12T08:53:18+05:45")
      assert_same value, params(value:).permit(value: subject)[:value]
    end
  end

  describe ".file" do
    subject { ActionController::Parameters.file }

    permits StringIO.new
    rejects 1
  end

  describe ".decimal" do
    subject { ActionController::Parameters.decimal 4, 2 }

    permits "12.34", as: BigDecimal("12.34")
    rejects "12345.12"
  end

  describe ".hex" do
    subject { ActionController::Parameters.hex }

    permits "ab125"
    rejects "abg"
  end

  describe ".ulid" do
    subject { ActionController::Parameters.ulid }
    permits "01GTJ6C0NF1MQX0KFZMS1RHTYF"
    rejects "o-GTJ6C0NF1MQX0KFZMS1RHTYF"
  end

  describe ".bigid" do
    subject { ActionController::Parameters.bigid }

    permits "1", as: 1
    permits 1
    permits (2**63) - 1

    rejects(-1)
    rejects "a"
    rejects 2**63

    describe "with a sentinel" do
      subject { ActionController::Parameters.bigid(sentinel: -1) }

      [-1, 0, 1, (2**63) - 1].each { |value| permits value }
      {"-1" => -1, "0" => 0, "1" => 1}.each { |string, value| permits string, as: value }
      [-2, "-2", 2**63, "a", 1.5, nil].each { |value| rejects value }
    end
  end

  describe ".id" do
    subject { ActionController::Parameters.id }

    permits "1", as: 1
    permits 1
    permits (2**31) - 1

    rejects(-1)
    rejects "a"
    rejects 2**31
  end

  describe ".ubigid" do
    subject { ActionController::Parameters.ubigid }

    permits "1", as: 1
    permits 1
    permits (2**64) - 1

    rejects(-1)
    rejects "a"
    rejects 2**64
  end

  describe ".uid" do
    subject { ActionController::Parameters.uid }

    permits "1", as: 1
    permits 1
    permits (2**32) - 1

    rejects(-1)
    rejects "a"
    rejects 2**32
  end

  describe ".integer32" do
    subject { ActionController::Parameters.integer32 }

    permits "1", as: 1
    permits (2**31) - 1
    permits(-2**31)

    rejects "a"
    rejects 2**31
    rejects(-2**31 - 1)
  end

  describe ".integer64" do
    subject { ActionController::Parameters.integer64 }

    permits "1", as: 1
    permits (2**63) - 1
    permits(-2**63)

    rejects "a"
    rejects 2**63
    rejects(-2**63 - 1)
  end

  describe "nested constraint results" do
    it "permits nested parameters accepted by a constraint" do
      permitted = params(value: {items: [{name: "Ada"}]}).permit(value: ActionController::Parameters.present)
      permitted.to_h.must_equal "value" => {"items" => [{"name" => "Ada"}]}
      permitted[:value].permitted?.must_equal true
      permitted[:value][:items].first.permitted?.must_equal true
    end

    it "permits parameter hashes inside nested arrays" do
      value = [[{name: "Ada"}], {name: "Grace"}, "text", 1, nil]
      permitted = params(value:).permit(value: ActionController::Parameters.anything)
      permitted.to_h.must_equal "value" => [[{"name" => "Ada"}], {"name" => "Grace"}, "text", 1, nil]
    end

    it "permits raw hashes returned by a constraint" do
      constraint = ActionController::Parameters.anything
      constraint.stub(:value, {items: [{name: "Ada"}]}) do
        permitted = params(value: "input").permit(value: constraint)
        permitted.to_h.must_equal "value" => {"items" => [{"name" => "Ada"}]}
      end
    end

    it "permits children added to an already-permitted constraint result" do
      value = params({}).permit!
      value[:child] = {name: "Ada"}
      refute_predicate value[:child], :permitted?

      permitted = params(value:).permit(value: ActionController::Parameters.anything)

      permitted.to_h.must_equal "value" => {"child" => {"name" => "Ada"}}
    end

    it "does not call permit! on an already-permitted constraint result" do
      value = params(items: [{name: "Ada"}]).permit!
      source = params(value:)
      filtered = params({})

      value.stub(:permit!, -> { flunk "must not call permit! on an already-permitted result" }) do
        source.send(:hash_filter, filtered, {value: ActionController::Parameters.anything})
      end
      assert_same value, filtered[:value]
    end

    [:log, ->(*) {}].each do |action|
      it "permits invalid nested values retained with action #{action.inspect}" do
        old = ActionController::Parameters.action_on_invalid_parameters
        ActionController::Parameters.action_on_invalid_parameters = action
        permitted = params(value: {items: [{name: "Ada"}]}).permit(value: ActionController::Parameters.integer)
        permitted.to_h.must_equal "value" => {"items" => [{"name" => "Ada"}]}
      ensure
        ActionController::Parameters.action_on_invalid_parameters = old
      end
    end
  end

  describe ".action_on_invalid_parameters" do
    around do |test|
      old = ActionController::Parameters.action_on_invalid_parameters
      test.call
    ensure
      ActionController::Parameters.action_on_invalid_parameters = old
    end

    it "calls a block on mismatch" do
      calls = []
      ActionController::Parameters.action_on_invalid_parameters = lambda { |*args| calls << args }
      result = params(value: "a").permit(value: ActionController::Parameters.integer32).to_h
      calls.size.must_equal 1
      calls[0].size.must_equal 2
      calls[0][0].value.must_equal "a"
      calls[0][0].message.must_equal "must be an integer"
      calls[0][1].must_equal "value"
      result.must_equal "value" => "a"
    end

    it "logs on log" do
      ActionController::Parameters.action_on_invalid_parameters = :log
      log = capture_log do
        result = params(value: "a").permit(value: ActionController::Parameters.integer32).to_h
        result.must_equal "value" => "a"
      end
      log.must_include "value must be an integer, but was: \"a\""
    end

    it "uses the configured callback again after a scoped logging override" do
      calls = []
      ActionController::Parameters.action_on_invalid_parameters = ->(_, key) { calls << key }
      StrongerParameters::Parameters.with_invalid_parameter_action(:log) do
        params(first: "invalid").permit(first: ActionController::Parameters.integer)
      end
      params(second: "invalid").permit(second: ActionController::Parameters.integer)
      assert_equal ["second"], calls
    end

    it "keeps an outer scoped override when an inner scope passes nil" do
      ActionController::Parameters.action_on_invalid_parameters = :raise
      StrongerParameters::Parameters.with_invalid_parameter_action(:log) do
        StrongerParameters::Parameters.with_invalid_parameter_action(nil) do
          params(value: "a").permit(value: ActionController::Parameters.integer)
        end
      end
    end

    it "raises on default" do
      assert_raises StrongerParameters::InvalidParameter do
        params(value: "a").permit(value: ActionController::Parameters.integer32)
      end
    end

    it "raises on :raise" do
      ActionController::Parameters.action_on_invalid_parameters = :raise
      assert_raises StrongerParameters::InvalidParameter do
        params(value: "a").permit(value: ActionController::Parameters.integer32)
      end
    end

    it "fails on unknown" do
      ActionController::Parameters.action_on_invalid_parameters = :sdfssfd
      assert_raises ArgumentError do
        params(value: "a").permit(value: ActionController::Parameters.integer32)
      end
    end
  end

  describe "mixing non constraints" do
    it "passes normal" do
      params(foo: "b", value: "a").permit(:value).to_h.must_equal "value" => "a"
    end

    it "passes nested constraints in non-constraint" do
      params(value: {key: 123}).permit(value: {key: ActionController::Parameters.integer32}).to_h
        .must_equal "value" => {"key" => 123}
    end

    it "fails nested constraints in non-constraint" do
      assert_raises StrongerParameters::InvalidParameter do
        params(value: {key: "xxx"}).permit(value: {key: ActionController::Parameters.integer32}).to_h
      end
    end

    it "passes nested constraints in non-constraint array" do
      params(value: [{key: 123}]).permit(value: [{key: ActionController::Parameters.integer32}]).to_h
        .must_equal "value" => [{"key" => 123}]
    end

    it "fails nested constraints in non-constraint array" do
      assert_raises StrongerParameters::InvalidParameter do
        params(value: [{key: "xxx"}]).permit(value: [{key: ActionController::Parameters.integer32}])
      end
    end

    describe "requireds" do
      it "does not pass if a required parameter is not supplied" do
        error = assert_raises StrongerParameters::InvalidParameter do
          params({}).permit(value: ActionController::Parameters.string.required)
        end

        assert_match("value must be present", error.message)
      end
    end

    describe "nils" do
      def pass_nil_as_constrain
        params(value: nil).permit(value: ActionController::Parameters.integer32)
      end

      def with_allow_nil_for_everything(value = true)
        old = ActionController::Parameters.allow_nil_for_everything
        ActionController::Parameters.allow_nil_for_everything = value
        yield
      ensure
        ActionController::Parameters.allow_nil_for_everything = old
      end

      it "passes with nil for non-constraints" do
        params(value: nil).permit(value: [{key: ActionController::Parameters.integer32}])
      end

      it "does not pass with nil for constraints" do
        assert_raises StrongerParameters::InvalidParameter do
          pass_nil_as_constrain
        end
      end

      it "passes with nil for constraints when allow_nil_for_everything is on" do
        with_allow_nil_for_everything do
          pass_nil_as_constrain.to_h.must_equal("value" => nil)
        end
      end

      it "does not create keys if parameter is not supplied and allow_nil_for_everything is on" do
        with_allow_nil_for_everything do
          params({}).permit(value: ActionController::Parameters.string).to_h.must_equal({})
        end
      end
    end
  end
end
