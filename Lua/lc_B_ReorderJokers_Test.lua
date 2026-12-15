local lc_B_ReorderJokers_Test = {}
local eJoker = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType

function lc_B_ReorderJokers_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
end

function lc_B_ReorderJokers_Test:_MakeGMWithJokers()
  local gm = self.UnitTestSubSystem:CreateGameManager()
  gm.JokerSlots = {}
  local j1 = self.UnitTestSubSystem:CreateJoker(eJoker.GreedJoker)
  local j2 = self.UnitTestSubSystem:CreateJoker(eJoker.LustJoker)
  local j3 = self.UnitTestSubSystem:CreateJoker(eJoker.WrathJoker)
  j1.JokerID = 1001
  j2.JokerID = 1002
  j3.JokerID = 1003
  table.insert(gm.JokerSlots, j1)
  table.insert(gm.JokerSlots, j2)
  table.insert(gm.JokerSlots, j3)
  return gm, j1.JokerID, j2.JokerID, j3.JokerID
end

function lc_B_ReorderJokers_Test:_AssertOrder(testName, gm, expectedIDs)
  local actual = {}
  for i, j in ipairs(gm.JokerSlots) do
    actual[i] = j.JokerID
  end
  self.TotalTests = self.TotalTests + 1
  local ok = #actual == #expectedIDs
  if ok then
    for i = 1, #expectedIDs do
      if actual[i] ~= expectedIDs[i] then
        ok = false
        break
      end
    end
  end
  if self.UnitTestSubSystem:AssertTrue(testName, ok, string.format("expected=[%s] actual=[%s]", table.concat(expectedIDs, ","), table.concat(actual, ","))) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ReorderJokers_Test:Test_LegalPermutation()
  local gm, id1, id2, id3 = self:_MakeGMWithJokers()
  local ok = gm:ReorderJokers({
    id3,
    id1,
    id2
  })
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("ReorderJokers-\229\144\136\230\179\149\231\189\174\230\141\162\232\191\148\229\155\158true", true, ok) then
    self.PassedTests = self.PassedTests + 1
  end
  self:_AssertOrder("ReorderJokers-\229\144\136\230\179\149\231\189\174\230\141\162\233\161\186\229\186\143\231\148\159\230\149\136", gm, {
    id3,
    id1,
    id2
  })
end

function lc_B_ReorderJokers_Test:Test_LengthMismatch()
  local gm, id1, id2, _ = self:_MakeGMWithJokers()
  local ok = gm:ReorderJokers({id1, id2})
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("ReorderJokers-\233\149\191\229\186\166\228\184\141\229\140\185\233\133\141\232\191\148\229\155\158false", false, ok) then
    self.PassedTests = self.PassedTests + 1
  end
  self:_AssertOrder("ReorderJokers-\233\149\191\229\186\166\228\184\141\229\140\185\233\133\141\233\161\186\229\186\143\228\184\141\229\143\152", gm, {
    id1,
    id2,
    gm.JokerSlots[3].JokerID
  })
end

function lc_B_ReorderJokers_Test:Test_UnknownID()
  local gm, id1, id2, _ = self:_MakeGMWithJokers()
  local ok = gm:ReorderJokers({
    id1,
    id2,
    9999
  })
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("ReorderJokers-\230\156\170\231\159\165ID\232\191\148\229\155\158false", false, ok) then
    self.PassedTests = self.PassedTests + 1
  end
  self:_AssertOrder("ReorderJokers-\230\156\170\231\159\165ID\233\161\186\229\186\143\228\184\141\229\143\152", gm, {
    id1,
    id2,
    gm.JokerSlots[3].JokerID
  })
end

function lc_B_ReorderJokers_Test:Test_DuplicateID()
  local gm, id1, id2, _ = self:_MakeGMWithJokers()
  local ok = gm:ReorderJokers({
    id1,
    id2,
    id1
  })
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("ReorderJokers-\233\135\141\229\164\141ID\232\191\148\229\155\158false", false, ok) then
    self.PassedTests = self.PassedTests + 1
  end
  self:_AssertOrder("ReorderJokers-\233\135\141\229\164\141ID\233\161\186\229\186\143\228\184\141\229\143\152", gm, {
    id1,
    id2,
    gm.JokerSlots[3].JokerID
  })
end

function lc_B_ReorderJokers_Test:Test_InvalidType()
  local gm, id1, id2, _ = self:_MakeGMWithJokers()
  local ok = gm:ReorderJokers("not a table")
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("ReorderJokers-\233\157\158table\232\191\148\229\155\158false", false, ok) then
    self.PassedTests = self.PassedTests + 1
  end
  self:_AssertOrder("ReorderJokers-\233\157\158table\233\161\186\229\186\143\228\184\141\229\143\152", gm, {
    id1,
    id2,
    gm.JokerSlots[3].JokerID
  })
  local okNil = gm:ReorderJokers(nil)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("ReorderJokers-nil\232\191\148\229\155\158false", false, okNil) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_ReorderJokers_Test:Test_IdentityPermutation()
  local gm, id1, id2, id3 = self:_MakeGMWithJokers()
  local ok = gm:ReorderJokers({
    id1,
    id2,
    id3
  })
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("ReorderJokers-\231\173\137\228\187\183\231\189\174\230\141\162\232\191\148\229\155\158true", true, ok) then
    self.PassedTests = self.PassedTests + 1
  end
  self:_AssertOrder("ReorderJokers-\231\173\137\228\187\183\231\189\174\230\141\162\233\161\186\229\186\143\228\184\141\229\143\152", gm, {
    id1,
    id2,
    id3
  })
end

function lc_B_ReorderJokers_Test:RunAllTests()
  self.TotalTests = 0
  self.PassedTests = 0
  self:Test_LegalPermutation()
  self:Test_LengthMismatch()
  self:Test_UnknownID()
  self:Test_DuplicateID()
  self:Test_InvalidType()
  self:Test_IdentityPermutation()
  _SP.Logger.LogFormat("[Balatro_Info] [ReorderJokers_Test] %d/%d \233\128\154\232\191\135", self.PassedTests, self.TotalTests)
end

return lc_B_ReorderJokers_Test
