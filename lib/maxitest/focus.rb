# frozen_string_literal: true
module Maxitest
  module Focus
    def self.examples
      @examples ||= {}
    end

    def self.groups
      @groups ||= []
    end

    # true once any fit, fdescribe or fcontext was declared, so tools can skip partial test runs
    def self.active?
      examples.any? || groups.any?
    end

    module Examples
      def fit(...)
        name = it(...)
        (Focus.examples[self] ||= []) << name
        name
      end
    end

    module Groups
      private

      def fdescribe(...)
        group = describe(...)
        Focus.groups << group
        group
      end

      alias fcontext fdescribe
    end

    module Filter
      def runnable_methods
        return super unless Focus.active?
        return super if Focus.groups.any? { |group| self <= group }

        super & Focus.examples.fetch(self, [])
      end
    end
  end
end

Minitest::Spec::DSL.include(Maxitest::Focus::Examples)
Object.include(Maxitest::Focus::Groups)
Minitest::Test.singleton_class.prepend(Maxitest::Focus::Filter)
