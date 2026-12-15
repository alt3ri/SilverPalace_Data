local s_CSM_SSO_CharacterFuncControll = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SystemDisableSource = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource
local SystemLogName = "s_CSM_SSO_CharacterFuncControll"

function s_CSM_SSO_CharacterFuncControll:OnConstruct()
  _SP.Logger.LogWithGFrameNumber("[%s] OnConstruct", SystemLogName)
  self.RulesByCharacterID = {}
  self.AppliedFunctionMap = {}
  self.CurrentCharacterID = nil
  self.CurrentCharacterBindID = nil
end

function s_CSM_SSO_CharacterFuncControll:OnInitialize()
  _SP.Logger.LogWithGFrameNumber("[%s] OnInitialize", SystemLogName)
  self.Observer = self.ParentSubModule:GetSubModuleSystem("Observer")
  if not self.Observer then
    _SP.Logger.LogError("s_CSM_SSO_CharacterFuncControll:OnInitialize Observer is nil")
    return
  end
  self:InitConfig()
  self.CurrentCharacterBindID = self.Observer:RegisterStateChangeDelegate(SystemDisableSource.CurrentCharacter, self, self.OnCurrentCharacterChanged)
  if not self.CurrentCharacterBindID then
    _SP.Logger.LogError("s_CSM_SSO_CharacterFuncControll:OnInitialize register CurrentCharacter failed")
    return
  end
  local CurrentCharacterID = self.Observer:GetConditionState(SystemDisableSource.CurrentCharacter)
  if type(CurrentCharacterID) == "number" then
    self:ApplyCharacterRules(CurrentCharacterID)
  end
end

function s_CSM_SSO_CharacterFuncControll:OnUnInitialize()
  _SP.Logger.LogWithGFrameNumber("[%s] OnUnInitialize", SystemLogName)
  if self.Observer and self.CurrentCharacterBindID then
    self.Observer:UnRegisterStateChangeDelegate(SystemDisableSource.CurrentCharacter, self.CurrentCharacterBindID)
    self.CurrentCharacterBindID = nil
  end
  self:ClearAppliedRules()
  self.Observer = nil
end

function s_CSM_SSO_CharacterFuncControll:InitConfig()
  self.RulesByCharacterID = {}
  local ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SystemDisableTable_Character)
  if not ConfigTable then
    _SP.Logger.LogCfgError("C_SystemDisableTable_Character", nil, nil, "s_CSM_SSO_CharacterFuncControll:InitConfig table not found")
    return
  end
  for _, Rule in pairs(ConfigTable) do
    if not self:IsValidRule(Rule) then
      _SP.Logger.LogCfgError("C_SystemDisableTable_Character", Rule and Rule.ID or nil, nil, "s_CSM_SSO_CharacterFuncControll:InitConfig invalid rule")
    else
      local CharacterRules = self.RulesByCharacterID[Rule.CharacterID]
      if not CharacterRules then
        CharacterRules = {}
        self.RulesByCharacterID[Rule.CharacterID] = CharacterRules
      end
      if CharacterRules[Rule.SystemFunctionType] then
        _SP.Logger.LogCfgError("C_SystemDisableTable_Character", Rule.ID, nil, "s_CSM_SSO_CharacterFuncControll:InitConfig duplicate CharacterID and SystemFunctionType")
      else
        CharacterRules[Rule.SystemFunctionType] = {
          ID = Rule.ID,
          CharacterID = Rule.CharacterID,
          SystemFunctionType = Rule.SystemFunctionType,
          DisableToast = Rule.DisableToast or 0
        }
      end
    end
  end
end

function s_CSM_SSO_CharacterFuncControll:IsValidRule(Rule)
  if type(Rule) ~= "table" then
    return false
  end
  if type(Rule.ID) ~= "number" or Rule.ID <= 0 then
    return false
  end
  if "number" ~= type(Rule.CharacterID) or Rule.CharacterID <= 0 then
    return false
  end
  if "number" ~= type(Rule.SystemFunctionType) or Rule.SystemFunctionType <= 0 then
    return false
  end
  return Rule.DisableToast == nil or "number" == type(Rule.DisableToast)
end

function s_CSM_SSO_CharacterFuncControll:OnCurrentCharacterChanged(CurrentCharacterID)
  if type(CurrentCharacterID) ~= "number" then
    return
  end
  self:ApplyCharacterRules(CurrentCharacterID)
end

function s_CSM_SSO_CharacterFuncControll:ApplyCharacterRules(CharacterID)
  if self.CurrentCharacterID == CharacterID then
    return
  end
  local NewRules = self.RulesByCharacterID[CharacterID] or {}
  local AffectedFunctionSet = {}
  local DisabledFunctionList = {}
  local EnabledFunctionList = {}
  local PreviousCharacterID = self.CurrentCharacterID
  for SystemFunctionType, OldRule in pairs(self.AppliedFunctionMap) do
    local NewRule = NewRules[SystemFunctionType]
    if not NewRule then
      _SP.SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, SystemDisableSource.CurrentCharacter)
      AffectedFunctionSet[SystemFunctionType] = true
      EnabledFunctionList[#EnabledFunctionList + 1] = SystemFunctionType
    elseif OldRule.DisableToast ~= NewRule.DisableToast then
      _SP.SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, SystemDisableSource.CurrentCharacter)
      _SP.SystemFunctionController:SetSystemFunctionDisable(SystemFunctionType, SystemDisableSource.CurrentCharacter, {
        ToastID = NewRule.DisableToast
      })
      AffectedFunctionSet[SystemFunctionType] = true
    end
  end
  for SystemFunctionType, NewRule in pairs(NewRules) do
    if not self.AppliedFunctionMap[SystemFunctionType] then
      _SP.SystemFunctionController:SetSystemFunctionDisable(SystemFunctionType, SystemDisableSource.CurrentCharacter, {
        ToastID = NewRule.DisableToast
      })
      AffectedFunctionSet[SystemFunctionType] = true
      DisabledFunctionList[#DisabledFunctionList + 1] = SystemFunctionType
    end
  end
  self.AppliedFunctionMap = {}
  for SystemFunctionType, Rule in pairs(NewRules) do
    self.AppliedFunctionMap[SystemFunctionType] = Rule
  end
  self.CurrentCharacterID = CharacterID
  for SystemFunctionType in pairs(AffectedFunctionSet) do
    _SP.SystemFunctionController:CheckAndApplyEnableStateChanged(SystemFunctionType)
  end
  if #DisabledFunctionList > 0 or #EnabledFunctionList > 0 then
    _SP.Logger.LogFormat("[%s] CurrentCharacter %s -> %s, DisabledSystems=[%s], EnabledSystems(CurrentCharacter source removed)=[%s]", SystemLogName, tostring(PreviousCharacterID), tostring(CharacterID), self:BuildSystemFunctionLogText(DisabledFunctionList), self:BuildSystemFunctionLogText(EnabledFunctionList))
  end
end

function s_CSM_SSO_CharacterFuncControll:BuildSystemFunctionLogText(SystemFunctionTypeList)
  if 0 == #SystemFunctionTypeList then
    return "None"
  end
  table.sort(SystemFunctionTypeList)
  local SystemTextList = {}
  for _, SystemFunctionType in ipairs(SystemFunctionTypeList) do
    local SystemName = _SP.SystemFunctionController:GetSystemNameByID(SystemFunctionType)
    SystemTextList[#SystemTextList + 1] = string.format("%s(%d)", SystemName, SystemFunctionType)
  end
  return table.concat(SystemTextList, ", ")
end

function s_CSM_SSO_CharacterFuncControll:ClearAppliedRules()
  local AffectedFunctionSet = {}
  for SystemFunctionType in pairs(self.AppliedFunctionMap) do
    _SP.SystemFunctionController:StopSystemFunctionDisable(SystemFunctionType, SystemDisableSource.CurrentCharacter)
    AffectedFunctionSet[SystemFunctionType] = true
  end
  self.AppliedFunctionMap = {}
  self.CurrentCharacterID = nil
  for SystemFunctionType in pairs(AffectedFunctionSet) do
    _SP.SystemFunctionController:CheckAndApplyEnableStateChanged(SystemFunctionType)
  end
end

function s_CSM_SSO_CharacterFuncControll:GetCurrentCharacterDisableFunctionList()
  local Result = {}
  for _, Rule in pairs(self.AppliedFunctionMap) do
    Result[#Result + 1] = {
      ConfigID = Rule.ID,
      SystemFunctionType = Rule.SystemFunctionType,
      ToastID = Rule.DisableToast
    }
  end
  table.sort(Result, self.SortRuleByConfigID)
  for _, Item in ipairs(Result) do
    Item.ConfigID = nil
  end
  return Result
end

function s_CSM_SSO_CharacterFuncControll.SortRuleByConfigID(Left, Right)
  return Left.ConfigID < Right.ConfigID
end

return s_CSM_SSO_CharacterFuncControll
