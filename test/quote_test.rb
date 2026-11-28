# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/apollo_lusha_quote"

class QuoteTest < Minitest::Test
  Q = ApolloLushaQuote

  def job(**k) = Q::Job.new(**{ people: 1000, phones: 0, found: 1.0, months: 1, billing: :annual }.merge(k))

  def test_apollo_credits_per_person_and_mobile
    assert_equal 1000, Q.apollo_credits(job)
    assert_equal 1000 + 8 * 100, Q.apollo_credits(job(phones: 100))
  end

  def test_lusha_credits_per_email_and_phone
    assert_equal 1000 + 5 * 100, Q.lusha_credits(job(phones: 100))
  end

  def test_phone_total_nine_on_apollo_five_extra_on_lusha
    one = job(people: 1, phones: 1)
    assert_equal 9, Q.apollo_credits(one)
    assert_equal 6, Q.lusha_credits(one)
  end

  def test_found_rate_means_misses_cost_nothing
    assert_equal 800, Q.apollo_credits(job(found: 0.8))
  end

  def test_apollo_annual_seats_use_yearly_allowance
    p = Q.apollo_plan("Apollo Basic", Q::APOLLO["Apollo Basic"], job(people: 40_000))
    assert_equal 2, p[:seats]
    assert_equal 2 * 49 * 12, p[:cost]
  end

  def test_apollo_monthly_spreads_over_months
    p = Q.apollo_plan("Apollo Basic", Q::APOLLO["Apollo Basic"], job(people: 10_000, months: 2, billing: :monthly))
    assert_equal 2, p[:seats] # 5,000 a month against 2,500 a seat
    assert_equal 2 * 65 * 2, p[:cost]
  end

  def test_apollo_organization_minimum_three_seats
    p = Q.apollo_plan("Apollo Organization", Q::APOLLO["Apollo Organization"], job(people: 100))
    assert_equal 3, p[:seats]
  end

  def test_apollo_organization_not_stated_on_monthly_billing
    p = Q.apollo_plan("Apollo Organization", Q::APOLLO["Apollo Organization"], job(billing: :monthly))
    assert_match(/not stated/, p[:status])
  end

  def test_lusha_free_has_no_annual_figure
    p = Q.lusha_plan("Lusha Free", Q::LUSHA["Lusha Free"], job)
    assert_match(/not stated/, p[:status])
    assert_nil p[:cost]
  end

  def test_lusha_annual_total_is_the_page_figure
    p = Q.lusha_plan("Lusha Starter", Q::LUSHA["Lusha Starter"], job(people: 1000))
    assert_equal 449.10, p[:cost]
  end

  def test_lusha_short_is_reported_not_multiplied
    p = Q.lusha_plan("Lusha Starter", Q::LUSHA["Lusha Starter"], job(people: 10_000))
    assert_equal 5_200, p[:short]
    assert_match(/short by/, p[:status])
  end

  def test_call_counts
    assert_equal 100, Q.api_calls(job)[:apollo]
    assert_equal 10, Q.api_calls(job)[:lusha]
  end

  def test_call_time_days_nil_when_page_silent
    t = Q.call_time(50, Q::APOLLO["Apollo Basic"])
    assert_equal 1, t[:minutes]
    assert_nil t[:days]
  end

  def test_call_time_days_on_lusha_free
    assert_equal 2, Q.call_time(150, Q::LUSHA["Lusha Free"])[:days]
  end

  def test_validation
    assert_raises(ArgumentError) { Q.quote(job(phones: 2000)) }
    assert_raises(ArgumentError) { Q.quote(job(people: 0)) }
    assert_raises(ArgumentError) { Q.quote(job(found: 1.5)) }
  end

  def test_render_prints_not_stated_and_source
    out = Q.render(Q.quote(job(billing: :monthly)))
    assert_includes out, "onegtmlab.dev/tool-directory/compare/apollo-vs-lusha"
    assert_includes out, "not stated"
  end
end
