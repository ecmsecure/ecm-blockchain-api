module ECMBlockchain
  class Asset
    extend ECMBlockchain::Routes
    extend ECMBlockchain::Request

    class << self
      def create(identity, data, member_secret=nil)
        verify_asset(data)
        headers = {}
        headers["x-member-secret"] = member_secret if member_secret
        asset(request( :post, "/#{identity}#{ASSET_URL}", data, headers ))
      end

      def timestamp(identity, data)
        verify_file(data)
        file(request( :post, "/#{identity}#{ASSET_URL}/document_timestamp", data ))
      end

      # def batch_create(identity, data)
      #   verify_batch_assets(data)
      #   request( :post, "/#{identity}#{ASSET_BATCH_URL}", data ). 
      #     collect { |asset_response| asset(asset_response) }
      # rescue => error; error
      # end

      # def retrieve(identity)
      #   response = request( :get, "/#{identity}#{MEMBERS_URL}" )
      #   return_any_errors(response)
      #   ECMBlockchain::Member.new(JSON.parse(response.body).with_indifferent_access)
      # end

      # def update(identity, data)
      #   response = request( :patch, "/#{identity}#{MEMBERS_URL}", data )
      #   return_any_errors(response)
      #   ECMBlockchain::Member.new(JSON.parse(response.body).with_indifferent_access)
      # end

      # def revoke(identity)
      #   response = request( :delete, "/#{identity}#{MEMBERS_URL}")
      #   return_any_errors(response)
      #   OpenStruct.new(success: true, details: "Certificate successfully revoked")
      # end
      private 

      def asset(asset_data) 
        verify_asset(asset_data)
      end

      def file(file_data) 
        verify_file(file_data)
      end

      def verify_asset(asset)
        ECMBlockchain::AssetModel.verify(asset) 
      end

      def verify_file(file)
        ECMBlockchain::DataFile.verify(file) 
      end

      def verify_batch_assets(arr)
        arr.find_all { |asset| verify_asset(asset) }  
      end
    end
  end
end
