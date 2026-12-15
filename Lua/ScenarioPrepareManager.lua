local ScenarioPrepareSet = require("Module/CommonSubModule/SubModule_Scenario/Manager/ScenarioPrepareSet")
local ScenarioPrepareManager = _SP.LuaClass()

function ScenarioPrepareManager:OnConstruct(MaxPlaySlotCount)
  self.bSysClearing = false
  self.PlaySlots = {}
  self.PrepareQueues = {}
  self.CurrentPlaySlotCount = 0
  self.MaxPlaySlotCount = MaxPlaySlotCount or 2
  self.ScenarioModule = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule
end

function ScenarioPrepareManager:OnInitialize()
  self.OnAssetNeedPrepare = _SP.DeclarationUtil.LuaDelegate()
  self.onAssetNeedUnload = _SP.DeclarationUtil.LuaDelegate()
end

function ScenarioPrepareManager:OnUnInitialize()
  self:SetSysClearing(true)
  self:Clear()
end

function ScenarioPrepareManager:BindOnAssetNeedPrepare(LuaObj, Callback)
  self.OnAssetNeedPrepare:Bind(LuaObj, Callback)
end

function ScenarioPrepareManager:BindOnAssetNeedUnload(LuaObj, Callback)
  self.onAssetNeedUnload:Bind(LuaObj, Callback)
end

function ScenarioPrepareManager:SwitchMaxPreparedCount(ScenarioTypeConfig)
  for ScenarioType, MaxPreparedCount in pairs(ScenarioTypeConfig) do
    self:_Log("ScenarioPrepareManager:SwitchScenarioScaleLevel: ScenarioType: " .. ScenarioType .. " MaxPreparedCount: " .. MaxPreparedCount)
    local PrepareSet = self.PrepareQueues[ScenarioType]
    if nil == PrepareSet then
      self.PrepareQueues[ScenarioType] = ScenarioPrepareSet.New(ScenarioType, MaxPreparedCount)
    else
      local Params, InstanceIDs = PrepareSet:SwitchMaxPreparedCount(MaxPreparedCount)
      if nil ~= Params then
        for _, Param in ipairs(Params) do
          self.OnAssetNeedPrepare:ExecuteIfBind(Param, ScenarioPrepareSet.PrepareType.Prepare)
        end
      end
      if nil ~= InstanceIDs then
        for _, InstanceID in ipairs(InstanceIDs) do
          self.onAssetNeedUnload:ExecuteIfBind(InstanceID)
        end
      end
    end
  end
end

function ScenarioPrepareManager:AddPrepare(ScenarioType, Params)
  local PrepareSet = self.PrepareQueues[ScenarioType]
  if nil == PrepareSet then
    self:_LogWarning(string.format("ScenarioPrepareManager:AddPrepare: ScenarioType not Exist, ScenarioType: %d ScenarioInstanceID: %d", ScenarioType, Params.ScenarioInstanceID))
    return false
  end
  local PrepareType = ScenarioPrepareSet.PrepareType.None
  if PrepareSet:GetMaxPreparedCount() <= 0 then
    PrepareType = ScenarioPrepareSet.PrepareType.Prepare
  else
    PrepareType = PrepareSet:Add(Params)
  end
  if PrepareType ~= ScenarioPrepareSet.PrepareType.None then
    self.OnAssetNeedPrepare:ExecuteIfBind(Params, PrepareType)
  end
  return PrepareType ~= ScenarioPrepareSet.PrepareType.None
end

function ScenarioPrepareManager:RemovePrepare(ScenarioType, ScenarioInstanceID)
  local PrepareSet = self.PrepareQueues[ScenarioType]
  if nil == PrepareSet then
    self:_LogWarning(string.format("ScenarioPrepareManager:RemovePrepare: ScenarioType not Exist, ScenarioType: %d ScenarioInstanceID: %d", ScenarioType or 0, ScenarioInstanceID or 0))
    return
  end
  local Params = PrepareSet:Remove(ScenarioInstanceID)
  if nil ~= Params and not self.bSysClearing then
    self.OnAssetNeedPrepare:ExecuteIfBind(Params, ScenarioPrepareSet.PrepareType.Prepare)
  end
end

function ScenarioPrepareManager:EmplaceSlot(ScenarioType, ScenarioInstanceID)
  if self.PlaySlots[ScenarioInstanceID] then
    return
  end
  local PrepareSet = self.PrepareQueues[ScenarioType]
  if nil == PrepareSet then
    return
  end
  if PrepareSet:GetMaxPreparedCount() <= 0 then
    return
  end
  if self.CurrentPlaySlotCount > self.MaxPlaySlotCount then
    self:_Log("ScenarioPrepareManager:EmplaceSlot: ScenarioType: " .. ScenarioType .. " ScenarioInstanceID: " .. ScenarioInstanceID .. " Reach the maximum number of slots.")
    return
  end
  self.PlaySlots[ScenarioInstanceID] = true
  self.CurrentPlaySlotCount = self.CurrentPlaySlotCount + 1
end

function ScenarioPrepareManager:RemoveSlot(ScenarioInstanceID)
  if not self.PlaySlots[ScenarioInstanceID] then
    return
  end
  self.PlaySlots[ScenarioInstanceID] = nil
  self.CurrentPlaySlotCount = self.CurrentPlaySlotCount - 1
end

function ScenarioPrepareManager:GetMaxPreparedCount(ScenarioType)
  local PrepareSet = self.PrepareQueues[ScenarioType]
  if nil == PrepareSet then
    self:_LogWarning("ScenarioPrepareManager:GetMaxPreparedCount: ScenarioType: " .. ScenarioType .. " not exist.")
    return 0
  end
  return PrepareSet:GetMaxPreparedCount()
end

function ScenarioPrepareManager:SetSysClearing(bSysClearing)
  self.bSysClearing = bSysClearing
end

function ScenarioPrepareManager:Clear()
  self.PlaySlots = {}
  self.CurrentPlaySlotCount = 0
  self.PrepareQueues = {}
  self.OnAssetNeedPrepare:UnBind()
  self.onAssetNeedUnload:UnBind()
end

function ScenarioPrepareManager:_Log(Content)
  if self.ScenarioModule.bEnableDebug then
    _SP.Logger.Log("[ScenarioPrepareManager ---]" .. Content)
  end
end

function ScenarioPrepareManager:_LogWarning(Content)
  _SP.Logger.LogWarn("[ScenarioPrepareManager ---]" .. Content)
end

function ScenarioPrepareManager:_LogError(Content)
  _SP.Logger.LogError("[ScenarioPrepareManager ---]" .. Content)
end

return ScenarioPrepareManager
