local s_CSM_A_AffixSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local AFFIX_CHAIN_FIELD_NAMES = {
  {Condition = "Condition", Behavior = "Behavior"},
  {Condition = "Condition2", Behavior = "Behavior2"},
  {Condition = "Condition3", Behavior = "Behavior3"},
  {Condition = "Condition4", Behavior = "Behavior4"},
  {Condition = "Condition5", Behavior = "Behavior5"}
}

function s_CSM_A_AffixSystem:OnConstruct(waitingList)
  self.AffixTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffixTable)
  self.AffixAtomTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffixAtomTable)
  self.CppAffixSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAffixSystem.StaticClass())
  if self.CppAffixSystem == nil then
    _SP.Logger.Log("s_CSM_A_AffixSystem:OnConstruct: CppAffixSystem is nil.")
    return
  end
  local ASTs = self:ParseAffixAtoms(self.AffixAtomTable)
  if nil == ASTs then
    _SP.Logger.Log("s_CSM_A_AffixSystem:OnInitialize: ASTs is nil. Considering AffixAtomTable is nil.")
    return
  end
  for id, atomAST in pairs(ASTs) do
    if type(atomAST) == "table" then
      local TriggerExp = self:ConstructCppAffixExpression(atomAST.Trigger)
      local ConditionExps = self:ConstructCppAffixExpressionArray(atomAST.Conditions)
      local BehaviorExps = self:ConstructCppAffixExpressionArray(atomAST.Behaviors)
      self.CppAffixSystem:RegisterAffixAtomChain_Lua(tonumber(id), TriggerExp, ConditionExps, BehaviorExps)
    else
      _SP.Logger.LogError("s_CSM_A_AffixSystem:OnConstruct: AffixAtom AST is invalid for AffixAtomID: " .. tostring(id))
    end
  end
  if self.AffixTable == nil then
    _SP.Logger.Log("s_CSM_A_AffixSystem:OnInitialize: AffixTable is nil.")
    return
  end
  for id, affix in pairs(self.AffixTable) do
    local luaArray = _SP.DeclarationUtil.LuaArray()
    if nil == affix.AffixAtoms then
      _SP.Logger.LogWarn(string.format("s_CSM_A_AffixSystem:OnConstruct: AffixAtoms is nil for AffixID: %d, which is not allowed. Instead with empty array as default value.", id))
      affix.AffixAtoms = {}
    end
    for _, atomID in pairs(affix.AffixAtoms) do
      luaArray:Add(atomID)
    end
    local AffixAtomIDArray = _SP.TypeConversion.toUETArray(luaArray)
    self.CppAffixSystem:RegisterAffix_Lua(tonumber(id), AffixAtomIDArray)
  end
end

function s_CSM_A_AffixSystem:OnInitialize(waitingList)
end

function s_CSM_A_AffixSystem:OnActive()
end

function s_CSM_A_AffixSystem:OnClear(waitingList)
end

function s_CSM_A_AffixSystem:OnUnInitialize()
end

local function IsFiniteNumber(value)
  return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function s_CSM_A_AffixSystem:SetServerBlackboardValues(blackboardChars)
  if self.CppAffixSystem == nil then
    _SP.Logger.LogWarn("s_CSM_A_AffixSystem:SetServerBlackboardValues: CppAffixSystem is nil.")
    return
  end
  if type(blackboardChars) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_A_AffixSystem:SetServerBlackboardValues: blackboardChars is not a table.")
    return
  end
  local cppChars = UE.TArray(UE.FSPServerBlackboardChar())
  for _, blackboardChar in ipairs(blackboardChars) do
    if type(blackboardChar) ~= "table" or type(blackboardChar.char_uid) ~= "number" then
      _SP.Logger.LogWarn("s_CSM_A_AffixSystem:SetServerBlackboardValues: invalid BlackboardChar.")
    elseif "table" ~= type(blackboardChar.entries) then
      _SP.Logger.LogWarn(string.format("s_CSM_A_AffixSystem:SetServerBlackboardValues: entries is not a table for CharUID %s.", tostring(blackboardChar.char_uid)))
    else
      local cppChar = UE.FSPServerBlackboardChar()
      cppChar.CharUID = blackboardChar.char_uid
      for _, entry in ipairs(blackboardChar.entries) do
        if type(entry) ~= "table" or "string" ~= type(entry.key) or not IsFiniteNumber(entry.value) then
          _SP.Logger.LogWarn(string.format("s_CSM_A_AffixSystem:SetServerBlackboardValues: invalid entry for CharUID %s.", tostring(blackboardChar.char_uid)))
        else
          local converted, conversionError = pcall(function()
            local cppEntry = UE.FSPServerBlackboardEntry()
            cppEntry.Key = entry.key
            cppEntry.Value = entry.value
            cppChar.Entries:Add(cppEntry)
          end)
          if not converted then
            _SP.Logger.LogWarn(string.format("s_CSM_A_AffixSystem:SetServerBlackboardValues: failed to convert entry for CharUID %s, key %s: %s", tostring(blackboardChar.char_uid), tostring(entry.key), tostring(conversionError)))
          end
        end
      end
      cppChars:Add(cppChar)
    end
  end
  self.CppAffixSystem:SetServerBlackboardValues(cppChars)
end

function s_CSM_A_AffixSystem:GetServerBlackboardValues()
  local result = {}
  if self.CppAffixSystem == nil then
    _SP.Logger.LogWarn("s_CSM_A_AffixSystem:GetServerBlackboardValues: CppAffixSystem is nil.")
    return result
  end
  local cppChars = self.CppAffixSystem:GetServerBlackboardValues()
  for characterIndex = 1, cppChars:Num() do
    local cppChar = cppChars:Get(characterIndex)
    local blackboardChar = {
      char_uid = cppChar.CharUID,
      entries = {}
    }
    for entryIndex = 1, cppChar.Entries:Num() do
      local cppEntry = cppChar.Entries:Get(entryIndex)
      table.insert(blackboardChar.entries, {
        key = cppEntry.Key,
        value = cppEntry.Value
      })
    end
    table.insert(result, blackboardChar)
  end
  return result
end

function s_CSM_A_AffixSystem:ConstructCppAffixExpression(TokenTable)
  local Exp = UE.FSPAffixExpression_Lua()
  if type(TokenTable) ~= "table" then
    _SP.Logger.LogError("s_CSM_A_AffixSystem:ConstructCppAffixExpression: TokenTable is invalid.")
    return Exp
  end
  for _, token in pairs(TokenTable) do
    local ExpToken = UE.FSPAffixExpressionToken_Lua()
    if token.type == "Operators" then
      ExpToken.ActionType = token.value
      if token.value == "*" then
        ExpToken.ActionType = -3
      elseif token.value == "/" then
        ExpToken.ActionType = -4
      elseif token.value == "+" then
        ExpToken.ActionType = -1
      elseif token.value == "-" then
        ExpToken.ActionType = -2
      elseif token.value == "&" then
        ExpToken.ActionType = -5
      elseif token.value == "|" then
        ExpToken.ActionType = -6
      elseif token.value == ">" then
        ExpToken.ActionType = -7
      elseif token.value == "<" then
        ExpToken.ActionType = -8
      elseif token.value == "=" or token.value == "==" then
        ExpToken.ActionType = -9
      elseif token.value == ">=" then
        ExpToken.ActionType = -10
      elseif token.value == "<=" then
        ExpToken.ActionType = -11
      elseif token.value == "min" then
        ExpToken.ActionType = -12
      elseif token.value == "max" then
        ExpToken.ActionType = -13
      elseif token.value == "!" then
        ExpToken.ActionType = -14
      elseif token.value == "u-" then
        ExpToken.ActionType = -15
      elseif token.value == "!=" then
        ExpToken.ActionType = -16
      elseif token.value == "floor" then
        ExpToken.ActionType = -17
      elseif token.value == "ceil" then
        ExpToken.ActionType = -18
      elseif token.value == "round" then
        ExpToken.ActionType = -19
      end
      ExpToken.Arity = token.arity or 0
    elseif token.type == "Absent" then
      ExpToken.bIsAbsent = true
    elseif token.type == "Operands" then
      if tonumber(token.value) then
        ExpToken.DoubleValue = tonumber(token.value)
      end
      ExpToken.StringValue = tostring(token.value)
    end
    Exp.Tokens:Add(ExpToken)
  end
  return Exp
end

function s_CSM_A_AffixSystem:ConstructCppAffixExpressionArray(TokenTables)
  local Exps = UE.TArray(UE.FSPAffixExpression_Lua())
  if type(TokenTables) ~= "table" then
    _SP.Logger.LogError("s_CSM_A_AffixSystem:ConstructCppAffixExpressionArray: TokenTables is invalid.")
    return Exps
  end
  for _, tokenTable in ipairs(TokenTables) do
    Exps:Add(self:ConstructCppAffixExpression(tokenTable))
  end
  return Exps
end

function s_CSM_A_AffixSystem:IsEmptyAffixExpression(value)
  return nil == value or "" == value
end

function s_CSM_A_AffixSystem:CollectAffixChainFields(atom, id)
  if type(atom) ~= "table" then
    _SP.Logger.LogError("s_CSM_A_AffixSystem:CollectAffixChainFields: AffixAtom is invalid for AffixAtomID: " .. tostring(id))
    return nil
  end
  local chainFields = {}
  local bStoppedByEmptySegment = false
  for index, fieldNames in ipairs(AFFIX_CHAIN_FIELD_NAMES) do
    local condition = atom[fieldNames.Condition]
    local behavior = atom[fieldNames.Behavior]
    local bConditionEmpty = self:IsEmptyAffixExpression(condition)
    local bBehaviorEmpty = self:IsEmptyAffixExpression(behavior)
    if bConditionEmpty and bBehaviorEmpty then
      bStoppedByEmptySegment = true
    elseif bConditionEmpty or bBehaviorEmpty then
      _SP.Logger.LogError(string.format("s_CSM_A_AffixSystem:CollectAffixChainFields: AffixAtomID %s chain segment %d has empty Condition/Behavior.", tostring(id), index))
      return nil
    elseif bStoppedByEmptySegment then
      _SP.Logger.LogError(string.format("s_CSM_A_AffixSystem:CollectAffixChainFields: AffixAtomID %s chain segment %d is configured after an empty segment.", tostring(id), index))
      return nil
    else
      table.insert(chainFields, {Condition = condition, Behavior = behavior})
    end
  end
  if 0 == #chainFields then
    _SP.Logger.LogError(string.format("s_CSM_A_AffixSystem:CollectAffixChainFields: AffixAtomID %s has no Condition/Behavior chain segment.", tostring(id)))
    return nil
  end
  return chainFields
end

function s_CSM_A_AffixSystem:ParseAffixAtoms(AffixAtomTable)
  if nil == AffixAtomTable then
    return nil
  end
  local ASTs = {}
  local ExpressionParser = self:GetSubModuleOtherSystem("ExpressionParser")
  if nil == ExpressionParser or nil == ExpressionParser.parseExpression then
    _SP.Logger.LogError("s_CSM_A_AffixSystem:ParseAffixAtoms: ExpressionParser is invalid.")
    return nil
  end
  for id, rawAtom in pairs(AffixAtomTable) do
    if type(rawAtom) == "table" then
      local trigger = rawAtom.Trigger
      if self:IsEmptyAffixExpression(trigger) then
      else
        local parsedTrigger, errTrigger = ExpressionParser:parseExpression(trigger)
        if not parsedTrigger then
          _SP.Logger.LogError("AffixSystem:s_CSM_A_AffixSystem. Failed to parse Trigger for AffixAtomID " .. tostring(id) .. ": " .. tostring(errTrigger))
        else
          local chainFields = self:CollectAffixChainFields(rawAtom, id)
          if nil == chainFields then
          else
            local conditions = {}
            local behaviors = {}
            local bParseSuccess = true
            for segmentIndex, pair in ipairs(chainFields) do
              local parsedCondition, errCondition = ExpressionParser:parseExpression(pair.Condition)
              if not parsedCondition then
                _SP.Logger.LogError("AffixSystem:s_CSM_A_AffixSystem. Failed to parse Condition for AffixAtomID " .. tostring(id) .. " Segment " .. tostring(segmentIndex) .. ": " .. tostring(errCondition))
                bParseSuccess = false
                break
              end
              local parsedBehavior, errBehavior = ExpressionParser:parseExpression(pair.Behavior)
              if not parsedBehavior then
                _SP.Logger.LogError("AffixSystem:s_CSM_A_AffixSystem. Failed to parse Behavior for AffixAtomID " .. tostring(id) .. " Segment " .. tostring(segmentIndex) .. ": " .. tostring(errBehavior))
                bParseSuccess = false
                break
              end
              table.insert(conditions, parsedCondition)
              table.insert(behaviors, parsedBehavior)
            end
            if bParseSuccess then
              ASTs[id] = {
                Trigger = parsedTrigger,
                Conditions = conditions,
                Behaviors = behaviors
              }
            end
          end
        end
      end
    else
      _SP.Logger.LogError("s_CSM_A_AffixSystem:ParseAffixAtoms: AffixAtom is invalid for AffixAtomID: " .. tostring(id))
    end
  end
  return ASTs
end

return s_CSM_A_AffixSystem
