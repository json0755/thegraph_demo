import {
  assert,
  describe,
  test,
  clearStore,
  beforeAll,
  afterAll
} from "matchstick-as/assembly/index"
import { Bytes, Address, BigInt } from "@graphprotocol/graph-ts"
import { Listed } from "../generated/schema"
import { Listed as ListedEvent } from "../generated/NFTMarket/NFTMarket"
import { handleListed } from "../src/nft-market"
import { createListedEvent } from "./nft-market-utils"

// Tests structure (matchstick-as >=0.5.0)
// https://thegraph.com/docs/en/subgraphs/developing/creating/unit-testing-framework/#tests-structure

describe("Describe entity assertions", () => {
  beforeAll(() => {
    let listingId = Bytes.fromI32(1234567890)
    let nft = Address.fromString("0x0000000000000000000000000000000000000001")
    let tokenId = BigInt.fromI32(234)
    let tokenURL = "Example string value"
    let seller = Address.fromString(
      "0x0000000000000000000000000000000000000001"
    )
    let payToken = Address.fromString(
      "0x0000000000000000000000000000000000000001"
    )
    let price = BigInt.fromI32(234)
    let deadline = BigInt.fromI32(234)
    let newListedEvent = createListedEvent(
      listingId,
      nft,
      tokenId,
      tokenURL,
      seller,
      payToken,
      price,
      deadline
    )
    handleListed(newListedEvent)
  })

  afterAll(() => {
    clearStore()
  })

  // For more test scenarios, see:
  // https://thegraph.com/docs/en/subgraphs/developing/creating/unit-testing-framework/#write-a-unit-test

  test("Listed created and stored", () => {
    assert.entityCount("Listed", 1)

    // 0xa16081f360e3847006db660bae1c6d1b2e17ec2a is the default address used in newMockEvent() function
    assert.fieldEquals(
      "Listed",
      "0xa16081f360e3847006db660bae1c6d1b2e17ec2a-1",
      "listingId",
      "1234567890"
    )
    assert.fieldEquals(
      "Listed",
      "0xa16081f360e3847006db660bae1c6d1b2e17ec2a-1",
      "nft",
      "0x0000000000000000000000000000000000000001"
    )
    assert.fieldEquals(
      "Listed",
      "0xa16081f360e3847006db660bae1c6d1b2e17ec2a-1",
      "tokenId",
      "234"
    )
    assert.fieldEquals(
      "Listed",
      "0xa16081f360e3847006db660bae1c6d1b2e17ec2a-1",
      "tokenURL",
      "Example string value"
    )
    assert.fieldEquals(
      "Listed",
      "0xa16081f360e3847006db660bae1c6d1b2e17ec2a-1",
      "seller",
      "0x0000000000000000000000000000000000000001"
    )
    assert.fieldEquals(
      "Listed",
      "0xa16081f360e3847006db660bae1c6d1b2e17ec2a-1",
      "payToken",
      "0x0000000000000000000000000000000000000001"
    )
    assert.fieldEquals(
      "Listed",
      "0xa16081f360e3847006db660bae1c6d1b2e17ec2a-1",
      "price",
      "234"
    )
    assert.fieldEquals(
      "Listed",
      "0xa16081f360e3847006db660bae1c6d1b2e17ec2a-1",
      "deadline",
      "234"
    )

    // More assert options:
    // https://thegraph.com/docs/en/subgraphs/developing/creating/unit-testing-framework/#asserts
  })
})
