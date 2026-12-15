local lt_Common_POVUIKit_TrackPanel = {}

function lt_Common_POVUIKit_TrackPanel:OnConstruct(TrackPanelParams)
  self.ParentController = TrackPanelParams.ParentController
  self.ParentControllerWidgetBP = TrackPanelParams.ParentControllerWidgetBP
  self.NamedSlotName = TrackPanelParams.NamedSlot
  self.WidgetName = TrackPanelParams.WidgetName
  self.TrackPanelWidget = nil
  self.TrackBox = nil
  self.bTrackBoxReady = false
  self.PanelKey = self.WidgetName
  self.ControllerID = nil
  self.Delegate_OnTrackBoxReady = _SP.DeclarationUtil.LuaDelegate()
  local WidgetInfoTbl = {
    {
      WidgetName = TrackPanelParams.WidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = TrackPanelParams.WidgetPath,
      ZOrder = 0,
      LuaFile = nil
    }
  }
  local ParentSubModule = self.ParentController.ParentSubModule
  self.WidgetCreateHandle = _SP.UIManager:RequestUILoadHandle(WidgetInfoTbl, ParentSubModule, self.WidgetName)
  self.WidgetCreateHandle:BindWidgetCreatedEvent(self, self.OnTrackPanelWidgetCreated)
  self.WidgetCreateHandle:LoadWidget()
  self.WidgetCreateHandle:CreateWidget()
end

function lt_Common_POVUIKit_TrackPanel:OnTrackPanelWidgetCreated(ControllerIDList)
  local ViewModel = self.ParentController.ViewModel
  for _, ControllerId in pairs(ControllerIDList) do
    self.ControllerID = ControllerId
    self.TrackPanelWidget = ViewModel:GetWidgetBlueprintObjectByID(ControllerId)
    break
  end
  if not self.TrackPanelWidget then
    _SP.Logger.LogError("lt_Common_POVUIKit_TrackPanel:OnTrackPanelWidgetCreated TrackPanelWidget is nil")
    return
  end
  self.TrackBox = self.TrackPanelWidget.TrackBox_TrackMain
  local NamedSlot = self.ParentControllerWidgetBP[self.NamedSlotName]
  if NamedSlot then
    _SP.UIUtil.AddChildToPanel(NamedSlot, self.ParentControllerWidgetBP, self.ParentController.ControllerID, self.TrackPanelWidget, self.ControllerID)
  else
    _SP.Logger.LogError("lt_Common_POVUIKit_TrackPanel:OnTrackPanelWidgetCreated NamedSlot %s not found", self.NamedSlotName)
  end
  local ViewModel = self.ParentController.ViewModel
  ViewModel:OpenWidgetByID(self.ControllerID)
  self.bTrackBoxReady = true
  local POVUIKitSubModule = _SP.ModuleManager.CurrentModule.SubModules.POVUIKitSubModule
  if POVUIKitSubModule then
    local System = POVUIKitSubModule:GetSubModuleSystem("POVUIKitSystem")
    if System then
      System:RegisterTrackPanel(self.PanelKey, self)
    end
  end
  self.Delegate_OnTrackBoxReady:ExecuteIfBind()
end

function lt_Common_POVUIKit_TrackPanel:IsTrackBoxReady()
  return self.bTrackBoxReady
end

function lt_Common_POVUIKit_TrackPanel:GetTrackBox()
  return self.TrackBox
end

function lt_Common_POVUIKit_TrackPanel:GetPanelKey()
  return self.PanelKey
end

function lt_Common_POVUIKit_TrackPanel:BindOnTrackBoxReady(LuaObject, Callback)
  self.Delegate_OnTrackBoxReady:Bind(LuaObject, Callback)
end

function lt_Common_POVUIKit_TrackPanel:UnBindOnTrackBoxReady()
  self.Delegate_OnTrackBoxReady:UnBind()
end

function lt_Common_POVUIKit_TrackPanel:RemoveTrackPointByID(TrackID)
  if not self.TrackBox then
    _SP.Logger.LogError("lt_Common_POVUIKit_TrackPanel:RemoveTrackPointByID TrackBox is nil")
    return
  end
  self.TrackBox:RemoveTrackWidgetByID_CPP(TrackID)
end

function lt_Common_POVUIKit_TrackPanel:UpdateWorldLocationByTrackID(TrackID, WorldLocation)
  if not self.TrackBox then
    return
  end
  self.TrackBox:UpdateWorldById_CPP(TrackID, WorldLocation.X, WorldLocation.Y, WorldLocation.Z)
end

function lt_Common_POVUIKit_TrackPanel:UpdateLocationOffsetByTrackID(TrackID, OffsetX, OffsetY, OffsetZ)
  if not self.TrackBox then
    return
  end
  self.TrackBox:UpdateLocationOffset_CPP(TrackID, OffsetX, OffsetY, OffsetZ)
end

function lt_Common_POVUIKit_TrackPanel:SetTrackZOrderByTrackID(TrackID, ZOrder)
  if not self.TrackBox then
    return
  end
  self.TrackBox:SetTrackZOrder_CPP(TrackID, ZOrder)
end

function lt_Common_POVUIKit_TrackPanel:OnDestruct()
  local POVUIKitSubModule = _SP.ModuleManager.CurrentModule.SubModules.POVUIKitSubModule
  if POVUIKitSubModule then
    local System = POVUIKitSubModule:GetSubModuleSystem("POVUIKitSystem")
    if System then
      System:UnRegisterTrackPanel(self.PanelKey)
    end
  end
  if self.WidgetCreateHandle then
    self.WidgetCreateHandle:ReleaseAll()
    self.WidgetCreateHandle = nil
  end
  self.Delegate_OnTrackBoxReady:UnBind()
  self.TrackBox = nil
  self.TrackPanelWidget = nil
  self.ParentController = nil
  self.ParentControllerWidgetBP = nil
  self.bTrackBoxReady = false
end

return lt_Common_POVUIKit_TrackPanel
