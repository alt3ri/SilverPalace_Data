local lt_CSM_AUI_DynamicSlotWidget = {}
local NextInstanceID = 0

function lt_CSM_AUI_DynamicSlotWidget:OnConstruct(Host, UISystem)
  NextInstanceID = NextInstanceID + 1
  self._ParentSubModule = Host.ParentSubModule
  self._Host = Host
  self._UISystem = UISystem
  self._Tag = "ActivityDynamicSlotWidget"
  self._InstanceID = NextInstanceID
  self._Generation = 0
  self._Request = nil
  self._SlotName = nil
  self._bDisposed = false
end

function lt_CSM_AUI_DynamicSlotWidget:_GetSlot(SlotName)
  local Host = self._Host
  local WidgetBP = Host and Host.WidgetBP
  if not WidgetBP or not SlotName then
    return nil
  end
  return WidgetBP[SlotName] or WidgetBP:GetWidgetFromName(SlotName)
end

function lt_CSM_AUI_DynamicSlotWidget:_PrepareSlot(Slot)
  if Slot and Slot.ClearActive then
    Slot:ClearActive()
  end
end

function lt_CSM_AUI_DynamicSlotWidget:_OpenChildWidget(ControllerID)
  local Host = self._Host
  local ViewModel = Host and Host.ViewModel
  local Controller = ViewModel and ControllerID and ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if not Controller then
    return false
  end
  ViewModel:OpenWidgetByID(ControllerID)
  return Controller.bIsShow == true
end

function lt_CSM_AUI_DynamicSlotWidget:_CloseChildWidget(ControllerID)
  local Host = self._Host
  local ViewModel = Host and Host.ViewModel
  local Controller = ViewModel and ControllerID and ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if Controller and Controller.bIsShow then
    ViewModel:CloseWidgetByID(ControllerID)
  end
end

function lt_CSM_AUI_DynamicSlotWidget:_IsCurrent(Request)
  local Host = self._Host
  local UISystem = self._UISystem
  if not (not self._bDisposed and self._Request == Request and self._Generation == Request.Generation and Host and Host.bIsShow and UISystem) or not self:_GetSlot(Request.SlotName) then
    return false
  end
  local Identity, Path = UISystem:GetDynamicSlotWidgetInfo()
  return Path == Request.Path and Identity == Request.Identity
end

function lt_CSM_AUI_DynamicSlotWidget:_Release(Request)
  if Request.Status == "released" or Request.Status == "releasing" then
    return
  end
  Request.Status = "releasing"
  local ControllerID = Request.ControllerID
  if ControllerID then
    local Host = self._Host
    if Request.bMounted and Host then
      self:_CloseChildWidget(ControllerID)
      local Slot = self:_GetSlot(Request.SlotName)
      local Controller = Host.ViewModel and Host.ViewModel:GetWidgetLuaObjectByID(ControllerID)
      if Slot and Controller and Controller.WidgetBP and Host.WidgetBP then
        _SP.UIUtil.RemoveChildFromPanel(Slot, Controller.WidgetBP, ControllerID)
      end
    end
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
    Request.ControllerID = nil
  end
  Request.bMounted = nil
  if Request.HandleID and not Request.bHandleReleased then
    _SP.UIManager.UILoader:ReleaseLoadedAsset(Request.HandleID)
    Request.bHandleReleased = true
    Request.HandleID = nil
  end
  Request.Status = "released"
  if self._Request == Request then
    self._Request = nil
  end
end

function lt_CSM_AUI_DynamicSlotWidget:_Invalidate()
  self._Generation = self._Generation + 1
  local Request = self._Request
  self._Request = nil
  if not Request then
    return
  end
  if Request.Status == "creating" then
    Request.Status = "stale"
    return
  end
  self:_Release(Request)
end

function lt_CSM_AUI_DynamicSlotWidget:Set(Slot, WidgetPath)
  if self._bDisposed then
    return
  end
  local Host = self._Host
  local UISystem = self._UISystem
  local Identity, CurrentPath
  if UISystem then
    Identity, CurrentPath = UISystem:GetDynamicSlotWidgetInfo()
  end
  local Path = type(WidgetPath) == "string" and WidgetPath:match("%S") and WidgetPath or nil
  local SlotName = Slot and Slot:GetName() or nil
  local ResolvedSlot = self:_GetSlot(SlotName)
  local bNameMatches = not self._SlotName or self._SlotName == SlotName
  local bValidSlot = SlotName and bNameMatches and ResolvedSlot == Slot
  local Request = self._Request
  if Path and bValidSlot and Host.bIsShow and Path == CurrentPath and Request and Request.Identity == Identity and Request.Path == Path and (Request.Status == "loading" or Request.Status == "creating" or Request.Status == "ready") and self:_IsCurrent(Request) then
    return
  end
  self:_Invalidate()
  local Generation = self._Generation
  if bValidSlot then
    self._SlotName = self._SlotName or SlotName
    self:_PrepareSlot(Slot)
  end
  if self._bDisposed or self._Generation ~= Generation then
    return
  end
  if not Path or not Host.bIsShow then
    return
  end
  if not bValidSlot or Path ~= CurrentPath then
    _SP.Logger.LogWarn("[ActivityUIDynamicSlotWidget] slot/path not current Identity=%s Path=%s SlotName=%s NameMatches=%s SlotFound=%s SameSlot=%s CurrentPath=%s", tostring(Identity), Path, tostring(SlotName), tostring(bNameMatches), tostring(nil ~= ResolvedSlot), tostring(ResolvedSlot == Slot), tostring(CurrentPath))
    return
  end
  local LatestIdentity, LatestPath = UISystem:GetDynamicSlotWidgetInfo()
  if self:_GetSlot(SlotName) ~= Slot or LatestPath ~= Path or LatestIdentity ~= Identity then
    return
  end
  Request = {
    Identity = Identity,
    Path = Path,
    SlotName = SlotName,
    Generation = self._Generation,
    Status = "loading"
  }
  self._Request = Request
  local WidgetInfo = {
    WidgetName = "UMG_ActivityDynamicSlot_" .. tostring(self._InstanceID) .. "_" .. tostring(Request.Generation),
    WidgetPath = Path,
    WindowLayer = 0,
    ZOrder = 0
  }
  local Handles = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self._ParentSubModule, {WidgetInfo}, self._Tag, self, self._OnLoaded, Request)
  local HandleID = Handles and Handles[1] or nil
  if Request.Status == "released" then
    if HandleID and not Request.bHandleReleased then
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
      Request.bHandleReleased = true
    end
    return
  end
  Request.HandleID = Request.HandleID or HandleID
  if not Request.HandleID and Request.Status == "loading" then
    _SP.Logger.LogWarn("[ActivityUIDynamicSlotWidget] load not started Identity=%s Path=%s", tostring(Identity), Path)
    self:_Release(Request)
  end
end

function lt_CSM_AUI_DynamicSlotWidget:Clear()
  if not self._bDisposed then
    self:_Invalidate()
  end
end

function lt_CSM_AUI_DynamicSlotWidget:Dispose()
  if self._bDisposed then
    return
  end
  self:_Invalidate()
  self._bDisposed = true
  self._Host = nil
  self._ParentSubModule = nil
  self._UISystem = nil
  self._SlotName = nil
end

function lt_CSM_AUI_DynamicSlotWidget:_OnLoaded(HandleID, LoadedAssetList, Request)
  if Request.Status == "released" then
    if HandleID and not Request.bHandleReleased then
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
      Request.bHandleReleased = true
    end
    return
  end
  Request.HandleID = Request.HandleID or HandleID
  if not self:_IsCurrent(Request) then
    self:_Release(Request)
    return
  end
  if Request.Status ~= "loading" then
    return
  end
  if not (Request.HandleID == HandleID and LoadedAssetList) or not LoadedAssetList[1] then
    _SP.Logger.LogWarn("[ActivityUIDynamicSlotWidget] load failed Identity=%s Path=%s", tostring(Request.Identity), Request.Path)
    self:_Release(Request)
    return
  end
  Request.Status = "creating"
  local Host = self._Host
  local ControllerIDs = _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self._ParentSubModule, Host.ViewModelID, self, self._OnCreated, Request)
  local ControllerID = ControllerIDs and ControllerIDs[1] or nil
  if Request.Status == "creating" or Request.Status == "stale" then
    Request.ControllerID = Request.ControllerID or ControllerID
    if not Request.ControllerID then
      _SP.Logger.LogWarn("[ActivityUIDynamicSlotWidget] create not started Identity=%s Path=%s", tostring(Request.Identity), Request.Path)
      self:_Release(Request)
    end
  end
end

function lt_CSM_AUI_DynamicSlotWidget:_OnCreated(ControllerIDs, Request)
  if Request.Status == "released" then
    return
  end
  local ControllerID = ControllerIDs and ControllerIDs[1] or nil
  Request.ControllerID = ControllerID
  if not ControllerID then
    _SP.Logger.LogWarn("[ActivityUIDynamicSlotWidget] create failed Identity=%s Path=%s", tostring(Request.Identity), Request.Path)
    self:_Release(Request)
    return
  end
  if Request.Status ~= "creating" or not self:_IsCurrent(Request) then
    self:_Release(Request)
    return
  end
  local Host = self._Host
  local Slot = self:_GetSlot(Request.SlotName)
  local Controller = Host.ViewModel and Host.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  local ChildWidget = Controller and Controller.WidgetBP
  self:_PrepareSlot(Slot)
  if not self:_IsCurrent(Request) or self:_GetSlot(Request.SlotName) ~= Slot then
    self:_Release(Request)
    return
  end
  local AddedSlot = Slot and ChildWidget and Host.WidgetBP and _SP.UIUtil.AddChildToPanel(Slot, Host.WidgetBP, Host.ControllerID, ChildWidget, ControllerID)
  if not AddedSlot then
    _SP.Logger.LogWarn("[ActivityUIDynamicSlotWidget] attach failed Identity=%s Path=%s ControllerID=%s HasWidget=%s SlotChildren=%s", tostring(Request.Identity), Request.Path, tostring(ControllerID), tostring(nil ~= ChildWidget), tostring(Slot and Slot:GetChildrenCount()))
    self:_Release(Request)
    return
  end
  Request.bMounted = true
  if not self:_IsCurrent(Request) then
    self:_Release(Request)
    return
  end
  Request.Status = "ready"
  if not self:_OpenChildWidget(ControllerID) and Request.Status ~= "released" then
    _SP.Logger.LogWarn("[ActivityUIDynamicSlotWidget] open failed Identity=%s Path=%s ControllerID=%s", tostring(Request.Identity), Request.Path, tostring(ControllerID))
    self:_Release(Request)
  end
end

return lt_CSM_AUI_DynamicSlotWidget
