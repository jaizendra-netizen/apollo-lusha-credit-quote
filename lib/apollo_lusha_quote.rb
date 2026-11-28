# frozen_string_literal: true

# Credit and plan arithmetic for the OneGTMLab comparison "Apollo vs Lusha".
# Every figure below is what that page states (verified 25 Oct 2026, read again 28 Nov 2026).
# Where the page is silent the value is nil and the report prints "not stated".
module ApolloLushaQuote
  SOURCE = "https://www.onegtmlab.dev/tool-directory/compare/apollo-vs-lusha"
  READ = "page verified 25 Oct 2026, read 28 Nov 2026"

  # Credits per record
  APOLLO_PERSON = 1   # matched person's email and data
  APOLLO_MOBILE = 8   # added when a mobile number is returned
  LUSHA_EMAIL = 1
  LUSHA_PHONE = 5
  APOLLO_BULK = 10    # records per bulk call
  LUSHA_BULK = 100    # records per call

  # monthly/annual: price per seat (Apollo) or per plan (Lusha) per month.
  # credits_month / credits_year: allowance per seat (Apollo) or per plan (Lusha).
  # per_min / per_day: API calls allowed; nil = the page gives no figure.
  APOLLO = {
    "Apollo Free" => { monthly: 0, annual: 0, credits_month: 75, credits_year: 900, per_min: 50, per_day: 600, min_seats: 1 },
    "Apollo Basic" => { monthly: 65, annual: 49, credits_month: 2_500, credits_year: 30_000, per_min: 1_000, per_day: nil, min_seats: 1 },
    "Apollo Professional" => { monthly: 99, annual: 79, credits_month: 4_000, credits_year: 48_000, per_min: 1_000, per_day: nil, min_seats: 1 },
    # Organization: annual billing only, minimum 3 seats; the page gives no monthly credit figure
    "Apollo Organization" => { monthly: nil, annual: 119, credits_month: nil, credits_year: 72_000, per_min: 1_000, per_day: nil, min_seats: 3 }
  }.freeze

  LUSHA = {
    "Lusha Free" => { monthly: 0, annual: nil, credits_month: 40, credits_year: nil, per_min: 40, per_day: 100, seats: 1 },
    "Lusha Starter" => { monthly: 49.90, annual: 37.45, annual_total: 449.10, credits_month: 400, credits_year: 4_800, per_min: 40, per_day: 100, seats: 1 },
    "Lusha Pro" => { monthly: 69.90, annual: 52.45, annual_total: 629.10, credits_month: 600, credits_year: 7_200, per_min: 50, per_day: 1_500, seats: 2 },
    # Premium: credits at the slider's default position; the slider changes the price
    "Lusha Premium" => { monthly: 399.90, annual: 299.95, annual_total: 3_599.10, credits_month: 3_400, credits_year: 40_800, per_min: 300, per_day: nil, seats: 5 }
  }.freeze

  Job = Struct.new(:people, :phones, :found, :months, :billing, keyword_init: true)

  module_function

  def validate!(job)
    raise ArgumentError, "people must be a positive integer" unless job.people.is_a?(Integer) && job.people.positive?
    raise ArgumentError, "phones must be between 0 and people" unless job.phones.between?(0, job.people)
    raise ArgumentError, "found rate must be between 0 and 1" unless job.found.between?(0, 1)
    raise ArgumentError, "months must be positive" unless job.months.positive?
    raise ArgumentError, "billing must be annual or monthly" unless %i[annual monthly].include?(job.billing)
    job
  end

  # Records that are billed: a miss costs 0 credits on Apollo; on Lusha NOT_FOUND is not charged
  # per the billing FAQ (the page notes one docs page disagrees).
  def found_records(job) = (job.people * job.found).round

  def phones_billed(job) = [(job.phones * job.found).round, found_records(job)].min

  def apollo_credits(job) = found_records(job) * APOLLO_PERSON + phones_billed(job) * APOLLO_MOBILE

  def lusha_credits(job) = found_records(job) * LUSHA_EMAIL + phones_billed(job) * LUSHA_PHONE

  def ceil_div(a, b) = (a + b - 1) / b

  # Seats of one Apollo plan needed. Monthly billing: the allowance is per month, unused credits do not
  # roll over, so the spend is spread evenly over the months. Annual: the year's credits are granted upfront.
  def apollo_plan(name, spec, job)
    credits = apollo_credits(job)
    price = spec[job.billing]
    allowance = job.billing == :annual ? spec[:credits_year] : spec[:credits_month]
    return { plan: name, status: "not stated for #{job.billing} billing" } if price.nil? || allowance.nil?

    need = job.billing == :annual ? credits : ceil_div(credits, job.months)
    seats = [ceil_div(need, allowance), spec[:min_seats]].max
    months_paid = job.billing == :annual ? 12 : job.months
    cost = (seats * price * months_paid).round(2)
    { plan: name, seats: seats, credits_needed: credits, allowance_per_seat: allowance,
      months_paid: months_paid, cost: cost, status: "ok" }
  end

  # Lusha plans carry seats; the page does not say whether you can buy more than one plan,
  # so a plan that is too small is reported as short, never multiplied.
  def lusha_plan(name, spec, job)
    credits = lusha_credits(job)
    price = spec[job.billing]
    allowance = job.billing == :annual ? spec[:credits_year] : spec[:credits_month]
    return { plan: name, status: "not stated for #{job.billing} billing" } if price.nil? || allowance.nil?

    need = job.billing == :annual ? credits : ceil_div(credits, job.months)
    months_paid = job.billing == :annual ? 12 : job.months
    # the page prints the yearly total for annual billing ($449.10 on Starter), so use it as stated
    cost = job.billing == :annual && spec[:annual_total] ? spec[:annual_total] : (price * months_paid).round(2)
    short = [need - allowance, 0].max
    { plan: name, seats: spec[:seats], credits_needed: credits, allowance_per_seat: allowance,
      months_paid: months_paid, cost: cost, short: short,
      status: short.zero? ? "ok" : "short by #{short} credits (page does not say whether a second plan can be bought)" }
  end

  def api_calls(job)
    n = found_records(job)
    { apollo: ceil_div(job.people, APOLLO_BULK), lusha: ceil_div(job.people, LUSHA_BULK), records: n }
  end

  # Minutes and days to push the calls through a plan's published API allowance.
  def call_time(calls, spec)
    minutes = spec[:per_min] ? ceil_div(calls, spec[:per_min]) : nil
    days = spec[:per_day] ? ceil_div(calls, spec[:per_day]) : nil
    { minutes: minutes, days: days }
  end

  def quote(job)
    validate!(job)
    calls = api_calls(job)
    {
      source: SOURCE, read: READ,
      apollo_credits: apollo_credits(job), lusha_credits: lusha_credits(job),
      apollo_calls: calls[:apollo], lusha_calls: calls[:lusha],
      apollo_plans: APOLLO.map { |n, s| apollo_plan(n, s, job).merge(call_time(calls[:apollo], s)) },
      lusha_plans: LUSHA.map { |n, s| lusha_plan(n, s, job).merge(call_time(calls[:lusha], s)) }
    }
  end

  def money(v) = v.nil? ? "not stated" : format("$%.2f", v)

  def fmt(v) = v.nil? ? "not stated" : v.to_s

  def render(q)
    out = ["Source: #{q[:source]} (#{q[:read]})", ""]
    out << "Credits: Apollo #{q[:apollo_credits]} (1 per matched person + 8 per mobile), Lusha #{q[:lusha_credits]} (1 per email + 5 per phone)"
    out << "API calls: Apollo #{q[:apollo_calls]} (10 per call), Lusha #{q[:lusha_calls]} (up to 100 per call)"
    out << ""
    (q[:apollo_plans] + q[:lusha_plans]).each do |p|
      if p[:cost].nil?
        out << format("%-20s %s", p[:plan], p[:status])
      else
        out << format("%-20s %2d seat(s) %12s for %2d month(s)  %-6s minutes %-10s days %-10s",
                      p[:plan], p[:seats], money(p[:cost]), p[:months_paid], p[:status] == "ok" ? "fits" : "short",
                      fmt(p[:minutes]), fmt(p[:days]))
        out << "  #{p[:status]}" unless p[:status] == "ok"
      end
    end
    out.join("\n")
  end
end
