# frozen_string_literal: true

RSpec.describe FeedPim::Resources::ProductEtimFeatures do
  include_context "with client"

  let(:full_feature_body) do
    {
      featureId: "EF000001",
      name: [{ languageCode: "en", value: "Length" }],
      featureType: "RANGE",
      value: { rangeValue: { from: "10", to: "20" } },
      inherited: false,
      unit: [{ languageCode: "en", value: "mm" }],
      abbreviation: "L",
      sortNo: 0,
      featureGroup: { id: 7, featureGroupCode: "EG", name: [] },
      values: [{ valueId: "EV1", name: [] }]
    }
  end

  it "lists features and decodes nested value/group/values" do
    stub_request(:get, "#{api_url}/v2/products/p1/etim/8/features")
      .with(query: { page: "0", size: "10" })
      .to_return(status: 200,
                 body: { content: [full_feature_body],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    page = client.product_etim_features.list("p1", 8, page: 0, size: 10)
    feature = page.content.first
    expect(feature).to be_a(FeedPim::Types::ProductEtimFeature)
    expect(feature.feature_type).to eq("RANGE")
    expect(feature.value).to be_a(FeedPim::Types::ProductEtimFeatureValue)
    expect(feature.value.range_value).to be_a(FeedPim::Types::ProductEtimRangeValue)
    expect(feature.value.range_value.from).to eq("10")
    expect(feature.feature_group).to be_a(FeedPim::Types::ProductEtimFeatureGroup)
    expect(feature.values.first).to be_a(FeedPim::Types::ProductEtimFeatureValueOption)
  end

  it "updates / gets / deletes a feature" do
    stub_request(:patch, "#{api_url}/v2/products/p1/etim/8/features")
      .with(body: { featureId: "EF000001", value: "high" }.to_json)
      .to_return(status: 200, body: { featureId: "EF000001" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/products/p1/etim/8/features/EF000001")
      .to_return(status: 200, body: { featureId: "EF000001" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/products/p1/etim/8/features/EF000001")
      .to_return(status: 204, body: "")

    updated = client.product_etim_features.update("p1", 8, feature_id: "EF000001", value: "high")
    expect(updated.feature_id).to eq("EF000001")
    expect(client.product_etim_features.get("p1", 8, "EF000001").feature_id).to eq("EF000001")
    expect(client.product_etim_features.delete("p1", 8, "EF000001")).to be_nil
  end
end
