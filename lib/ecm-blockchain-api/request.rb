require 'httparty'

module ECMBlockchain
  module Request
    def self.extended(base)
      base.include HTTParty
    end
    
    HTTP_VERBS = %i(post get delete patch)

    def request(method, url, data=nil, extra_headers={})
      ECMBlockchain.has_api_key?
      check_http_verb(method)
      response = api_client_call(method, url, data, extra_headers)
      raise ECMBlockchain::Error.raise_error(response) unless response.success?
      JSON.parse(response.body, symbolize_names: true) if response.body
    end

    private

    def api_client_call(verb, url, data, extra_headers={})
      args = [ verb, ECMBlockchain.base_url + url ]
      headers = {}
      headers[:body] = data.to_json if data
      headers.merge! request_headers(extra_headers)
      args.push(headers)
      self.send *args
    end

    def check_http_verb(verb)
      unless HTTP_VERBS.include?(verb)
        raise BadRequest.new( 
          message: "HTTP Verb needs to be one of the following: #{ HTTP_VERBS }",
          code: 400)
      end
    end

    def request_headers(extra_headers={})
      { :headers => {"Content-Type" => "application/json", "Authorization" => "Bearer #{ECMBlockchain.access_token}"}.merge(extra_headers) }
    end
  end
end
