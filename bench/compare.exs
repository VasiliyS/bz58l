

Benchee.run(
  %{ "encode" => fn -> B58.encode58(<<18, 32, 99, 18, 166, 246, 28, 230, 100, 97, 98, 43, 226, 190, 53, 207, 8,
   203, 71, 253, 115, 129, 219, 188, 59, 163, 87, 135, 225, 219, 249, 252, 70,
   182>>) end,
   "encode.Base58" => fn -> Base58.encode(<<18, 32, 99, 18, 166, 246, 28, 230, 100, 97, 98, 43, 226, 190, 53, 207, 8,
   203, 71, 253, 115, 129, 219, 188, 59, 163, 87, 135, 225, 219, 249, 252, 70,
   182>>) end,
    "decode" => fn -> B58.decode58!("QmV1PZt2hypkSPxri62tdeLuZgnPPR8pDTLxs1vxSych6V") end,
    "decode.Base58" => fn -> Base58.decode("QmV1PZt2hypkSPxri62tdeLuZgnPPR8pDTLxs1vxSych6V") end,
  },
  time: 10,
  memory_time: 2,
  reduction_time: 2
)
