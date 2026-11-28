#!/bin/sh
# Made-up job sizes for illustration only.
set -e
ruby bin/apollo-lusha-credit-quote --people 2000 --phones 300 --found 0.85
ruby bin/apollo-lusha-credit-quote --people 12000 --phones 1500 --billing monthly --months 3
ruby bin/apollo-lusha-credit-quote --people 500 --json > /dev/null
