Gem::Specification.new do |s|
  s.name = "apollo-lusha-credit-quote"
  s.version = "1.0.0"
  s.summary = "Ruby CLI: credits, seats, plan cost and API calls to enrich a list on Apollo or Lusha, from the published rules on the OneGTMLab comparison page."
  s.description = "Give it a number of people and how many phones you want. It prints the credits each vendor charges (Apollo 1 per person plus 8 per mobile, Lusha 1 per email plus 5 per phone), the seats and cost per plan, and the API calls and time at each plan's published limits. Figures come from the OneGTMLab Apollo vs Lusha page; where it is silent the tool prints not stated."
  s.authors = ["Jainendra Ojha"]
  s.email = ["account@onegtmlab.dev"]
  s.license = "MIT"
  s.homepage = "https://www.onegtmlab.dev/tool-directory/compare/apollo-vs-lusha"
  s.metadata = { "source_code_uri" => "https://github.com/jaizendra-netizen/apollo-lusha-credit-quote", "homepage_uri" => "https://www.onegtmlab.dev/tool-directory/compare/apollo-vs-lusha" }
  s.required_ruby_version = ">= 2.7"
  s.files = Dir["lib/**/*.rb", "bin/*", "LICENSE", "README.md"]
  s.bindir = "bin"
  s.executables = ["apollo-lusha-credit-quote"]
end
