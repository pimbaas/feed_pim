# frozen_string_literal: true

RSpec.describe FeedPim::Resources::Base do
  describe ".camel_case / .snake_case" do
    it "round-trips identifiers" do
      cases = {
        "product_no" => "productNo",
        "alt_product_no" => "altProductNo",
        "product_template_id" => "productTemplateId",
        "data_register_line_keys" => "dataRegisterLineKeys"
      }
      cases.each do |snake, camel|
        expect(described_class.camel_case(snake)).to eq(camel)
        expect(described_class.snake_case(camel)).to eq(snake)
      end
    end
  end

  describe ".camelize_keys" do
    it "recursively converts hash keys" do
      input = { product_no: "X", inner: [{ alt_product_no: "Y" }] }
      expect(described_class.camelize_keys(input)).to eq(
        "productNo" => "X",
        "inner" => [{ "altProductNo" => "Y" }]
      )
    end

    it "passes through arrays of strings" do
      expect(described_class.camelize_keys(%w[a b])).to eq(%w[a b])
    end
  end

  describe ".decode_data" do
    let(:data) { Data.define(:foo_bar, :baz) }

    it "builds the data class from camelCase keys" do
      result = described_class.decode_data(data, { "fooBar" => 1, "baz" => 2 })
      expect(result.foo_bar).to eq(1)
      expect(result.baz).to eq(2)
    end

    it "returns nil for nil input" do
      expect(described_class.decode_data(data, nil)).to be_nil
    end

    it "applies per-field decoders" do
      result = described_class.decode_data(data, { "fooBar" => 1, "baz" => 2 },
                                           decoders: { baz: ->(v) { v * 10 } })
      expect(result.foo_bar).to eq(1)
      expect(result.baz).to eq(20)
    end

    it "registers operation IDs on subclasses" do
      cls = Class.new(described_class) do
        operation :doThing
        def go = nil
      end
      expect(cls.operations[:go]).to eq("doThing")
    end
  end
end
