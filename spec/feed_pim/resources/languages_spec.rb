# frozen_string_literal: true

RSpec.describe FeedPim::Resources::Languages do
  include_context "with client"

  it "lists active languages as Language Data instances" do
    stub_request(:get, "#{api_url}/v2/languages")
      .to_return(status: 200,
                 body: [
                   { code: "nb", name: "Norsk", sortNo: 0, defaultLanguage: true },
                   { code: "en", name: "English", sortNo: 1, defaultLanguage: false }
                 ].to_json,
                 headers: { "Content-Type" => "application/json" })

    languages = client.languages.list
    expect(languages.length).to eq(2)
    expect(languages.first).to be_a(FeedPim::Types::Language)
    expect(languages.first.code).to eq("nb")
    expect(languages.first.default_language).to be(true)
  end
end
