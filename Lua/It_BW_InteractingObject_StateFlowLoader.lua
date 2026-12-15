local It_BW_InteractingObject_StateFlowLoader = {}
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function It_BW_InteractingObject_StateFlowLoader:OnConstruct()
end

function It_BW_InteractingObject_StateFlowLoader:CopyParams(StateFlowLoader)
  if not StateFlowLoader then
    _SP.Logger.LogError("It_BW_InteractingObject_StateFlowLoader::GetLeaveStateConditions StateFlowLoader is not valid")
    return
  end
  self.EndStateIndex = StateFlowLoader.EndStateIndex
  self.DestroyStateDuration = StateFlowLoader.DestroyStateDuration
  if self.StateFlowConfig == nil then
    self.StateFlowConfig = {}
  end
  local config = self.StateFlowConfig
  local StateFlowConfigArray = StateFlowLoader.StateFlowConfig
  local newLen = StateFlowConfigArray:Num()
  for i = #config, newLen + 1, -1 do
    config[i] = nil
  end
  for i = 1, newLen do
    local ItemGroup = StateFlowConfigArray:Get(i)
    local PerStateFlowConfig = config[i]
    if nil == PerStateFlowConfig then
      PerStateFlowConfig = {}
      config[i] = PerStateFlowConfig
    end
    PerStateFlowConfig.FromStateIndex = ItemGroup.FromStateIndex
    PerStateFlowConfig.ToStateIndex = ItemGroup.ToStateIndex
    PerStateFlowConfig.ConfigIndex = ItemGroup.ConfigIndex
    PerStateFlowConfig.ConditionPriority = ItemGroup.ConditionPriority
    if nil == PerStateFlowConfig.ConditionGroup then
      PerStateFlowConfig.ConditionGroup = {}
    end
    local cg = PerStateFlowConfig.ConditionGroup
    local ConditionGroupArray = ItemGroup.ConditionGroup
    local condLen = ConditionGroupArray:Num()
    for j = #cg, condLen + 1, -1 do
      cg[j] = nil
    end
    for j = 1, condLen do
      local Item = ConditionGroupArray:Get(j)
      if Item then
        local EnumType = Item:GetConditionType()
        local func = SubModuleConfig.ConditionCopyLib[EnumType]
        local Params = cg[j]
        if nil == Params then
          Params = {}
          cg[j] = Params
        end
        Params.EnumType = EnumType
        Params.ConditionPriority = Item.ConditionPriority
        if type(func) == "function" then
          func(Params, Item)
        end
      end
    end
  end
end

function It_BW_InteractingObject_StateFlowLoader:Reset()
  self.EndStateIndex = 0
  self.DestroyStateDuration = 0
  if self.StateFlowConfig then
    for i = #self.StateFlowConfig, 1, -1 do
      self.StateFlowConfig[i] = nil
    end
  end
end

function It_BW_InteractingObject_StateFlowLoader:GetLeaveStateConditions(StateIndex)
  local RetArray = {}
  for index, value in ipairs(self.StateFlowConfig) do
    value.ConfigIndex = index
    if value.FromStateIndex == StateIndex and #value.ConditionGroup > 0 then
      local bValid = true
      for ConditionGroupIndex, ConditionGroupValue in ipairs(value.ConditionGroup) do
        if nil == ConditionGroupValue then
          _SP.Logger.LogWarn("It_BW_InteractingObject_StateFlowLoader::GetLeaveStateConditions StateFlow is not valid : %d %d %d", StateIndex, index, ConditionGroupIndex)
          bValid = false
          break
        end
        if bValid then
          table.insert(RetArray, value)
        else
          _SP.Logger.LogWarn("It_BW_InteractingObject_StateFlowLoader::GetLeaveStateConditions StateFlow is not valid : %d", StateIndex)
        end
      end
    end
  end
  return RetArray
end

function It_BW_InteractingObject_StateFlowLoader:GetToStateConditions(ToStateIndex)
  local RetArray = {}
  for index, value in ipairs(self.StateFlowConfig) do
    value.ConfigIndex = index
    if value.ToStateIndex == ToStateIndex and #value.ConditionGroup > 0 then
      local bValid = true
      for ConditionGroupIndex, ConditionGroupValue in ipairs(value.ConditionGroup) do
        if nil == ConditionGroupValue then
          _SP.Logger.LogWarn("It_BW_InteractingObject_StateFlowLoader::GetToStateConditions StateFlow is not valid : %d %d %d", StateIndex, index, ConditionGroupIndex)
          bValid = false
          break
        end
        if bValid then
          table.insert(RetArray, value)
        else
          _SP.Logger.LogWarn("It_BW_InteractingObject_StateFlowLoader::GetToStateConditions StateFlow is not valid : %d", StateIndex)
        end
      end
    end
  end
  return RetArray
end

function It_BW_InteractingObject_StateFlowLoader:GetFromStateToStateConditions(FromStateIndex, ToStateIndex)
  local RetArray = {}
  for index, value in ipairs(self.StateFlowConfig) do
    value.ConfigIndex = index
    if value.ToStateIndex == ToStateIndex and value.FromStateIndex == FromStateIndex then
      table.insert(RetArray, value)
    end
  end
  return RetArray
end

function It_BW_InteractingObject_StateFlowLoader:GetConditionGroupSwitchToIndex(GroupIndex)
  local Ret = -1
  if self.StateFlowConfig[GroupIndex] ~= nil then
    Ret = self.StateFlowConfig[GroupIndex].ToStateIndex
  end
  return Ret
end

return It_BW_InteractingObject_StateFlowLoader
