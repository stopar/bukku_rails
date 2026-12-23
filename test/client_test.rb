require 'test_helper'

class ClientTest < Minitest::Test
  def setup
    @client = Client.new(domain: 'test', token: 'abc123')
  end

  def test_domain
    assert_equal 'test', @client.domain
  end

  def test_token
    assert_equal 'abc123', @client.token
  end

  def test_authorization_header
    stub_request(:get, 'https://rekon.org/').with(headers: {
                                                    'Authorization' => 'Bearer abc123',
                                                    'Company-Subdomain' => 'test',
                                                    'Accept' => 'application/json'
                                                  })
    @client.send(:get, '/')
  end

  def test_get
    stub_request(:get, 'https://rekon.org/').with(headers: {
                                                    'Authorization' => 'Bearer abc123',
                                                    'Company-Subdomain' => 'test',
                                                    'Accept' => 'application/json'
                                                  })
    @client.send(:get, '/')
  end

  def test_get_with_query_params
    stub_request(:get, 'https://rekon.org/?foo=bar').with(headers: {
                                                            'Authorization' => 'Bearer abc123',
                                                            'Company-Subdomain' => 'test',
                                                            'Accept' => 'application/json'
                                                          })
    @client.send(:get, '/', query: { foo: :bar })
  end

  def test_post
    stub_request(:post, 'https://rekon.org/comment').with(
      headers: {
        'Authorization' => 'Bearer abc123',
        'Company-Subdomain' => 'test',
        'Accept' => 'application/json'
      },
      body: '{"foo":{"bar":"baz"}}'
    )
    @client.send(:post, '/comment', body: { foo: { bar: :baz } })
  end

  def test_500
    stub_request(:get, 'https://rekon.org/').with(headers: {
                                                    'Authorization' => 'Bearer abc123',
                                                    'Company-Subdomain' => 'test',
                                                    'Accept' => 'application/json'
                                                  }).to_return(status: 500)

    assert_raises Client::Error do
      @client.send(:get, '/')
    end
  end

  StoreContext = Struct.new(:error)

  def test_verify_mode_is_verify_peer
    http = @client.send(:build_http, URI('https://rekon.org/'))
    assert_equal OpenSSL::SSL::VERIFY_PEER, http.verify_mode
  end

  def test_valid_certificate_is_accepted
    http = @client.send(:build_http, URI('https://rekon.org/'))
    assert http.verify_callback.call(true, StoreContext.new(OpenSSL::X509::V_OK))
  end

  def test_missing_crl_is_accepted
    http = @client.send(:build_http, URI('https://rekon.org/'))
    assert http.verify_callback.call(false, StoreContext.new(OpenSSL::X509::V_ERR_UNABLE_TO_GET_CRL))
  end

  def test_self_signed_certificate_is_refused
    http = @client.send(:build_http, URI('https://rekon.org/'))
    refute http.verify_callback.call(false, StoreContext.new(OpenSSL::X509::V_ERR_DEPTH_ZERO_SELF_SIGNED_CERT))
  end
end
