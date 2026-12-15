local clock = os.clock
local LuaLRU = require("Global/Common/LuaLRU")
local testResults = {}
local testCount = 0
local passedCount = 0

local function assertEqual(actual, expected, message)
  testCount = testCount + 1
  if actual == expected then
    passedCount = passedCount + 1
    testResults[testCount] = {
      success = true,
      message = message or string.format("Assert Equal: %s == %s", tostring(actual), tostring(expected))
    }
    _SP.Logger.Log(string.format("\226\156\133 Test #%d passed: %s", testCount, message or string.format("%s == %s", tostring(actual), tostring(expected))))
    return true
  else
    testResults[testCount] = {
      success = false,
      message = message or string.format("Assert Equal Failed: %s ~= %s", tostring(actual), tostring(expected))
    }
    _SP.Logger.LogError(string.format("\226\157\140 Test #%d failed: %s", testCount, message or string.format("%s ~= %s", tostring(actual), tostring(expected))))
    return false
  end
end

local function assertTrue(condition, message)
  testCount = testCount + 1
  if condition then
    passedCount = passedCount + 1
    testResults[testCount] = {
      success = true,
      message = message or "Assert True passed"
    }
    _SP.Logger.Log(string.format("\226\156\133 Test #%d passed: %s", testCount, message or "Condition is true"))
    return true
  else
    testResults[testCount] = {
      success = false,
      message = message or "Assert True failed"
    }
    _SP.Logger.LogError(string.format("\226\157\140 Test #%d failed: %s", testCount, message or "Condition is false"))
    return false
  end
end

local function assertFalse(condition, message)
  testCount = testCount + 1
  if not condition then
    passedCount = passedCount + 1
    testResults[testCount] = {
      success = true,
      message = message or "Assert False passed"
    }
    _SP.Logger.Log(string.format("\226\156\133 Test #%d passed: %s", testCount, message or "Condition is false"))
    return true
  else
    testResults[testCount] = {
      success = false,
      message = message or "Assert False failed"
    }
    _SP.Logger.LogError(string.format("\226\157\140 Test #%d failed: %s", testCount, message or "Condition is true"))
    return false
  end
end

local function assertNil(value, message)
  testCount = testCount + 1
  if nil == value then
    passedCount = passedCount + 1
    testResults[testCount] = {
      success = true,
      message = message or "Assert Nil passed"
    }
    _SP.Logger.Log(string.format("\226\156\133 Test #%d passed: %s", testCount, message or "Value is nil"))
    return true
  else
    testResults[testCount] = {
      success = false,
      message = message or string.format("Assert Nil failed: %s is not nil", tostring(value))
    }
    _SP.Logger.LogError(string.format("\226\157\140 Test #%d failed: %s", testCount, message or string.format("%s is not nil", tostring(value))))
    return false
  end
end

local function getLen(t)
  if nil == t then
    return 0
  end
  local count = 0
  for _ in pairs(t) do
    count = count + 1
  end
  return count
end

local function test(label, func)
  _SP.Logger.LogWithGFrameNumber(string.format("=== Starting Test Group: %s ===", label))
  local t1 = clock()
  func()
  local t2 = clock()
  _SP.Logger.LogWithGFrameNumber(string.format("=== Test Group '%s' completed in %.6f seconds ===", label, t2 - t1))
end

local function runAllTests()
  _SP.Logger.Log("======================================================")
  _SP.Logger.Log("                LuaLRU Unit Tests                    ")
  _SP.Logger.Log("======================================================")
  test("Initialization and Basic Properties", function()
    local lru1 = LuaLRU.New()
    assertTrue(100 == lru1:GetCapacity(), "Default capacity should be 100")
    assertTrue(0 == lru1:Count(), "New LRU should be empty")
    local lru2 = LuaLRU.New(5)
    assertTrue(5 == lru2:GetCapacity(), "Custom capacity should be 5")
    assertTrue(0 == lru2:Count(), "New LRU with custom capacity should be empty")
    local lru3 = LuaLRU.new(3)
    assertTrue(3 == lru3:GetCapacity(), "Custom capacity using lowercase new should be 3")
  end)
  test("Get and Set Methods", function()
    local lru = LuaLRU.New(5)
    local removedKey, removedValue = lru:Set("key1", "value1")
    assertNil(removedKey, "Should not remove anything when not full")
    assertNil(removedValue, "Should not remove anything when not full")
    assertTrue(1 == lru:Count(), "Count should be 1 after adding one item")
    local value = lru:Get("key1")
    assertEqual(value, "value1", "Get should return the correct value")
    value = lru:Get("nonexistent")
    assertNil(value, "Get should return nil for nonexistent key")
    lru:Set("key1", "updated_value1")
    value = lru:Get("key1")
    assertEqual(value, "updated_value1", "Set should update existing value")
    assertTrue(1 == lru:Count(), "Count should remain 1 after updating")
  end)
  test("Contains Method", function()
    local lru = LuaLRU.New(5)
    lru:Set("key1", "value1")
    assertTrue(lru:Contains("key1"), "Contains should return true for existing key")
    assertFalse(lru:Contains("nonexistent"), "Contains should return false for nonexistent key")
  end)
  test("Remove Method", function()
    local lru = LuaLRU.New(5)
    lru:Set("key1", "value1")
    lru:Set("key2", "value2")
    local removedValue = lru:Remove("key1")
    assertEqual(removedValue, "value1", "Remove should return the removed value")
    assertTrue(1 == lru:Count(), "Count should be 1 after removing one item")
    assertFalse(lru:Contains("key1"), "Key should be removed")
    removedValue = lru:Remove("nonexistent")
    assertNil(removedValue, "Remove should return nil for nonexistent key")
    assertTrue(1 == lru:Count(), "Count should remain 1 after trying to remove nonexistent key")
  end)
  test("Clear Method", function()
    local lru = LuaLRU.New(5)
    lru:Set("key1", "value1")
    lru:Set("key2", "value2")
    lru:Clear()
    assertTrue(0 == lru:Count(), "Count should be 0 after Clear")
    assertFalse(lru:Contains("key1"), "Key1 should be removed after Clear")
    assertFalse(lru:Contains("key2"), "Key2 should be removed after Clear")
  end)
  test("LRU Behavior", function()
    local lru = LuaLRU.New(3)
    lru:Set("key1", "value1")
    lru:Set("key2", "value2")
    lru:Set("key3", "value3")
    lru:Get("key1")
    local removedKey, removedValue = lru:Set("key4", "value4")
    assertEqual(removedKey, "key2", "Should remove key2 (least recently used)")
    assertEqual(removedValue, "value2", "Should return value2")
    assertTrue(lru:Contains("key1"), "key1 should still exist")
    assertFalse(lru:Contains("key2"), "key2 should be removed")
    assertTrue(lru:Contains("key3"), "key3 should still exist")
    assertTrue(lru:Contains("key4"), "key4 should be added")
  end)
  test("SetCapacity Method", function()
    local lru = LuaLRU.New(5)
    lru:Set("key1", "value1")
    lru:Set("key2", "value2")
    lru:Set("key3", "value3")
    lru:Set("key4", "value4")
    lru:Set("key5", "value5")
    lru:SetCapacity(3)
    assertTrue(3 == lru:GetCapacity(), "Capacity should be updated to 3")
    assertTrue(3 == lru:Count(), "Count should be 3 after reducing capacity")
    lru:SetCapacity(0)
    assertTrue(3 == lru:GetCapacity(), "Capacity should remain 3 when setting invalid capacity")
    lru:SetCapacity(10)
    assertTrue(10 == lru:GetCapacity(), "Capacity should be updated to 10")
    assertTrue(3 == lru:Count(), "Count should remain 3 after increasing capacity")
  end)
  test("ForEach Method", function()
    local lru = LuaLRU.New(5)
    lru:Set("key1", "value1")
    lru:Set("key2", "value2")
    lru:Set("key3", "value3")
    local items = {}
    lru:ForEach(function(key, value)
      items[key] = value
    end)
    assertTrue(items.key1 == "value1", "ForEach should iterate key1")
    assertTrue(items.key2 == "value2", "ForEach should iterate key2")
    assertTrue(items.key3 == "value3", "ForEach should iterate key3")
    assertTrue(3 == getLen(items), "ForEach should iterate all 3 items")
    local emptyLru = LuaLRU.New(5)
    local emptyCount = 0
    emptyLru:ForEach(function(key, value)
      emptyCount = emptyCount + 1
    end)
    assertTrue(0 == emptyCount, "ForEach on empty LRU should not iterate any items")
    emptyLru:ForEach(nil)
  end)
  test("ToString Method", function()
    local lru = LuaLRU.New(5)
    lru:Set("key1", "value1")
    local str = tostring(lru)
    assertTrue(type(str) == "string", "ToString should return a string")
    assertTrue(string.find(str, "LRU%[1/5%]") ~= nil, "ToString should include count and capacity")
    assertTrue(nil ~= string.find(str, "key1 = value1"), "ToString should include key-value pairs")
  end)
  test("Complex Key-Value Types", function()
    local lru = LuaLRU.New(5)
    lru:Set(123, "number_key")
    assertTrue(lru:Contains(123), "Should support number keys")
    assertEqual(lru:Get(123), "number_key", "Should get value with number key")
    local tableKey = {name = "test"}
    lru:Set(tableKey, "table_value")
    assertTrue(lru:Contains(tableKey), "Should support table keys")
    assertEqual(lru:Get(tableKey), "table_value", "Should get value with table key")
    local tableValue = {
      data = "complex_data"
    }
    lru:Set("complex_value", tableValue)
    assertEqual(lru:Get("complex_value"), tableValue, "Should store and retrieve table values")
  end)
  test("Performance Test", function()
    local lru = LuaLRU.New(1000)
    local N = 10000
    local t1 = clock()
    for i = 1, N do
      lru:Set(i, "value" .. i)
    end
    local t2 = clock()
    _SP.Logger.Log(string.format("Set %d items in %.6f seconds", N, t2 - t1))
    local t3 = clock()
    for i = 1, N do
      lru:Get(i)
    end
    local t4 = clock()
    _SP.Logger.Log(string.format("Get %d items in %.6f seconds", N, t4 - t3))
  end)
  _SP.Logger.Log("======================================================")
  _SP.Logger.Log(string.format("                    Test Summary                      "))
  _SP.Logger.Log("======================================================")
  _SP.Logger.Log(string.format("Total Tests: %d", testCount))
  _SP.Logger.Log(string.format("Passed Tests: %d", passedCount))
  _SP.Logger.Log(string.format("Failed Tests: %d", testCount - passedCount))
  if testCount - passedCount > 0 then
    _SP.Logger.Log([[

Failed Tests Details:]])
    for i, result in ipairs(testResults) do
      if not result.success then
        _SP.Logger.LogError(string.format("%d: %s", i, result.message))
      end
    end
  else
    _SP.Logger.Log("\240\159\142\137 All tests passed!")
  end
  _SP.Logger.Log("======================================================")
  return passedCount == testCount
end

local success = runAllTests()
return success
