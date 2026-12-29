# frozen_string_literal: true
require "minitest"
require "minitest/autorun"

require "maxitest/vendor/around"
require "maxitest/interrupt" unless ENV["MAXITEST_NO_INTERRUPT"]
require "maxitest/let_bang"
require "maxitest/let_all"
require "maxitest/hook_all"
require "maxitest/pending"
require "maxitest/helpers"
require "maxitest/xit"
require "maxitest/focus"
require "maxitest/static_class_order"
require "maxitest/shorted_backtrace"

unless Gem::Specification.find_all_by_name("rails").any? # rails adds default red/green output
  require "maxitest/vendor/rg"
  Minitest.extensions << "rg"
  Minitest::RG.rg! if $stdout.tty?
end

require "maxitest/verbose_backtrace"
Minitest.extensions << Maxitest::VerboseBacktrace::MinitestPlugin

require "maxitest/line"
Minitest.extensions << Maxitest::Line::MinitestPlugin

Minitest::Spec::DSL.send(:define_method, :context) { |*args, &block| describe(*args, &block) }

class << Minitest::Test
  alias order_dependent! i_suck_and_my_tests_are_order_dependent!
end

# do not show maxitest as causing errors, but the last line in the users code
old = Minitest::BacktraceFilter::MT_RE
Minitest::BacktraceFilter.send(:remove_const, :MT_RE)
Minitest::BacktraceFilter::MT_RE = Regexp.union(old, %r{lib/maxitest})
# if already initialized the override
if Minitest.backtrace_filter.class == Minitest::BacktraceFilter
  Minitest.backtrace_filter.regexp = Minitest::BacktraceFilter::MT_RE
end
