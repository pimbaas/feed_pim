# frozen_string_literal: true

RSpec.describe FeedPim::Resources::NameLookup do
  include_context "with client"

  before do
    stub_request(:get, "#{api_url}/v2/attributes")
      .with(query: hash_including(page: "0"))
      .to_return(status: 200,
                 body: { content: [
                   { id: "uuid-nobb", name: [{ languageCode: "nb", value: "NOBB Nummer" }],
                     dataType: "LONG" },
                   { id: "uuid-nrf", name: [{ languageCode: "nb", value: "NRF Nummer" },
                                            { languageCode: "en", value: "NRF Number" }],
                     dataType: "LONG" }
                 ], totalElements: 2, totalPages: 1, size: 100, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
  end

  describe "#find_by_name" do
    it "returns the matching item, case-insensitive by default" do
      expect(client.attributes.find_by_name("nobb nummer").id).to eq("uuid-nobb")
    end

    it "returns nil when nothing matches" do
      expect(client.attributes.find_by_name("does-not-exist")).to be_nil
    end

    it "respects case_sensitive: true" do
      expect(client.attributes.find_by_name("nobb nummer", case_sensitive: true)).to be_nil
      expect(client.attributes.find_by_name("NOBB Nummer", case_sensitive: true).id).to eq("uuid-nobb")
    end

    it "respects language filter" do
      expect(client.attributes.find_by_name("NRF Number", language: "en").id).to eq("uuid-nrf")
      expect(client.attributes.find_by_name("NRF Number", language: "nb")).to be_nil
    end

    it "memoizes results — repeat lookups don't re-iterate" do
      client.attributes.find_by_name("NOBB Nummer")
      client.attributes.find_by_name("NOBB Nummer")
      # The stub returns one page (totalPages=1), so #each makes a single request.
      # Two find_by_name calls should still only have made that one underlying call.
      expect(WebMock).to have_requested(:get, "#{api_url}/v2/attributes")
        .with(query: hash_including(page: "0")).once
    end

    it "caches misses too" do
      client.attributes.find_by_name("nope")
      client.attributes.find_by_name("nope")
      expect(WebMock).to have_requested(:get, "#{api_url}/v2/attributes")
        .with(query: hash_including(page: "0")).once
    end
  end

  describe "#find_by_name!" do
    it "raises FeedPim::LookupError when no match" do
      expect { client.attributes.find_by_name!("nope") }
        .to raise_error(FeedPim::LookupError, /No Attributes with name "nope"/)
    end

    it "returns the item when found" do
      expect(client.attributes.find_by_name!("NOBB Nummer").id).to eq("uuid-nobb")
    end
  end

  describe "#id_for_name" do
    it "returns the id of the matching item" do
      expect(client.attributes.id_for_name("NOBB Nummer")).to eq("uuid-nobb")
    end

    it "returns nil when no match" do
      expect(client.attributes.id_for_name("nope")).to be_nil
    end
  end

  describe "#reset_name_lookup_cache!" do
    it "forces a re-iteration on the next lookup" do
      client.attributes.find_by_name("NOBB Nummer")
      client.attributes.reset_name_lookup_cache!
      client.attributes.find_by_name("NOBB Nummer")
      expect(WebMock).to have_requested(:get, "#{api_url}/v2/attributes")
        .with(query: hash_including(page: "0")).twice
    end
  end

  describe "rolled out across resources" do
    %i[attributes attribute_groups relations entity_types media_roles product_statuses].each do |accessor|
      it "is included in client.#{accessor}" do
        expect(client.public_send(accessor).class.include?(described_class)).to be(true)
      end
    end
  end
end
