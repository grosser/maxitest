# frozen_string_literal: true
require "./spec/cases/helper"

describe "ordinary group" do
  it("ignored") { flunk }
  fit("selected") { assert true }

  fcontext "selected context" do
    it("included") { assert true }
  end

  context "sibling" do
    it("ignored") { flunk }
  end
end

fdescribe "selected group" do
  it("included") { assert true }
  fit("included with fit") { assert true }

  describe "nested" do
    it("included") { assert true }
  end
end

class OrdinaryTest < Minitest::Test
  def test_ignored
    flunk
  end
end
