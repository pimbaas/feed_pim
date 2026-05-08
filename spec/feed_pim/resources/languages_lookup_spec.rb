# frozen_string_literal: true

RSpec.describe FeedPim::Resources::Languages do
  include_context "with client"

  before do
    stub_request(:get, "#{api_url}/v2/languages")
      .to_return(status: 200,
                 body: [{ code: "nb", name: "Norsk", sortNo: 0, defaultLanguage: true },
                        { code: "en", name: "English", sortNo: 1, defaultLanguage: false }].to_json,
                 headers: { "Content-Type" => "application/json" })
  end

  describe "#find_by_code" do
    it "returns the matching language" do
      expect(client.languages.find_by_code("nb").name).to eq("Norsk")
    end

    it "returns nil when no match" do
      expect(client.languages.find_by_code("xx")).to be_nil
    end

    it "memoizes" do
      client.languages.find_by_code("nb")
      client.languages.find_by_code("nb")
      expect(WebMock).to have_requested(:get, "#{api_url}/v2/languages").once
    end
  end

  describe "#find_by_code!" do
    it "raises LookupError when no match" do
      expect { client.languages.find_by_code!("xx") }
        .to raise_error(FeedPim::LookupError, /No Language with code "xx"/)
    end
  end

  describe "#reset_code_cache!" do
    it "forces a re-fetch" do
      client.languages.find_by_code("nb")
      client.languages.reset_code_cache!
      client.languages.find_by_code("nb")
      expect(WebMock).to have_requested(:get, "#{api_url}/v2/languages").twice
    end
  end
end
