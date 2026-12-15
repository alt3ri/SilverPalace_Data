local s_CSM_BM_DebugUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Counterattack_DEBUG_NAME = "Counterattack"
local Stagger_DEBUG_NAME = "Stagger"
local MonsterAttribute_DEBUG_NAME = "MonsterAttriDebug"
local MonsterNiagara_DEBUG_NAME = "MonsterNiagara"
local AttributeValueField = {
  Base = "BaseValue",
  Add = "AddValue",
  Multi = "MultiValue"
}

function s_CSM_BM_DebugUISystem:OnConstruct()
end

function s_CSM_BM_DebugUISystem:OnInitialize()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self:InitCounterattackDebugInfo()
  self:InitStaggerDebugInfo()
  self:InitAttributeDebugInfo()
  self:InitMonsterNiagaraDebugInfo()
end

function s_CSM_BM_DebugUISystem:OnUnInitialize()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.AttributeDebugConfig = {}
  self.AttributeTypeList = {}
  self:ResetNiagaraDebugInfo()
end

function s_CSM_BM_DebugUISystem:OnCoreTick(DeltaTime)
  local GMModule = self:GetOtherSubModule("GMSubModule")
  if not GMModule then
    return
  end
  local MainTabName = GMModule:GetDebugPanelMainTabName()
  if MainTabName == Counterattack_DEBUG_NAME then
    self:UpdateCounterattackDebugInfo()
  elseif MainTabName == Stagger_DEBUG_NAME then
    self:UpdateStaggerDebugInfo()
  elseif MainTabName == MonsterAttribute_DEBUG_NAME then
    self:UpdateMonsterDebugInfo()
  elseif MainTabName == MonsterNiagara_DEBUG_NAME then
    self:UpdateMonsterNiagaraDebugInfo()
  end
end

function s_CSM_BM_DebugUISystem:InitCounterattackDebugInfo()
end

function s_CSM_BM_DebugUISystem:UpdateCounterattackDebugInfo()
  local CounterattackDebugInfo = UE.USPBattleMonsterSystem.GetCounterattackDebugInfo_CPP(_SP.GetWorld())
  if nil == CounterattackDebugInfo then
    return
  end
end

function s_CSM_BM_DebugUISystem:InitStaggerDebugInfo()
end

function s_CSM_BM_DebugUISystem:InitAttributeDebugInfo()
  self.AttributeDebugConfig = {}
  self.AttributeTypeList = {}
  local MonsterAttributeDebugTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MonsterAttributeDebugTable)
  if not MonsterAttributeDebugTable then
    return
  end
  local AttributeQueryMap = {}
  for _, Row in pairs(MonsterAttributeDebugTable) do
    local AttributeType = UE.ESPAttributeType[Row.AttributeName]
    if nil == AttributeType then
      _SP.Logger.LogWarn("Invalid attribute name, ID=%s, AttributeName=%s", tostring(Row.ID), tostring(Row.AttributeName))
    else
      local ValueType = Row.ValueType
      if not ValueType or "" == ValueType then
        ValueType = "Current"
      end
      table.insert(self.AttributeDebugConfig, {
        ID = Row.ID,
        DisplayName = Row.DisplayName,
        AttributeName = Row.AttributeName,
        AttributeType = AttributeType,
        ValueType = ValueType
      })
      local NeedDetail = "Current" ~= ValueType
      AttributeQueryMap[AttributeType] = true == AttributeQueryMap[AttributeType] or NeedDetail
    end
  end
  for AttributeType, NeedDetail in pairs(AttributeQueryMap) do
    table.insert(self.AttributeTypeList, {AttributeType, NeedDetail})
  end
  for _, Config in ipairs(self.AttributeDebugConfig) do
  end
end

function s_CSM_BM_DebugUISystem:UpdateMonsterDebugInfo()
  local AttributeData = UE.USPBattleMonsterSystem.GetMonsterAttributeDebugInfo_CPP(_SP.GetWorld(), self.AttributeTypeList)
  if not AttributeData then
    return
  end
  for _, Config in ipairs(self.AttributeDebugConfig) do
    local Info = AttributeData[Config.AttributeType]
    local FieldName = AttributeValueField[Config.ValueType] or "CurrentValue"
    local Value = Info and Info[FieldName] or 0
  end
  local CurrentNodeInfo = UE.USPBattleMonsterSystem.GetMonsterCurrentNodeDebugInfo_CPP(_SP.GetWorld())
end

function s_CSM_BM_DebugUISystem:UpdateStaggerDebugInfo()
  local StaggerDebugInfo = UE.USPBattleMonsterSystem.GetStaggerDebugInfo_CPP(_SP.GetWorld())
  if nil == StaggerDebugInfo then
    return
  end
end

function s_CSM_BM_DebugUISystem:InitMonsterNiagaraDebugInfo()
  self:ResetNiagaraDebugInfo()
  self:BuildNiagaraDebugControls()
end

function s_CSM_BM_DebugUISystem:ResetNiagaraDebugInfo()
  self:Debug_ClearHiddenNiagaraMetaKeys()
  self.bShowNiagaraInfo = false
  self.MonsterUIDList = {}
  self.ActiveNiagaraNameList = {}
  self.HiddenNiagaraNameList = {}
  self.BlockedNiagaraMetaKeys = {}
  self.NiagaraNamesByMetaKey = {}
  self.SelectedMonsterUID = 0
end

function s_CSM_BM_DebugUISystem:BuildNiagaraDebugControls()
  local ShowNiagaraInfoCheckBox = {
    MonsterNiagara_DEBUG_NAME,
    "\230\152\190\231\164\186\231\137\185\230\149\136",
    self,
    self.OnShowPlayingNiagaraChanged,
    false
  }
  local ActiveNiagaraComboBox = {
    type = "combobox",
    elements = {},
    searchbox = true
  }
  local HiddenNiagaraComboBox = {
    type = "combobox",
    elements = {},
    searchbox = true
  }
end

function s_CSM_BM_DebugUISystem:UpdateMonsterNiagaraDebugInfo()
  if not self.bShowNiagaraInfo then
    return
  end
  self:UpdateMonsterUIDList()
  self:UpdateNiagaraDebugList()
end

function s_CSM_BM_DebugUISystem:UpdateNiagaraDebugList()
  local MonsterUID = tonumber(self.SelectedMonsterUID) or 0
  if MonsterUID < 0 then
    MonsterUID = 0
  end
  local NiagaraInfos = UE.USPNiagaraManagerSystem.GetActiveNiagaraInfo_CPP(_SP.GetWorld(), MonsterUID)
  local NiagaraLines = {}
  local NiagaraNamesByMetaKey = {}
  if nil ~= NiagaraInfos and type(NiagaraInfos) == "table" then
    for _, Info in ipairs(NiagaraInfos) do
      local MetaKey = tonumber(Info.NiagaraMetaKey)
      local NiagaraName = tostring(Info.NiagaraName or "Unknown")
      if MetaKey and not Info.Hidden then
        NiagaraLines[#NiagaraLines + 1] = string.format("[%d]  [%s]  [Duration=%.2f]", MetaKey, NiagaraName, tonumber(Info.Duration) or 0.0)
        if not self.BlockedNiagaraMetaKeys[MetaKey] then
          NiagaraNamesByMetaKey[MetaKey] = NiagaraName
        end
      end
    end
  end
  local ActiveNames = {}
  for MetaKey, NiagaraName in pairs(NiagaraNamesByMetaKey) do
    ActiveNames[#ActiveNames + 1] = MetaKey .. "|" .. NiagaraName
  end
  table.sort(ActiveNames)
  local HiddenNames = {}
  for MetaKey, NiagaraName in pairs(self.BlockedNiagaraMetaKeys) do
    HiddenNames[#HiddenNames + 1] = MetaKey .. "|" .. NiagaraName
    NiagaraNamesByMetaKey[MetaKey] = NiagaraName
  end
  table.sort(HiddenNames)
  self.NiagaraNamesByMetaKey = NiagaraNamesByMetaKey
  self:UpdateNiagaraNameInputButtons(ActiveNames, HiddenNames)
  if 0 == #NiagaraLines then
    NiagaraLines[1] = "\229\189\147\229\137\141\230\178\161\230\156\137\230\173\163\229\156\168\230\146\173\230\148\190\231\154\132\231\137\185\230\149\136"
  end
end

function s_CSM_BM_DebugUISystem:UpdateNiagaraNameInputButtons(ActiveNames, HiddenNames)
  if self:HasListChanged(self.ActiveNiagaraNameList, ActiveNames) then
    self.ActiveNiagaraNameList = ActiveNames
  end
  if self:HasListChanged(self.HiddenNiagaraNameList, HiddenNames) then
    self.HiddenNiagaraNameList = HiddenNames
  end
end

function s_CSM_BM_DebugUISystem:BlockNiagaraByMetaKey(NiagaraMetaKey)
  local MetaKey = tonumber(NiagaraMetaKey)
  local NiagaraName = MetaKey and self.NiagaraNamesByMetaKey[MetaKey]
  if not NiagaraName then
    return
  end
  self.BlockedNiagaraMetaKeys[MetaKey] = NiagaraName
  self:Debug_SetHiddenNiagaraByMetaKey(MetaKey, true)
end

function s_CSM_BM_DebugUISystem:UnblockNiagaraByMetaKey(NiagaraMetaKey)
  if not NiagaraMetaKey then
    return
  end
  local MetaKey = tonumber(NiagaraMetaKey)
  if not MetaKey or not self.BlockedNiagaraMetaKeys[MetaKey] then
    return
  end
  self.BlockedNiagaraMetaKeys[MetaKey] = nil
  self:Debug_SetHiddenNiagaraByMetaKey(MetaKey, false)
end

function s_CSM_BM_DebugUISystem:Debug_SetHiddenNiagaraByMetaKey(MetaKey, bHiddenInGame)
  local NiagaraSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == NiagaraSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_BM_DebugUISystem:Debug_SetHiddenNiagara NiagaraSystem is nil"))
    return
  end
  NiagaraSystem:Debug_SetHiddenNiagaraByMetaKey(MetaKey, bHiddenInGame)
end

function s_CSM_BM_DebugUISystem:Debug_ClearHiddenNiagaraMetaKeys()
  local NiagaraSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  if nil == NiagaraSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_BM_DebugUISystem:Debug_ClearHiddenNiagaraMetaKeys NiagaraSystem is nil"))
    return
  end
  NiagaraSystem:Debug_ClearHiddenNiagaraMetaKeys()
end

function s_CSM_BM_DebugUISystem:UpdateMonsterUIDList()
  local NewUIDList = self:GetMonsterUIDList()
  if not self:HasListChanged(self.MonsterUIDList, NewUIDList) then
    return
  end
  local SelectValue = "options"
  self.MonsterUIDList = NewUIDList
  if self.SelectedMonsterUID and self.SelectedMonsterUID > 0 and self:ContainsUID(NewUIDList, self.SelectedMonsterUID) then
    SelectValue = tostring(self.SelectedMonsterUID)
  else
    self.SelectedMonsterUID = 0
  end
end

function s_CSM_BM_DebugUISystem:GetMonsterUIDList()
  local UIDList = {}
  local MonsterInfos = UE.USPBattleMonsterSystem.GetMonsterActorInfo_CPP(_SP.GetWorld())
  if nil == MonsterInfos then
    return UIDList
  end
  for Index = 1, #MonsterInfos do
    UIDList[#UIDList + 1] = tostring(MonsterInfos[Index].UID)
  end
  return UIDList
end

function s_CSM_BM_DebugUISystem:OnShowPlayingNiagaraChanged(state)
  self.bShowNiagaraInfo = state
  if not self.bShowNiagaraInfo then
  end
end

function s_CSM_BM_DebugUISystem:SelectMonster(MonsterUID)
  if nil == MonsterUID or tostring(MonsterUID) == "options" then
    self.SelectedMonsterUID = 0
    return
  end
  self.SelectedMonsterUID = math.tointeger(MonsterUID) or 0
end

function s_CSM_BM_DebugUISystem:HasListChanged(OldList, NewList)
  if #OldList ~= #NewList then
    return true
  end
  for Index = 1, #NewList do
    if tostring(OldList[Index]) ~= tostring(NewList[Index]) then
      return true
    end
  end
  return false
end

function s_CSM_BM_DebugUISystem:ContainsUID(UIDList, TargetUID)
  for _, UID in ipairs(UIDList) do
    if tostring(UID) == tostring(TargetUID) then
      return true
    end
  end
  return false
end

function s_CSM_BM_DebugUISystem:GMOneKeyStagger()
  UE.USPBattleMonsterSystem.MonsterOneKeyStagger_CPP(_SP.GetWorld())
end

return s_CSM_BM_DebugUISystem
