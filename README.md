# Origin

This is a fork of the [b58](https://github.com/nocursor/b58) `Elixir` library:

- `bitcoin` alphabet and no `Base58Check` functionality. 
- other alphabets can still be easily added, if needed
- improved performance 


# Base Fifty Eight

Base Fifty Eight (B58) is an Elixir library for transparently encoding and decoding Base58 and Base58 binaries.

The following alphabets are fully supported for standard and checked encoding and decoding:

* BTC

## Features

* Base58 a encode/decode for all supported alphabets
    * BTC 

* Proper handling for encoding and decoding leading zeroes
    * Data is not lost or corrupted
    * No strange behaviors or surprises when adding new alphabets    
* Binary in, Binary out clean interface
* Transparent encoding and decoding for all alphabets and types of encoding
    * You will always be able to reverse encoding with decoding, including zero bytes
* Test coverage
* Consistent functional interface that easily supports piping
* Consistent design with Elixir core `Base` module

Additionally, the following miscellaneous design-related features are present:

* No external dependencies
* Compile-time generated matching and optimizations for speed
* Attention to binary optimization
* Easy to add new alphabets with a single compile-time update
* Designed for additional encoding/decoding options should feature requests or needs arise
* Pragmatic attention to ease-of-use
    * Rather than having a combinatorial explosion for the number of alphabets, all alphabets share the same functional interface
    * Adding new alphabets does not place burden on programmers
    * Performance still maintained without resorting to bad decisions that impact encoding and decoding

## Usage

Base58 Encode a Binary (default bitcoin/IPFS alphabet):

```elixir
B58.encode58("Happy trees happily encode")
"3DYrnueGqPGpJ2tCbbkATC71LBK1kRGm9g9z"

# default for all alphabet options is always bitcoin, but we can specify it too
B58.encode58("Happy trees happily encode", alphabet: :btc)
"3DYrnueGqPGpJ2tCbbkATC71LBK1kRGm9g9z"
```


Base58 Decode our original Base58 binary encoded with bitcoin:

```elixir
B58.decode58!("3DYrnueGqPGpJ2tCbbkATC71LBK1kRGm9g9z")
"Happy trees happily encode"
```

Base58 Decode our original Base58 binary encoded with bitcoin, but with error handling:

```elixir
B58.decode58("3DYrnueGqPGpJ2tCbbkATC71LBK1kRGm9g9z")
{:ok, "Happy trees happily encode"}

# fails if the encoded string is invalid in some way
# lets add a 0 at the end to break it since it is not part of the bitcoin alphabet
B58.decode58("3DYrnueGqPGpJ2tCbbkATC71LBK1kRGm9g9z0", alphabet: :btc)           
{:error, "non-alphabet digit found: \"0\" (byte 48)"}
```

Finally, suppose you have decoded some data and are wondering why it doesn't look your friendly internet example. 
The problem is often format related, for example perhaps the final answer was in hex. We always keep things in plain Elixir binaries:

```elixir
# Given some address like this, we get this.
B58.decode58!("16UjcYNBG9GTK4uq2f7yYEbuifqCzoLMGS")
<<0, 60, 23, 110, 101, 155, 234, 15, 41, 163, 233, 191, 120, 128, 193, 18, 177,
  179, 27, 77, 200, 38, 38, 129, 135>>

# That doesn't look like what uncle crypto told me I should get. Why?
B58.decode58!("16UjcYNBG9GTK4uq2f7yYEbuifqCzoLMGS") |> Base.encode16(case: :lower)
# Much better
"003c176e659bea0f29a3e9bf7880c112b1b31b4dc826268187"
```

Please pay attention to the following at all times to avoid mistakes and self-induced pain:

* Know your source data encoding. This is usually UTF-8, Latin-1, Base2, Base16, Base32, or Base64 these days
* Convert your source data to a universal input format, using the Elixir `Base` module and `decode` functions to decode it typically.
* Use the correct alphabet for encoding and decoding. You cannot encode in one alphabet and decode in another properly.
* Know your intended destination format when checking your results. If your result is another format, again typically use the Elixir `Base` module and `encode` functions to encode it.
* Pay attention to your source format when using integers. You will lose leading zeroes if you rely on anything that tries to convert to the smallest representation, such as `:binary.encode_unsigned/2`
* Decide up front whether you will pass version or unversioned data. Use the `version` prefixed functions for dealing with cases where you want things to include a version by default.

See the [API]([https://hexdocs.pm/basefiftyeight/B58.html)) docs for more examples.

## Goals

* Use best practices handling binaries and large numbers
* Avoid extra memory allocations and overhead when possible and within reason
* Consistent performance behavior for long and short binaries
* Avoid external dependencies
* Keep API as consistent as possible with existing Elixir core `Base` module
* Minimize runtime pattern-matching overhead for encoding and decoding, especially with different alphabets
    * Avoid making code overly generic at the expense of runtime performance, instead look to compile-time solutions
* Ensure adding new alphabets is reasonably painless
* Create functions with documentation
    * Avoid generating functions that can't easily be documented without compile-time annoyances such as extra loops for macro fragments to please the doc gods
* Be pragmatic
    * Accept some sugar trade-offs where benchmarking shows negligible performance impacts    
