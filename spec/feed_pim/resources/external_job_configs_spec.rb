# frozen_string_literal: true

RSpec.describe FeedPim::Resources::ExternalJobConfigs do
  include_context "with client"

  it "performs the full CRUD set" do
    stub_request(:get, "#{api_url}/v2/external-jobs/configurations")
      .with(query: { page: "0", size: "10", sort: "name,asc" })
      .to_return(status: 200,
                 body: { content: [{ id: "j1", name: "nightly", urlToCall: "https://example.com/x" }],
                         totalElements: 1, totalPages: 1, size: 10, number: 0 }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:post, "#{api_url}/v2/external-jobs/configurations")
      .to_return(status: 201, body: { id: "j1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{api_url}/v2/external-jobs/configurations/j1")
      .to_return(status: 200, body: { id: "j1" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:patch, "#{api_url}/v2/external-jobs/configurations/j1")
      .to_return(status: 200, body: { id: "j1", name: "updated" }.to_json,
                 headers: { "Content-Type" => "application/json" })
    stub_request(:delete, "#{api_url}/v2/external-jobs/configurations/j1")
      .to_return(status: 204, body: "")

    page = client.external_job_configs.list(page: 0, size: 10, sort: ["name,asc"])
    expect(page.content.first).to be_a(FeedPim::Types::ExternalJobConfig)
    expect(page.content.first.url_to_call).to eq("https://example.com/x")

    expect(client.external_job_configs.create(name: "nightly").id).to eq("j1")
    expect(client.external_job_configs.get("j1").id).to eq("j1")
    expect(client.external_job_configs.update("j1", name: "updated").name).to eq("updated")
    expect(client.external_job_configs.delete("j1")).to be_nil
  end
end
