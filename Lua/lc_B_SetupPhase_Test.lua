local lc_B_SetupPhase_Test = {}
local eSuit = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerSuit
local eHand = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand
local eBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
local eJoker = _SP.DataManager.DataEnumTypeConfig.EBalatroJokerType
local ALLOWED_PHASES = {
  Recognize = true,
  Setup = true,
  BaseScore = true,
  CardModify = true,
  PerCard = true,
  PerHeld = true,
  PerJoker = true,
  AfterScore = true
}

function lc_B_SetupPhase_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
end

function lc_B_SetupPhase_Test:_MakePairCards()
  local us = self.UnitTestSubSystem
  return {
    us:CreateCard(eSuit.Clubs, 7),
    us:CreateCard(eSuit.Hearts, 7),
    us:CreateCard(eSuit.Diamonds, 3),
    us:CreateCard(eSuit.Spades, 4),
    us:CreateCard(eSuit.Clubs, 5)
  }
end

function lc_B_SetupPhase_Test:Test_Setup01_SpaceJoker_UpgradeThisHand()
  local us = self.UnitTestSubSystem
  local space = us:CreateJoker(eJoker.Space)
  if not space then
    return
  end
  space.Params[1] = 10000
  local cards = self:_MakePairCards()
  local score, _, _, steps = us:Calculate(cards, {space}, us:DefaultHandLevels())
  local foundLevelUp = false
  local newLevel = 0
  for _, step in ipairs(steps) do
    if step.Type == "HandLevelUp" then
      foundLevelUp = true
      newLevel = step.NewLevel or 0
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("SETUP-01/A HandLevelUp step \229\173\152\229\156\168", foundLevelUp) then
    self.PassedTests = self.PassedTests + 1
  end
  local baseLevel = 0
  for _, step in ipairs(steps) do
    if step.Type == "HandRecognized" then
      baseLevel = step.HandLevel or 0
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("SETUP-01/B HandRecognized.HandLevel >= 2\239\188\136\229\141\135\231\186\167\229\183\178\231\148\159\230\149\136\228\186\142\230\156\172\230\137\139\239\188\137", baseLevel >= 2) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_SetupPhase_Test:Test_Setup02_SpaceJoker_NoUpgrade()
  local us = self.UnitTestSubSystem
  local space = us:CreateJoker(eJoker.Space)
  if not space then
    return
  end
  space.Params[1] = 0
  local cards = self:_MakePairCards()
  local _, _, _, steps = us:Calculate(cards, {space}, us:DefaultHandLevels())
  local foundLevelUp = false
  for _, step in ipairs(steps) do
    if step.Type == "HandLevelUp" then
      foundLevelUp = true
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("SETUP-02 0% \228\184\141 emit HandLevelUp", not foundLevelUp) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_SetupPhase_Test:Test_Setup03_TheRunner_FirstHitThisHand()
  local us = self.UnitTestSubSystem
  local runner = us:CreateJoker(eJoker.TheRunner)
  if not runner then
    return
  end
  runner.TargetHandType = eHand.Pair
  runner.GrowthChips = 15
  runner.Chips = 0
  local cards = self:_MakePairCards()
  local _, _, _, steps = us:Calculate(cards, {runner}, us:DefaultHandLevels())
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("SETUP-03/A runner.Chips == 15", 15, runner.Chips) then
    self.PassedTests = self.PassedTests + 1
  end
  local foundAccum = false
  for _, step in ipairs(steps) do
    if step.Type == "JokerChipsAccum" then
      foundAccum = true
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("SETUP-03/B JokerChipsAccum step \229\173\152\229\156\168", foundAccum) then
    self.PassedTests = self.PassedTests + 1
  end
  local jokerChipsDelta = 0
  for _, step in ipairs(steps) do
    if step.Type == "JokerChips" then
      jokerChipsDelta = step.ChipsDelta or 0
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("SETUP-03/C JokerChips.ChipsDelta == 15\239\188\136\230\156\172\230\137\139\229\141\179\229\144\131\229\136\176\239\188\137", 15, jokerChipsDelta) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_SetupPhase_Test:Test_Setup04_TheRunner_TwoAccum()
  local us = self.UnitTestSubSystem
  local runner = us:CreateJoker(eJoker.TheRunner)
  if not runner then
    return
  end
  runner.TargetHandType = eHand.Pair
  runner.GrowthChips = 15
  runner.Chips = 0
  us:Calculate(self:_MakePairCards(), {runner}, us:DefaultHandLevels())
  us:Calculate(self:_MakePairCards(), {runner}, us:DefaultHandLevels())
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("SETUP-04 \232\191\158\231\187\173\228\184\164\230\172\161\231\180\175\231\167\175 runner.Chips == 30", 30, runner.Chips) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_SetupPhase_Test:Test_Setup05_SameHand_MoneyOnSecondSame()
  local us = self.UnitTestSubSystem
  local same = us:CreateJoker(eJoker.SameHand)
  if not same then
    return
  end
  same.TargetHandTypes = {
    eHand.Pair
  }
  same.TargetHandType = eHand.Pair
  same.MoneyValue = 3
  same.LastHandType = 0
  us:Calculate(self:_MakePairCards(), {same}, us:DefaultHandLevels())
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("SETUP-05/A \233\166\150\230\172\161\229\145\189\228\184\173\228\184\141\229\143\145\233\146\177\239\188\136LastHandType=0\239\188\137", eHand.Pair, same.LastHandType) then
    self.PassedTests = self.PassedTests + 1
  end
  local _, _, _, steps = us:Calculate(self:_MakePairCards(), {same}, us:DefaultHandLevels())
  local foundMoney = false
  for _, step in ipairs(steps) do
    if step.Type == "SameHandMoney" then
      foundMoney = true
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("SETUP-05/B \231\172\172\228\186\140\230\137\139\232\191\158\229\135\187\229\143\145\233\146\177 emit SameHandMoney", foundMoney) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_SetupPhase_Test:Test_Setup06_SameHand_BreakChain()
  local us = self.UnitTestSubSystem
  local same = us:CreateJoker(eJoker.SameHand)
  if not same then
    return
  end
  same.TargetHandTypes = {
    eHand.Pair
  }
  same.TargetHandType = eHand.Pair
  same.MoneyValue = 3
  same.LastHandType = 0
  us:Calculate(self:_MakePairCards(), {same}, us:DefaultHandLevels())
  local highCards = {
    us:CreateCard(eSuit.Clubs, 2),
    us:CreateCard(eSuit.Hearts, 5),
    us:CreateCard(eSuit.Diamonds, 8),
    us:CreateCard(eSuit.Spades, 11),
    us:CreateCard(eSuit.Clubs, 13)
  }
  us:Calculate(highCards, {same}, us:DefaultHandLevels())
  local _, _, _, steps = us:Calculate(self:_MakePairCards(), {same}, us:DefaultHandLevels())
  local foundMoney = false
  for _, step in ipairs(steps) do
    if step.Type == "SameHandMoney" then
      foundMoney = true
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("SETUP-06 \228\184\173\230\150\173\229\144\142\228\184\141\229\143\145\233\146\177", not foundMoney) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_SetupPhase_Test:Test_Setup07_VampireInCardModifyPhase()
  local us = self.UnitTestSubSystem
  local vamp = us:CreateJoker(eJoker.Vampire)
  if not vamp then
    return
  end
  local cards = self:_MakePairCards()
  cards[1].BuffType = eBuff.GlassCard
  local _, _, _, steps = us:Calculate(cards, {vamp}, us:DefaultHandLevels())
  local ok = true
  for _, step in ipairs(steps) do
    if (step.Type == "JokerVampireDevourAnim" or step.Type == "JokerVampireGainMult" or step.Type == "JokerVampireDevour") and step.Phase ~= "CardModify" then
      ok = false
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("SETUP-07 Vampire step \229\189\146\229\177\158 CardModify \233\152\182\230\174\181", ok) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_SetupPhase_Test:Test_Setup08_PhaseValueDomain()
  local us = self.UnitTestSubSystem
  local space = us:CreateJoker(eJoker.Space)
  if not space then
    return
  end
  space.Params[1] = 10000
  local runner = us:CreateJoker(eJoker.TheRunner)
  if not runner then
    return
  end
  runner.TargetHandType = eHand.Pair
  runner.GrowthChips = 15
  local cards = self:_MakePairCards()
  local _, _, _, steps = us:Calculate(cards, {space, runner}, us:DefaultHandLevels())
  local badPhase
  for _, step in ipairs(steps) do
    if step.Phase ~= nil and not ALLOWED_PHASES[step.Phase] then
      badPhase = step.Phase
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue(string.format("SETUP-08 \230\137\128\230\156\137 step.Phase \229\156\168\229\144\136\230\179\149\230\158\154\228\184\190\229\134\133\239\188\136\229\188\130\229\184\184\229\128\188=%s\239\188\137", tostring(badPhase)), nil == badPhase) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_SetupPhase_Test:Test_SetupAnim01_SameHandMoney_HasNewMoney()
  local us = self.UnitTestSubSystem
  local same = us:CreateJoker(eJoker.SameHand)
  if not same then
    return
  end
  same.TargetHandTypes = {
    eHand.Pair
  }
  same.TargetHandType = eHand.Pair
  same.MoneyValue = 3
  same.LastHandType = 0
  us:Calculate(self:_MakePairCards(), {same}, us:DefaultHandLevels())
  local _, _, _, steps = us:Calculate(self:_MakePairCards(), {same}, us:DefaultHandLevels())
  local moneyStep
  for _, step in ipairs(steps) do
    if step.Type == "SameHandMoney" then
      moneyStep = step
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("SETUP-ANIM-01/A SameHandMoney step \229\173\152\229\156\168", nil ~= moneyStep) then
    self.PassedTests = self.PassedTests + 1
  end
  if not moneyStep then
    return
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("SETUP-ANIM-01/B NewMoney \229\173\151\230\174\181\233\157\158 nil", nil ~= moneyStep.NewMoney) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertEqual("SETUP-ANIM-01/C NewMoney - OldMoney == MoneyBonus", moneyStep.MoneyBonus, (moneyStep.NewMoney or 0) - (moneyStep.OldMoney or 0)) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_SetupPhase_Test:Test_SetupAnim02_HandLevelUp_Schema()
  local us = self.UnitTestSubSystem
  local space = us:CreateJoker(eJoker.Space)
  if not space then
    return
  end
  space.Params[1] = 10000
  local cards = self:_MakePairCards()
  local _, _, _, steps = us:Calculate(cards, {space}, us:DefaultHandLevels())
  local levelStep
  for _, step in ipairs(steps) do
    if step.Type == "HandLevelUp" then
      levelStep = step
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("SETUP-ANIM-02/A HandLevelUp step \229\173\152\229\156\168", nil ~= levelStep) then
    self.PassedTests = self.PassedTests + 1
  end
  if not levelStep then
    return
  end
  self.TotalTests = self.TotalTests + 1
  local schemaOK = nil ~= levelStep.HandType and type(levelStep.OldLevel) == "number" and "number" == type(levelStep.NewLevel) and levelStep.NewLevel > levelStep.OldLevel
  if us:AssertTrue("SETUP-ANIM-02/B HandType/OldLevel/NewLevel schema \229\174\140\230\149\180\228\184\148 New>Old", schemaOK) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_SetupPhase_Test:Test_SetupAnim03_HandRecognized_BaseValues()
  local us = self.UnitTestSubSystem
  local cards = self:_MakePairCards()
  local _, _, _, steps = us:Calculate(cards, {}, us:DefaultHandLevels())
  local hrStep
  for _, step in ipairs(steps) do
    if step.Type == "HandRecognized" then
      hrStep = step
      break
    end
  end
  self.TotalTests = self.TotalTests + 1
  if us:AssertTrue("SETUP-ANIM-03/A HandRecognized step \229\173\152\229\156\168", nil ~= hrStep) then
    self.PassedTests = self.PassedTests + 1
  end
  if not hrStep then
    return
  end
  self.TotalTests = self.TotalTests + 1
  local schemaOK = type(hrStep.ChipsDelta) == "number" and hrStep.ChipsDelta > 0 and "number" == type(hrStep.MultDelta) and hrStep.MultDelta > 0
  if us:AssertTrue("SETUP-ANIM-03/B HandRecognized ChipsDelta/MultDelta \229\157\135\228\184\186 base \230\173\163\229\128\188", schemaOK) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_SetupPhase_Test:RunAllTests()
  self.TotalTests = 0
  self.PassedTests = 0
  _SP.Logger.LogFormat("[Balatro_Info] ========== SetupPhase \230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self:Test_Setup01_SpaceJoker_UpgradeThisHand()
  self:Test_Setup02_SpaceJoker_NoUpgrade()
  self:Test_Setup03_TheRunner_FirstHitThisHand()
  self:Test_Setup04_TheRunner_TwoAccum()
  self:Test_Setup05_SameHand_MoneyOnSecondSame()
  self:Test_Setup06_SameHand_BreakChain()
  self:Test_Setup07_VampireInCardModifyPhase()
  self:Test_Setup08_PhaseValueDomain()
  self:Test_SetupAnim01_SameHandMoney_HasNewMoney()
  self:Test_SetupAnim02_HandLevelUp_Schema()
  self:Test_SetupAnim03_HandRecognized_BaseValues()
  local passRate = self.TotalTests > 0 and self.PassedTests / self.TotalTests * 100 or 0
  _SP.Logger.LogFormat("[Balatro_Info] ========== SetupPhase \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_SetupPhase_Test)
