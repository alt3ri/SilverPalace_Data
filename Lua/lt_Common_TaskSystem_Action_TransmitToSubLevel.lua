local lt_Common_TaskSystem_Action_TransmitToSubLevel = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_TransmitToSubLevel:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_TransmitToSubLevel:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_TransmitToSubLevel:OnConstruct_CallFromBase Error client_param1")
  end
  self.MapID = math.floor(tonumber(ActionConfig.client_param1))
  if nil ~= ActionConfig.client_param2 then
    self.HoldMapID = math.floor(tonumber(ActionConfig.client_param2))
    if type(self.HoldMapID) == "number" then
      self.NeedHoldMap = true
    end
  else
    self.NeedHoldMap = false
  end
  if nil ~= ActionConfig.client_param3 then
    self.bUseBlackFadeIn = 1 == math.floor(tonumber(ActionConfig.client_param3))
  else
    self.bUseBlackFadeIn = false
  end
end

function lt_Common_TaskSystem_Action_TransmitToSubLevel:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_TransmitToSubLevel:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_TransmitToSubLevel:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_TransmitToSubLevel:StartAction_CallFromBase TargetLevel : %s ", tostring(self.MapID))
  local WorldRegion = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  if nil == WorldRegion then
    _SP.Logger.LogWarn("LuaEventCenter:SwitchMainLevel WorldRegionModule is nil")
    return
  end
  local CurrentMapID = WorldRegion:GetCurrentMapID()
  local CurrentWorldID = WorldRegion:GetCurrentWorldID()
  local TargetMapID = self.MapID
  local TargetWorldID = WorldRegion:GetWorldID(TargetMapID)
  if CurrentMapID == TargetMapID then
    _SP.Logger.LogWarn("LuaEventCenter:SwitchMainLevel CurrentMapID %s == TargetMapID %s, TransmitFail", tostring(CurrentMapID), tostring(TargetMapID))
    self:OnActionEnd_Base()
    return
  end
  if CurrentWorldID ~= TargetWorldID then
    WorldRegion:TravelToMap(TargetMapID)
    self:OnActionEnd_Base()
    return
  end
  self.TransmitModule = self.ParentSubModule:GetOtherSubModule("TransmitSystem")
  if nil == self.TransmitModule then
    _SP.Logger.LogWarn("LuaEventCenter:SwitchMainLevel TransmitSystem is nil")
    return
  end
  if self.NeedHoldMap == true then
    local SubLevelStreaming = self.ParentSubModule:GetOtherSubModule("SubLevelStreaming")
    if SubLevelStreaming then
      SubLevelStreaming:SetMapToHold(self.HoldMapID)
    end
  end
  self.TaskTransmitHandler = self.TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitFinished)
  local transmitOpts = {
    bPlayFadeIn = true,
    bUseBirdEffect = not self.bUseBlackFadeIn
  }
  self.TransmitModule:TransmitToSubLevelByMapID(TargetMapID, transmitOpts)
end

function lt_Common_TaskSystem_Action_TransmitToSubLevel:OnTransmitFinished(ArriveState, WaitState)
  if self.TaskTransmitHandler ~= nil and ArriveState == UE.ESPTransmitState.BeforeFadeOut then
    self:LevelActionLog("lt_Common_TaskSystem_Action_TransmitToSubLevel Transmit Finished")
    if nil ~= self.TransmitModule then
      self.TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.TaskTransmitHandler)
      self.TaskTransmitHandler = nil
    end
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_TransmitToSubLevel:OnUnInitialize_CallFromBase()
  self:LevelActionLog("lt_Common_TaskSystem_Action_TransmitToSubLevel OnUnInitialize_CallFromBase")
  if self.TaskTransmitHandler ~= nil and nil ~= self.TransmitModule then
    self.TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.TaskTransmitHandler)
    self.TaskTransmitHandler = nil
  end
  self.TransmitModule = nil
end

return lt_Common_TaskSystem_Action_TransmitToSubLevel
