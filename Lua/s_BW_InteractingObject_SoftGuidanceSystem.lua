local s_BW_InteractingObject_SoftGuidanceSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LOG_TAG = "[IO] Soft guidance system | "

function s_BW_InteractingObject_SoftGuidanceSystem:OnConstruct(WaitingList)
  self.SoftGuidanceTable = {}
  self.OnSoftGuidanceChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_BW_InteractingObject_SoftGuidanceSystem:OnUnInitialize()
  local NavModule = self:GetNavModule()
  if NavModule then
    local NavType = _SP.DataManager.DataEnumTypeConfig.NavType.InteractingSoftGuidence
    for InteractingInstanceID, _ in pairs(self.SoftGuidanceTable) do
      self.SoftGuidanceTable[InteractingInstanceID] = nil
      NavModule:RemoveNavigationPoint(NavType, InteractingInstanceID)
    end
  else
    self.SoftGuidanceTable = {}
  end
  self.NavModule = nil
end

function s_BW_InteractingObject_SoftGuidanceSystem:SetSoftGuidance(InteractingInstanceID, State, AnchorWorldLocation)
  local GuidanceState = self.SubModuleConfig.SoftGuidanceState
  local Entry = self.SoftGuidanceTable[InteractingInstanceID]
  if State == GuidanceState.Hidden then
    if nil ~= Entry then
      self.SoftGuidanceTable[InteractingInstanceID] = nil
      self:RemoveSoftGuidanceNavPoint(InteractingInstanceID)
      self.OnSoftGuidanceChanged:Broadcast(InteractingInstanceID, State)
    end
    return
  end
  if nil == AnchorWorldLocation then
    return
  end
  local bStateChanged = nil == Entry or Entry.State ~= State
  local bAnchorChanged = nil ~= Entry and (Entry.AnchorX ~= AnchorWorldLocation.X or Entry.AnchorY ~= AnchorWorldLocation.Y or Entry.AnchorZ ~= AnchorWorldLocation.Z)
  if not bStateChanged and not bAnchorChanged then
    return
  end
  local NavModule = self:GetNavModule()
  if nil == NavModule then
    _SP.Logger.LogWarn(LOG_TAG .. "Set soft guidance | NavigationSubModule is nil, InstanceID:%s", tostring(InteractingInstanceID))
    return
  end
  local NavParam = NavModule:GetNavParam()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  NavParam.WorldID = WorldRegionModule and WorldRegionModule:GetCurrentWorldID() or 0
  NavParam.LocationX = AnchorWorldLocation.X
  NavParam.LocationY = AnchorWorldLocation.Y
  NavParam.LocationZ = AnchorWorldLocation.Z
  NavParam.bAutoExitNav = false
  NavParam.bTrackOnBorder = false
  NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.InteractingSoftGuidence, InteractingInstanceID, NavParam)
  if nil == Entry then
    Entry = {
      State = State,
      AnchorX = AnchorWorldLocation.X,
      AnchorY = AnchorWorldLocation.Y,
      AnchorZ = AnchorWorldLocation.Z
    }
    self.SoftGuidanceTable[InteractingInstanceID] = Entry
  else
    Entry.State = State
    Entry.AnchorX = AnchorWorldLocation.X
    Entry.AnchorY = AnchorWorldLocation.Y
    Entry.AnchorZ = AnchorWorldLocation.Z
  end
  if bStateChanged then
    _SP.Logger.Log(LOG_TAG .. "Set soft guidance | InstanceID:%s State:%s", tostring(InteractingInstanceID), tostring(State))
  end
  self.OnSoftGuidanceChanged:Broadcast(InteractingInstanceID, State)
end

function s_BW_InteractingObject_SoftGuidanceSystem:GetSoftGuidanceState(InteractingInstanceID)
  local Entry = self.SoftGuidanceTable[InteractingInstanceID]
  if nil ~= Entry then
    return Entry.State
  end
  return self.SubModuleConfig.SoftGuidanceState.Hidden
end

function s_BW_InteractingObject_SoftGuidanceSystem:RemoveSoftGuidanceNavPoint(InteractingInstanceID)
  local NavModule = self:GetNavModule()
  if nil == NavModule then
    return
  end
  NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.InteractingSoftGuidence, InteractingInstanceID)
end

function s_BW_InteractingObject_SoftGuidanceSystem:GetNavModule()
  if self.NavModule == nil then
    self.NavModule = self:GetOtherSubModule("NavigationSubModule")
  end
  return self.NavModule
end

function s_BW_InteractingObject_SoftGuidanceSystem:RegisterSoftGuidanceStateChange(luaobject, callback, ...)
  if self.OnSoftGuidanceChanged ~= nil then
    return self.OnSoftGuidanceChanged:Register(luaobject, callback, ...)
  end
  return nil
end

function s_BW_InteractingObject_SoftGuidanceSystem:UnRegisterSoftGuidanceStateChange(BindID)
  if self.OnSoftGuidanceChanged ~= nil then
    self.OnSoftGuidanceChanged:UnRegister(BindID)
  end
end

return s_BW_InteractingObject_SoftGuidanceSystem
