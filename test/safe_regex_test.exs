defmodule Util.SafeRegexTest do
  use ExUnit.Case, async: true

  alias Util.SafeRegex

  describe "validate_pattern/1" do
    test "accepts a valid pattern" do
      assert :ok = SafeRegex.validate_pattern("^[0-9]+$")
    end

    test "rejects nil" do
      assert {:error, :invalid_pattern} = SafeRegex.validate_pattern(nil)
    end

    test "rejects empty pattern" do
      assert {:error, :invalid_pattern} = SafeRegex.validate_pattern("")
    end

    test "rejects malformed pattern" do
      assert {:error, :invalid_pattern} = SafeRegex.validate_pattern("[")
    end

    test "rejects pattern over the length cap" do
      pattern = String.duplicate("a", SafeRegex.max_pattern_length() + 1)
      assert {:error, :pattern_too_long} = SafeRegex.validate_pattern(pattern)
    end
  end

  describe "match/2" do
    test "returns {:ok, true} on match" do
      assert {:ok, true} = SafeRegex.match("^[0-9]+$", "123")
    end

    test "returns {:ok, false} on no match" do
      assert {:ok, false} = SafeRegex.match("^[0-9]+$", "abc")
    end

    test "matches the same on every supported OTP" do
      matching = [
        {"^(dev|staging|prod)$", "staging"},
        {"^v?\\d+\\.\\d+\\.\\d+$", "v1.2.3"},
        {"^[\\w.-]+$", "release-1.6"},
        {"^[a-f0-9]{7,40}$", "0f8d2cb"},
        {"^https?://[^\\s/]+", "https://example.com/a"},
        {"(?i)^true$", "TRUE"},
        {"^(?!prod).*$", "staging"},
        {"^[[:alpha:]]+_[[:digit:]]$", "job_1"}
      ]

      not_matching = [
        {"^(dev|staging|prod)$", "production"},
        {"^v?\\d+\\.\\d+\\.\\d+$", "1.2"},
        {"^[\\w.-]+$", "release 1.6"},
        {"^[a-f0-9]{7,40}$", "0f8d2c"},
        {"^(?!prod).*$", "production"}
      ]

      for {pattern, value} <- matching do
        assert {pattern, :ok} == {pattern, SafeRegex.validate_pattern(pattern)}
        assert {pattern, {:ok, true}} == {pattern, SafeRegex.match(pattern, value)}
      end

      for {pattern, value} <- not_matching do
        assert {pattern, {:ok, false}} == {pattern, SafeRegex.match(pattern, value)}
      end
    end

    test "rejects pattern over the length cap" do
      pattern = String.duplicate("a", SafeRegex.max_pattern_length() + 1)
      assert {:error, :pattern_too_long} = SafeRegex.match(pattern, "anything")
    end

    test "rejects value over the length cap" do
      value = String.duplicate("a", SafeRegex.max_value_length() + 1)
      assert {:error, :value_too_long} = SafeRegex.match("^a+$", value)
    end

    test "rejects malformed pattern" do
      assert {:error, :invalid_pattern} = SafeRegex.match("[", "anything")
    end

    test "bounded execution of an adversarial pattern terminates" do
      pattern = "^([a-zA-Z]+)*$"
      value = String.duplicate("a", 50) <> "1"

      assert {:ok, false} = SafeRegex.match(pattern, value)
    end

    test "treats nil value as no match" do
      assert {:ok, false} = SafeRegex.match("^a+$", nil)
    end

    test "treats nil pattern as invalid" do
      assert {:error, :invalid_pattern} = SafeRegex.match(nil, "anything")
    end
  end
end
