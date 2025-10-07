defmodule B58Test do
  use ExUnit.Case, async: true

  doctest B58
  import B58

  # ============================================================================
  # Defaults
  # ============================================================================
  test "encode58/1 Base58 encodes strings according to the bitcoin alphabet" do
    assert B58.encode58("hello") == "Cn8eVZg"
    assert B58.encode58("hello world") == "StV1DL6CwTryKyV"
    assert B58.encode58("Hello World") == "JxF12TrwUP45BMd"
    assert B58.encode58(<<>>) == <<>>
  end

  test "encode58/1 Base58 encodes sha-256 strings according to the bitcoin alphabet" do
    # From https://github.com/multiformats/multihash
    assert "12209CBC07C3F991725836A3AA2A581CA2029198AA420B9D99BC0E131D9F3E2CBE47"
           |> Base.decode16!()
           |> B58.encode58() == "QmYtUc4iTCbbfVSDNKvtQqrfyezPPnFvE33wFmutw9PBBk"
  end

  test "encode58/1 handles Base58 encoding leading zeroes using the bitcoin alphabet" do
    assert B58.encode58(<<0>>) == "1"
    assert B58.encode58(<<0, 0, 0, "hello world">>) == "111StV1DL6CwTryKyV"
    assert B58.encode58(<<0, 0, 0>>) == "111"
  end

  test "decode58!/1 decodes Base58 encoded binaries using the bitcoin alphabet" do
    assert B58.decode58!("Cn8eVZg") == "hello"
    assert B58.decode58!("StV1DL6CwTryKyV") == "hello world"
    assert B58.decode58!("JxF12TrwUP45BMd") == "Hello World"
    assert B58.decode58!(<<>>) == <<>>
  end

  test "decode58!/1 handles Base58 encoded with leading zeroes using the bitcoin alphabet" do
    assert B58.decode58!("1") == <<0>>
    assert B58.decode58!("111StV1DL6CwTryKyV") == <<0, 0, 0, "hello world">>
    assert B58.decode58!("111") == <<0, 0, 0>>
  end

  test "decode58!/1 Base58 decodes sha-256 strings using the bitcoin alphabet" do
    # From https://github.com/multiformats/multihash
    assert "QmYtUc4iTCbbfVSDNKvtQqrfyezPPnFvE33wFmutw9PBBk"
           |> B58.decode58!()
           |> Base.encode16() == "12209CBC07C3F991725836A3AA2A581CA2029198AA420B9D99BC0E131D9F3E2CBE47"
  end

  test "decode58!/1 Base58 handles invalid binaries when using the bitcoin alphabet" do
    #invalid character
    assert_raise ArgumentError, fn ->
      B58.decode58!("~")
    end
    #invalid leading character
    assert_raise ArgumentError, fn ->
      B58.decode58!("~Cn8eVZg")
    end
    #invalid trailing character
    assert_raise ArgumentError, fn ->
      B58.decode58!("Cn8eVZg^")
    end
    #invalid character mid string
    assert_raise ArgumentError, fn ->
      B58.decode58!("Cn8%eVZg")
    end
    #invalid character excluded from alphabet due to clarity
    assert_raise ArgumentError, fn ->
      B58.decode58!("OCn8eVZg")
    end
    #base16 encoded string
    assert_raise ArgumentError, fn ->
      "12209CBC07C3F991725836A3AA2A581CA2029198AA420B9D99BC0E131D9F3E2CBE47"
      |> B58.decode58!()
    end
  end

  test "decode58/1 Base58 handles invalid binaries when using the bitcoin alphabet" do
    #invalid character
    {:error, _} = B58.decode58("~")
    #invalid leading character
    {:error, _} = B58.decode58("~Cn8eVZg")
    #invalid trailing character
    {:error, _} = B58.decode58("Cn8eVZg^")
    #invalid character mid string
    {:error, _} = B58.decode58("Cn8%eVZg")
    #invalid character excluded from alphabet due to clarity
    {:error, _} = B58.decode58("OCn8eVZg")
    #base16 encoded string
    {:error, _} = "12209CBC07C3F991725836A3AA2A581CA2029198AA420B9D99BC0E131D9F3E2CBE47"
                  |> B58.decode58()
  end

  # ============================================================================
  # Bitcoin
  # ============================================================================
  test "encode58/2 Base58 encodes strings according to the bitcoin alphabet" do
    assert B58.encode58("hello", alphabet: :btc) == "Cn8eVZg"
    assert B58.encode58("hello world", alphabet: :btc) == "StV1DL6CwTryKyV"
    assert B58.encode58("Hello World") == "JxF12TrwUP45BMd"
    assert B58.encode58(<<>>, alphabet: :btc) == <<>>
  end

  test "encode58/2 Base58 encodes sha-256 strings according to the bitcoin alphabet" do
    # From https://github.com/multiformats/multihash
    assert "12209CBC07C3F991725836A3AA2A581CA2029198AA420B9D99BC0E131D9F3E2CBE47"
           |> Base.decode16!()
           |> B58.encode58(alphabet: :btc) == "QmYtUc4iTCbbfVSDNKvtQqrfyezPPnFvE33wFmutw9PBBk"
  end

  test "encode58/2 handles encodes leading zeroes for the bitcoin alphabet" do
    assert B58.encode58(<<0>>, alphabet: :btc) == "1"
    assert B58.encode58(<<0, 0, 0, "hello world">>, alphabet: :btc) == "111StV1DL6CwTryKyV"
    assert B58.encode58(<<0, 0, 0>>, alphabet: :btc) == "111"
  end

  test "decode58!/2 decodes Base58 encoded binaries using the bitcoin alphabet" do
    assert B58.decode58!("Cn8eVZg", alphabet: :btc) == "hello"
    assert B58.decode58!("StV1DL6CwTryKyV", alphabet: :btc) == "hello world"
    assert B58.decode58!("JxF12TrwUP45BMd", alphabet: :btc) == "Hello World"
    assert B58.decode58!(<<>>, alphabet: :btc) == <<>>
  end

  test "decode58!/2 handles Base58 encoded with leading zeroes using the bitcoin alphabet" do
    assert B58.decode58!("1", alphabet: :btc) == <<0>>
    assert B58.decode58!("111StV1DL6CwTryKyV", alphabet: :btc) == <<0, 0, 0, "hello world">>
    assert B58.decode58!("111", alphabet: :btc) == <<0, 0, 0>>
  end

  test "decode58!/2 Base58 decodes sha-256 strings using the bitcoin alphabet" do
    # From https://github.com/multiformats/multihash
    assert "QmYtUc4iTCbbfVSDNKvtQqrfyezPPnFvE33wFmutw9PBBk"
           |> B58.decode58!(alphabet: :btc)
           |> Base.encode16() == "12209CBC07C3F991725836A3AA2A581CA2029198AA420B9D99BC0E131D9F3E2CBE47"
  end

  test "decode58!/2 Base58 handles invalid binaries when using the bitcoin alphabet" do
    #invalid character
    assert_raise ArgumentError, fn ->
      B58.decode58!("~", alphabet: :btc)
    end
    #invalid leading character
    assert_raise ArgumentError, fn ->
      B58.decode58!("~Cn8eVZg", alphabet: :btc)
    end
    #invalid trailing character
    assert_raise ArgumentError, fn ->
      B58.decode58!("Cn8eVZg^", alphabet: :btc)
    end
    #invalid character mid string
    assert_raise ArgumentError, fn ->
      B58.decode58!("Cn8%eVZg", alphabet: :btc)
    end
    #invalid character excluded from alphabet due to clarity
    assert_raise ArgumentError, fn ->
      B58.decode58!("OCn8eVZg", alphabet: :btc)
    end
    #base16 encoded string
    assert_raise ArgumentError, fn ->
      "12209CBC07C3F991725836A3AA2A581CA2029198AA420B9D99BC0E131D9F3E2CBE47"
      |> B58.decode58!(alphabet: :btc)
    end
  end

  test "decode58/2 Base58 handles invalid binaries when using the bitcoin alphabet" do
    #invalid character
    {:error, _} = B58.decode58("~", alphabet: :btc)
    #invalid leading character
    {:error, _} = B58.decode58("~Cn8eVZg", alphabet: :btc)
    #invalid trailing character
    {:error, _} = B58.decode58("Cn8eVZg^", alphabet: :btc)
    #invalid character mid string
    {:error, _} = B58.decode58("Cn8%eVZg", alphabet: :btc)
    #invalid character excluded from alphabet due to clarity
    {:error, _} = B58.decode58("OCn8eVZg", alphabet: :btc)
    #base16 encoded string
    {:error, _} = "12209CBC07C3F991725836A3AA2A581CA2029198AA420B9D99BC0E131D9F3E2CBE47"
                  |> B58.decode58(alphabet: :btc)
  end


  test "alphabets/0 returns the IDs of all the known current alphabets" do
    assert alphabets() == [:btc]
  end

end
