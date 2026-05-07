# frozen_string_literal: true

RSpec.describe FeedPim::Resources::ProductEpds do
  include_context "with client"

  let(:epd_body) do
    {
      uuid: "u1", version: "2.0", publicationDate: "2025-04-01", expirationYear: 2030,
      lcaResults: [{
        uuid: "lca-1", version: "1", description: [],
        unit: "kg CO2 eq",
        modules: [{ phase: "A1", value: "12.5" }, { phase: "A2", value: "0.8" }]
      }]
    }
  end

  it "lists EPD versions" do
    stub_request(:get, "#{api_url}/v2/products/p1/epds")
      .to_return(status: 200,
                 body: [
                   { uuid: "u1", version: "1.0", publicationDate: "2024-01-15", expirationYear: 2029 },
                   { uuid: "u2", version: "2.0", publicationDate: "2025-04-01", expirationYear: 2030 }
                 ].to_json,
                 headers: { "Content-Type" => "application/json" })

    versions = client.product_epds.list("p1")
    expect(versions.length).to eq(2)
    expect(versions.first).to be_a(FeedPim::Types::ProductEpdVersion)
    expect(versions.first.expiration_year).to eq(2029)
  end

  it "gets EPD by version with nested lca and module decoding" do
    stub_request(:get, "#{api_url}/v2/products/p1/epds/u1")
      .to_return(status: 200, body: epd_body.to_json,
                 headers: { "Content-Type" => "application/json" })

    epd = client.product_epds.get("p1", "u1")
    expect(epd).to be_a(FeedPim::Types::ProductEpd)
    expect(epd.lca_results.first).to be_a(FeedPim::Types::ProductEpdLcaResult)
    expect(epd.lca_results.first.modules.first).to be_a(FeedPim::Types::ProductEpdModuleValue)
    expect(epd.lca_results.first.modules.first.phase).to eq("A1")
  end

  it "gets the latest EPD" do
    stub_request(:get, "#{api_url}/v2/products/p1/epds/latest")
      .to_return(status: 200, body: epd_body.to_json,
                 headers: { "Content-Type" => "application/json" })

    epd = client.product_epds.latest("p1")
    expect(epd.uuid).to eq("u1")
  end
end
