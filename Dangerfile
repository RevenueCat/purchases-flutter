danger.import_dangerfile(path: '../scripts/shared_dangerfile.rb')

fail_on_generated_edits([
  "lib/src/generated/",
  "api_tester/lib/api_tests/generated/",
])

require 'json'
require 'net/http'
require 'yaml'

expected_pub_dev_publisher = 'revenuecat.com'

Dir.glob(['pubspec.yaml', '*/pubspec.yaml']).each do |pubspec_path|
  pubspec = YAML.safe_load(File.read(pubspec_path))
  next if pubspec['publish_to'] == 'none'

  package = pubspec['name']
  begin
    uri = URI("https://pub.dev/api/packages/#{package}/publisher")
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 10, read_timeout: 10) do |http|
      http.get(uri.path)
    end

    case response.code
    when '200'
      publisher = JSON.parse(response.body)['publisherId']
      next if publisher == expected_pub_dev_publisher

      fail("pub.dev package `#{package}` belongs to #{publisher ? "the `#{publisher}` publisher" : 'no publisher'}. " \
           "Transfer it to `#{expected_pub_dev_publisher}` at https://pub.dev/packages/#{package}/admin")
    when '404'
      message("`#{package}` is not published to pub.dev yet. After its first release, transfer it to the " \
              "`#{expected_pub_dev_publisher}` publisher at https://pub.dev/packages/#{package}/admin")
    else
      warn("Could not check the pub.dev publisher of `#{package}`: HTTP #{response.code}")
    end
  rescue StandardError => e
    warn("Could not check the pub.dev publisher of `#{package}`: #{e.message}")
  end
end
