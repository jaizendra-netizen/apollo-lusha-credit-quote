# apollo-lusha-credit-quote

A Ruby command-line tool for the comparison
[Apollo vs Lusha](https://www.onegtmlab.dev/tool-directory/compare/apollo-vs-lusha) in the OneGTMLab tool directory.
Give it a number of people and how many of them you want a phone for. It prints what each vendor charges in credits, which plan and how many seats cover the job, what that costs, and how many API calls and how much time it takes at each plan's published limits.
The page was verified on 25 Oct 2026 and read again on 28 Nov 2026; where it is silent the tool prints "not stated".

What the page says, and what the tool does with it:

- **Credits:** Apollo charges 1 credit for a matched person's email and data, plus 8 when a mobile is returned (9 in total for a person with a phone). Lusha charges 1 credit per email and 5 per phone. A search that finds nothing is not charged on Apollo; Lusha's billing FAQ says NOT_FOUND is not charged, although one Lusha docs page differs. The `--found` option applies that.
- **Plans:** Apollo is per seat with credits pooled across the team, no rollover: Free 75 credits a seat a month, Basic $65 monthly or $49 annual (2,500 a month, or 30,000 a year upfront), Professional $99 or $79 (4,000 a month, 48,000 a year), Organization $119 annual only, minimum 3 seats, 72,000 a year. Lusha is per plan with seats included: Free 40 credits a month, Starter $49.90 or $37.45 (400 a month, 4,800 a year), Pro $69.90 or $52.45 (600 a month, 7,200 a year), Premium $399.90 or $299.95 (3,400 a month at the slider default). Scale is a custom quote and is not in the tables. For Apollo the tool counts seats; for Lusha the page does not say whether a second plan can be bought, so a plan that is too small is reported as short, never multiplied.
- **API calls:** Apollo bulk enrichment takes up to 10 records per call, Lusha 1 to 100. Apollo allows 1,000 enrichment calls a minute on paid plans (Free: 50 a minute, 600 a day). Lusha publishes 40 a minute and 100 a day on Free and Starter, 50 a minute and 1,500 a day on Pro, 300 a minute on Premium. Daily figures the page does not give print as "not stated".

```bash
ruby bin/apollo-lusha-credit-quote --people 2000 --phones 300 --found 0.85
ruby bin/apollo-lusha-credit-quote --people 12000 --phones 1500 --billing monthly --months 3
ruby bin/apollo-lusha-credit-quote --people 500 --json
```

Prices change; re-read the page before you rely on a figure. Ruby 3 or later, standard library only.

## Install

```bash
gem install apollo-lusha-credit-quote
```

## Test

```bash
ruby test/quote_test.rb
```

The people counts and rates in `examples/` are made up for illustration. MIT licensed.
