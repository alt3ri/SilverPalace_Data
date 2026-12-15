local SM_Common_HouseRegion = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_HouseRegion.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_HouseRegion/SMC_Common_HouseRegion"):New()
SM_Common_HouseRegion.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_HouseRegion/SL_Common_HouseRegion"):New()

function SM_Common_HouseRegion:OnConstruct(MainModuleConfig)
end

function SM_Common_HouseRegion:OnInitialize(MainModuleConfig)
end

function SM_Common_HouseRegion:OnUnInitialize()
end

function SM_Common_HouseRegion:IsPauseTypeEnabled(PauseType)
  local PauseTypes = self.SubModuleConfig.PauseTypes
  return nil ~= PauseTypes and true == PauseTypes[PauseType]
end

function SM_Common_HouseRegion:ApplyGlobalPauseToSubSystems(bIsPause)
  for _, SubSystem in pairs(self.SubSystems) do
    if SubSystem.SetGlobalPause ~= nil then
      SubSystem:SetGlobalPause(bIsPause)
    end
  end
end

function SM_Common_HouseRegion:EnterPause(PauseType)
  if self.bGlobalPaused == true or not self:IsPauseTypeEnabled(PauseType) then
    return
  end
  self.bGlobalPaused = true
  self:ApplyGlobalPauseToSubSystems(true)
end

function SM_Common_HouseRegion:ExitPause(PauseType)
  if self.bGlobalPaused ~= true or not self:IsPauseTypeEnabled(PauseType) then
    return
  end
  for Type in pairs(self.SubModuleConfig.PauseTypes) do
    if self:IsGlobalSystemPauseActive(Type) then
      return
    end
  end
  self.bGlobalPaused = nil
  self:ApplyGlobalPauseToSubSystems(false)
end

function SM_Common_HouseRegion:GetHouseLocation(HouseId)
  return self.SubSystems.HouseContainerSystem:GetHouseLocation(HouseId)
end

function SM_Common_HouseRegion:GetFocusHouseID()
  return self.SubSystems.HouseContainerSystem:GetFocusHouseID()
end

function SM_Common_HouseRegion:StartBuyHouse(HouseID)
  self.SubSystems.HouseContainerSystem:StartBuyHouse(HouseID)
end

function SM_Common_HouseRegion:FinishBuyHouse()
  self.SubSystems.HouseContainerSystem:FinishBuyHouse()
end

function SM_Common_HouseRegion:StartOpening(InteractingObjectInstanceID, OpenedFinishCallback)
  return self.SubSystems.HouseContainerSystem:StartOpening(InteractingObjectInstanceID, OpenedFinishCallback)
end

function SM_Common_HouseRegion:IsPurchasing()
  return self.SubSystems.HouseContainerSystem:IsPurchasing()
end

function SM_Common_HouseRegion:SetNavPoint(HouseID)
  self.SubSystems.HouseRegionNavSystem:SetNavPoint(HouseID)
end

function SM_Common_HouseRegion:RemoveNavPoint(HouseID)
  self.SubSystems.HouseRegionNavSystem:RemoveNavPoint(HouseID)
end

function SM_Common_HouseRegion:SetSurroundHouseTrackedTag(HouseID)
  self.SubSystems.HouseRegionNavSystem:SetSurroundHouseTrackedTag(HouseID)
end

function SM_Common_HouseRegion:RemoveSurroundHouseTrackedTag(HouseID)
  self.SubSystems.HouseRegionNavSystem:RemoveSurroundHouseTrackedTag(HouseID)
end

function SM_Common_HouseRegion:RegisterToMap(HouseID)
  self.SubSystems.HouseRegionNavSystem:RegisterToMap(HouseID)
end

function SM_Common_HouseRegion:RegisterHouseSubStateChangedEvent(LuaObject, LuaCallback)
  return self.SubSystems.HouseContainerSystem.OnHouseSubStateChanged:Register(LuaObject, LuaCallback)
end

function SM_Common_HouseRegion:UnregisterHouseSubStateChangedEvent(BindID)
  self.SubSystems.HouseContainerSystem.OnHouseSubStateChanged:UnRegister(BindID)
end

function SM_Common_HouseRegion:GetHouseSubState(InHouseID)
  return self.SubSystems.HouseContainerSystem:GetHouseSubState(InHouseID)
end

function SM_Common_HouseRegion:RegisterHouseObserveUILaunchedEvent(LuaObject, LuaCallback)
  return self.SubSystems.HouseContainerSystem.OnHouseObserveUILaunched:Register(LuaObject, LuaCallback)
end

function SM_Common_HouseRegion:UnregisterHouseObserveUILaunchedEvent(BindID)
  self.SubSystems.HouseContainerSystem.OnHouseObserveUILaunched:UnRegister(BindID)
end

function SM_Common_HouseRegion:TrackHouseObserve(HouseId, HouseType)
  local HouseSubModule = self:GetOtherSubModule("House")
  if not HouseSubModule then
    _SP.Logger.LogWarn("SM_Common_HouseRegion:TrackHouseObserve HouseSubModule is nil, HouseId: %s", tostring(HouseId))
    return
  end
  local Status = self.SubModuleConfig.EHouseObserveStatus
  local ObserveStatus
  if HouseSubModule:IsOwnedHouse(HouseId) then
    ObserveStatus = Status.Owned
  elseif HouseSubModule:IsSatisfyHouseBuyPrice(HouseId) then
    ObserveStatus = Status.EnoughCurrency
  else
    ObserveStatus = Status.NotEnoughCurrency
  end
  local HouseSceneID = HouseSubModule:GetHouseMapID(HouseId)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.system_level = tonumber(HouseSubModule:GetCurrentGrade())
  event_data.house_scene_id = tonumber(HouseSceneID)
  event_data.house_id = tonumber(HouseId)
  event_data.house_type = tostring(HouseType)
  event_data.observe_status = ObserveStatus
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.HouseSystem, config.SubCategoryType.Click_House_Observe, event_data)
end

return SM_Common_HouseRegion
