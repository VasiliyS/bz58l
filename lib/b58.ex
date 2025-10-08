defmodule B58 do
  @moduledoc """
  This module provides Base58 data encoding and decoding functions.

  The following alphabets are supported for encoding and decoding, for both Base58:

    * `Bitcoin`

    Note that `IPFS` uses the same alphabet as Bitcoin. Since this alphabet appeared in Bitcoin first, it will be referred to hereafter as Bitcoin, though it can be used for encoding and decoding data from IPFS without issue.

  ## Overview

  Base58 is a Base58 library that tries to make pragmatic compromises, while maintaining best practices with regard to Elixir and BEAM performance. It has no external dependencies and supports adding additional values with a simple update of an internal map.

  Additionally, B58 encodes and decodes data in a consistent manner - plain binary in, plain binary out. No additional steps, clever hacks, or assumptions are made with regard to input and output. Furthermore, the library is relatively consistent with the approach taken in the Elixir core `Base` library.

  In cases where exceptions may be more common, `!` suffixed functions are provided, ex: `base58_decode` vs `base58_decode!`.

  Ensure the Erlang "crypto" module is installed. There are some OS distributions that do not include this.

  ## Why Base58 Encoding

  The most compelling reason to use Base58 is if you are using or interfacing any technology that already uses it. This includes various crypto-currencies such as Bitcoin, Blockchain-based experiments, various distributed systems, IPFS, Flickr URLs, and many more.

  Generally, you can also decide to use Base58 if you want an unambiguous encoding that is less prone to errors when read by a human. Moreover, you can use Base58Check when you need to checksum and/or version your data.

  Taken from the original Bitcoin source code:

  ```
  Why base-58 instead of standard base-64 encoding?
    - Don't want 0OIl characters that look the same in some fonts and could be used to create visually identical looking account numbers.
    - A string with non-alphanumeric characters is not as easily accepted as an account number.
    - E-mail usually won't line-break if there's no punctuation to break at.
    - Double-clicking selects the whole number as one word if it's all alphanumeric.
  ```

  ## Why Not Base58

  Base58 are suitable and desirable for many reasons ranging from protection from character ambiguity to checksums to real-world software usage. Nevertheless, there are several considerations you should evaluate before selecting Base58 or Base58Check.

  Among the reasons not to use Base58 include:

    * Speed
      * Usage of `div` and `mod`. Both these operations are slow, especially in Elixir. Many other encodings are not performance limited by these operations and thus faster.
      * It may be possible to gain more speed using a technique where div and mod (divmod) together are replaced with a CRC + table approach to avoid the overhead. This is more readily doable in C or C++. It is not clear whether doing this in Elixir has benefits nor if it is worth it in terms of stability and performance doing so via a NIF.
      * Decoding is ~2x times faster than encoding, so it's advisable to decode values first for comparison with computed values (e.g. hash, signature, etc.)
    * Dynamic alphabets
      * Base58 is not as amenable to dynamic alphabets. This library also intentionally ignores this constraint. The main reason is that there are some characters that are counter to the goals of Base58.
      * Losing performance to support a dynamic alphabet is probably not a tradeoff you should be making. Note that dynamic alphabets that follow the guidelines of existing alphabets can be added with a simple compile-time updates of this library.
    * Payload size
      * Some encodings may produce a smaller payload size relative to the source data.
      * You can compress a Base58 payload, but it is not an inherent goal of the algorithm itself.

  ## Selecting an Alphabet

  You should select an alphabet that aligns with your intended use-cases. If in doubt, start with the bitcoin (`:btc`) alphabet.

  If you need to add an alphabet, it is suggested to do so at compile time by updating the `alphabet_meta` map found in the source. It is strongly advised to use an existing alphabet, however.

  ## Base58 Bitcoin Alphabet

      | Value | Encoding | Value | Encoding | Value | Encoding | Value | Encoding |
      |------:|---------:|------:|---------:|------:|---------:|------:|---------:|
      |      0|         1|     17|         J|     34|         b|     51|         t|
      |      1|         2|     18|         K|     35|         c|     52|         u|
      |      2|         3|     19|         L|     36|         d|     53|         v|
      |      3|         4|     20|         M|     37|         e|     54|         w|
      |      4|         5|     21|         N|     38|         f|     55|         x|
      |      5|         6|     22|         P|     39|         g|     56|         y|
      |      6|         7|     23|         Q|     40|         h|     57|         z|
      |      7|         8|     24|         R|     41|         i|       |          |
      |      8|         9|     25|         S|     42|         j|       |          |
      |      9|         A|     26|         T|     43|         k|       |          |
      |     10|         B|     27|         U|     44|         m|       |          |
      |     11|         C|     28|         V|     45|         n|       |          |
      |     12|         D|     29|         W|     46|         o|       |          |
      |     13|         E|     30|         X|     47|         p|       |          |
      |     14|         F|     31|         Y|     48|         q|       |          |
      |     15|         G|     32|         Z|     49|         r|       |          |
      |     16|         H|     33|         a|     50|         s|       |          |

  ## References

    * [Base58](https://en.wikipedia.org/wiki/Base58)
    * [Base58Check](https://en.bitcoin.it/wiki/Base58Check_encoding)
    * [Base58 Flickr](https://www.flickr.com/groups/51035612836@N01/discuss/72157616713786392/)
    * [Elixir Base Module](https://github.com/elixir-lang/elixir/blob/master/lib/elixir/lib/base.ex)
    * [Ripple Github](https://github.com/ripple)
    * [Bitcoin Base58 Implementation](https://github.com/bitcoin/bitcoin/blob/master/src/base58.cpp)
    * [Erlang Crypto Module](http://erlang.org/doc/man/crypto.html)

  """

  # note that each of these alphabets is a charlist, not a binary!
  b58_btc_alphabet = ~c"123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"

  # you can add more alphabets here. alphabets are kept in a specific order here intentionally.
  alphabet_meta = [
    %{alphabet_id: :btc, alphabet: b58_btc_alphabet}
  ]

  @typedoc """
  A Base58 encoded binary.
  """
  @type b58_binary :: binary()

  @typedoc """
  An alphabet ID atom that corresponds to the intended alphabet to be used for encoding or decoding.
  """
  @type alphabet :: :btc

  # A word about errors:
  # ============================================================================
  # We raise usually in this module because we're optimizing for the case of correct values for encoding and decoding.
  # Introducing tuples everywhere adds some GC churn and extra memory when all is well no matter what.
  # Rather than converting {:ok, result} into result or duping code, we simply rescue for now.
  # The other big reason this is done is to be somewhat consistent with the behavior of the Elixir `Base` library.
  # Raising is certainly less desirable than some alternatives, but we follow the core library's approach.
  # If someone has a concern about this or really needs it a different way, it would be easy enough to refactor most of the code here.
  # Stuffing some more code into private functions would help this effort, but I'm less of a fan of this unless necessary.
  # Personally, I do prefer an {:error, reason} approach, especially when atoms can be a reason to pattern match against.,
  # The main case where I feel there is some benefit here is when dealing with checksums errors in Base58Check. In that case I would prefer {:error, :invalid_checksum}.
  # We could manipulate the rescue body to do some of this by raising more specific errors, but I'm not sure there is a demand for this and it introduces yet more code.

  @doc """
  Encodes a binary in Base58 using the bitcoin alphabet

  ## Examples

      iex> B58.encode58("Some chicken is better than no chicken")
      "DLrwGKtrzZkxaLwqpwBBbkgFiEGTYhhzEpjXuj5R2DZPGzbXfeVK"

      iex> B58.encode58("Some chicken is better than no chicken", alphabet: :btc)
      "DLrwGKtrzZkxaLwqpwBBbkgFiEGTYhhzEpjXuj5R2DZPGzbXfeVK"

  """
  @spec encode58(binary()) :: b58_binary()
  def encode58(data) when is_binary(data) do
    do_encode58(data, :btc)
  end

  @doc """
  Encodes a binary in Base58 using a specified alphabet.

  ## Examples


      iex> B58.encode58("Some chicken is better than no chicken", alphabet: :btc)
      "DLrwGKtrzZkxaLwqpwBBbkgFiEGTYhhzEpjXuj5R2DZPGzbXfeVK"

  """
  @spec encode58(binary(), keyword()) :: b58_binary()
  def encode58(data, opts) when is_binary(data) do
    alphabet = Keyword.get(opts, :alphabet, :btc)
    do_encode58(data, alphabet)
  end

  @doc """
  Decodes a Base58 binary.

  An `ArgumentError` exception is raised if the binary contains characters that are invalid for the bitcoin alphabet.

  ## Examples

      iex> B58.decode58!("59QpGHkaSK8tngYpe9h17cseyAEGc")
      "Cheese Platter Please"

  """
  @spec decode58!(b58_binary()) :: b58_binary()
  def decode58!(string) when is_binary(string) do
    do_decode58(string, :btc)
  end

  @doc """
  Decodes a Base58 binary.

  An `ArgumentError` exception is raised if the binary contains characters that are invalid for the given alphabet.

  ## Examples

      iex> B58.decode58!("2zPJuvDvDNbavb7zdUVM9niBSHNTjPni85f8hPLJ119awVLKud3kWU5LsRGiqkzav8wD6MFj2QshN3b8SyTEpkG2pYcSAioeUUDe6wqhigji4vkBVQoBJ9mPLmySgjQyy8FrYu3rd", alphabet: :btc) |> Base.decode16!()
      "0088C2D2FA846282C870A76CADECBE45C4ACD72BB655DA1216"

  """
  @spec decode58!(b58_binary(), keyword()) :: b58_binary()
  def decode58!(string, opts) when is_binary(string) do
    alphabet = Keyword.get(opts, :alphabet, :btc)
    do_decode58(string, alphabet)
  end

  @doc """
  Decodes a Base58 binary.

  An `{:error, reason}` tuple is returned if the binary contains characters that are invalid for the bitcoin alphabet.

  ## Examples

      iex> B58.decode58("59QpGHkaSK8tngYpe9h17cseyAEGc")
      {:ok, "Cheese Platter Please"}

  """
  @spec decode58(b58_binary()) :: {:ok, b58_binary()} | {:error, term()}
  def decode58(string) when is_binary(string) do
    {:ok, decode58!(string)}
  rescue
    e in _ -> {:error, Exception.message(e)}
  end

  @doc """
  Decodes a Base58 binary.

  An `{:error, reason}` tuple is returned if the binary contains characters that are invalid for the given alphabet.

  ## Examples

      iex> B58.decode58("59QpGHkaSK8tngYpe9h17cseyAEGc", alphabet: :btc)
      {:ok, "Cheese Platter Please"}

  """
  @spec decode58(b58_binary(), keyword()) :: {:ok, b58_binary()} | {:error, term()}
  def decode58(string, opts \\ []) when is_binary(string) do
    {:ok, decode58!(string, opts)}
  rescue
    e in _ -> {:error, Exception.message(e)}
  end

  @doc """
  Lists all the alphabets available as identifiers to use with Base58.

  ## Examples

      iex> B58.alphabets()
      [:btc]

  """
  @spec alphabets() :: [alphabet()]
  defmacro alphabets() do
    alphabet_ids =
      Enum.map(unquote(alphabet_meta |> Macro.escape()), fn %{alphabet_id: alphabet_id} ->
        alphabet_id
      end)

    quote do
      unquote(alphabet_ids)
    end
  end

  # ===============================================================================
  # This code here has been adapted from https://github.com/elixir-lang/elixir/blob/v1.18.4/lib/elixir/lib/base.ex.
  # ===============================================================================

  defp bad_character!(c) do
    raise ArgumentError,
          "non-alphabet digit found: #{inspect(<<c>>, binaries: :as_strings)} (byte #{c})"
  end

  # ===============================================================================
  # Encoding
  # ===============================================================================

  to_decode_list = fn alphabet ->
    alphabet =
      alphabet
      |> Enum.with_index()
      |> Enum.sort()

    map = Map.new(alphabet)
    {min, _} = List.first(alphabet)
    {max, _} = List.last(alphabet)
    {min, Enum.map(min..max, &map[&1])}
  end

  for %{alphabet_id: alphabet_id, alphabet: alphabet} <- alphabet_meta do
    encode_body_fun = :"encode58_#{alphabet_id}_body"
    char_fun = :"encode58_#{alphabet_id}_char"
    prefix_encode_fun = :"prefix_#{alphabet_id}_encode"
    zero_enc = hd(alphabet)

    @compile {:inline, [{char_fun, 1}]}
    defp unquote(char_fun)(value) do
      try do
        elem({unquote_splicing(alphabet)}, value)
      rescue
        _ -> bad_character!(value)
      else
        char -> char
      end
    end

    defp do_encode58(<<>>, unquote(alphabet_id)) do
      <<>>
    end

    # we proxy this call first to pattern match *once*, not every iteration when recursively decoding
    # this code could be extracted, but with real benchmarks, emitting the same code seemed to perform a bit better than trying to have an extra call to produce a hot path
    # in the future might be worth a slight refactor + bench to see if this changes as new BEAM and Elixir versions are released
    defp do_encode58(data, unquote(alphabet_id)) do
      data
      |> :binary.decode_unsigned()
      |> unquote(encode_body_fun)([])
      |> unquote(prefix_encode_fun)(data)
      |> :erlang.list_to_binary()
    end

    defp unquote(encode_body_fun)(0, acc) do
      acc
    end

    defp unquote(encode_body_fun)(n, acc) do
      quotient = div(n, 58)
      char = rem(n, 58) |> unquote(char_fun)()
      unquote(encode_body_fun)(quotient, [char | acc])
    end

    defp unquote(prefix_encode_fun)(encoded, <<0, rest::binary>>),
      do: unquote(prefix_encode_fun)([unquote(zero_enc) | encoded], rest)

    defp unquote(prefix_encode_fun)(encoded, _data), do: encoded
  end

  # ===============================================================================
  # Decoding
  # ===============================================================================
  defp do_decode58(<<>>, _alphabet_id) do
    <<>>
  end

  defp do_decode58(string, alphabet_id) do
    decode_body(alphabet_id, string)
  end

  for %{alphabet_id: alphabet_id, alphabet: alphabet} <- alphabet_meta do
    decode_body_fun = :"decode58_#{alphabet_id}_body"
    char_fun = :"decode58_#{alphabet_id}_char"
    decode_prefix_fun = :"decode58_#{alphabet_id}_prefix"
    zero_char = Enum.at(alphabet, 0)
    {min, decoded} = to_decode_list.(alphabet)

    @compile {:inline, [{char_fun, 1}]}
    defp unquote(char_fun)(value) do
      # decode_char(unquote(alphabet), value)
      try do
        elem({unquote_splicing(decoded)}, value - unquote(min))
      rescue
        _ -> bad_character!(value)
      else
        nil -> bad_character!(value)
        char -> char
      end
    end

    defp unquote(decode_body_fun)(<<>>, acc) do
      acc |> :binary.encode_unsigned()
    end

    defp unquote(decode_body_fun)(<<char::8, remaining_chars::bitstring>>, acc) do
      unquote(decode_body_fun)(remaining_chars, acc * 58 + unquote(char_fun)(char))
    end

    defp decode_body(unquote(alphabet_id), string) do
      {remaining_string, leading_zeroes_count} = unquote(decode_prefix_fun)(string, 0)

      body =
        if remaining_string == <<>>,
          do: <<>>,
          else: unquote(decode_body_fun)(remaining_string, 0)

      <<0::size(leading_zeroes_count)-unit(8), body::binary>>
    end

    defp unquote(decode_prefix_fun)(<<unquote(zero_char), rest::binary>>, acc),
      do: unquote(decode_prefix_fun)(rest, acc + 1)

    defp unquote(decode_prefix_fun)(bin, acc), do: {bin, acc}
  end
end
