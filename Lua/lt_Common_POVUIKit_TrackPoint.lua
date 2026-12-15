local lt_Common_POVUIKit_TrackPoint = {}

function lt_Common_POVUIKit_TrackPoint:OnConstruct(ParentController, ParentTrackPanel)
  self.ParentController = ParentController
  self.ParentTrackPanel = ParentTrackPanel
  self.TrackPointInstanceMap = {}
  self.InteractionIDToTrackIDMap = {}
  self.PendingTrackPointParams = nil
  self.WidgetCreateHandle = nil
  self.Delegate_OnTrackPointCreated = _SP.DeclarationUtil.LuaDelegate()
end

function lt_Common_POVUIKit_TrackPoint:BatchCreate(TrackPointParamArray)
  if not TrackPointParamArray or 0 == #TrackPointParamArray then
    return
  end
  local POVUIKitSubModule = _SP.ModuleManager.CurrentModule.SubModules.POVUIKitSubModule
  if POVUIKitSubModule then
    local System = POVUIKitSubModule:GetSubModuleSystem("POVUIKitSystem")
    if System and not System:CanCreateTrackPoint(#TrackPointParamArray) then
      _SP.Logger.LogWarn("lt_Common_POVUIKit_TrackPoint:BatchCreate exceeds MaxTrackPointCount, count: %d", #TrackPointParamArray)
      return
    end
  end
  if self.ParentTrackPanel:IsTrackBoxReady() then
    self:StartCreateTrackPoints(TrackPointParamArray)
  else
    if self.PendingTrackPointParams then
      for _, Param in ipairs(TrackPointParamArray) do
        self.PendingTrackPointParams[#self.PendingTrackPointParams + 1] = Param
      end
    else
      self.PendingTrackPointParams = TrackPointParamArray
    end
    self.ParentTrackPanel:BindOnTrackBoxReady(self, self.OnTrackBoxReadyForPending)
  end
end

function lt_Common_POVUIKit_TrackPoint:OnTrackBoxReadyForPending()
  if self.PendingTrackPointParams then
    local PendingParams = self.PendingTrackPointParams
    self.PendingTrackPointParams = nil
    self:StartCreateTrackPoints(PendingParams)
  end
end

function lt_Common_POVUIKit_TrackPoint:Create(TrackPointParam)
  self:BatchCreate({TrackPointParam})
end

function lt_Common_POVUIKit_TrackPoint:StartCreateTrackPoints(TrackPointParamArray)
  local FirstParam = TrackPointParamArray[1]
  local WidgetInfoTbl = {
    {
      WidgetName = FirstParam.WidgetName,
      WindowLayer = FirstParam.WindowLayer or UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = FirstParam.WidgetPath,
      ZOrder = FirstParam.ZOrder or 0,
      LuaFile = FirstParam.LuaFile
    }
  }
  if self.WidgetCreateHandle then
    self.WidgetCreateHandle:ReleaseAll()
  end
  local ParentSubModule = self.ParentController.ParentSubModule
  self.WidgetCreateHandle = _SP.UIManager:RequestUILoadHandle(WidgetInfoTbl, ParentSubModule, FirstParam.WidgetName)
  self.WidgetCreateHandle:SetAutoInitializeController(false)
  self.WidgetCreateHandle:BindWidgetCreatedEvent(self, self.OnTrackPointWidgetCreated)
  self.WidgetCreateHandle:LoadWidget()
  for _, TrackPointParam in ipairs(TrackPointParamArray) do
    self.WidgetCreateHandle:CreateWidget(TrackPointParam)
  end
end

function lt_Common_POVUIKit_TrackPoint:OnTrackPointWidgetCreated(ControllerIDList, TrackPointParam)
  if not TrackPointParam then
    _SP.Logger.LogError("lt_Common_POVUIKit_TrackPoint:OnTrackPointWidgetCreated TrackPointParam is nil")
    return
  end
  local TrackBox = self.ParentTrackPanel:GetTrackBox()
  if not TrackBox then
    _SP.Logger.LogError("lt_Common_POVUIKit_TrackPoint:OnTrackPointWidgetCreated TrackBox is nil")
    return
  end
  local ViewModel = self.ParentController.ViewModel
  for _, ControllerId in pairs(ControllerIDList) do
    local WidgetBP = ViewModel:GetWidgetBlueprintObjectByID(ControllerId)
    local Controller = ViewModel:GetWidgetLuaObjectByID(ControllerId)
    if not WidgetBP then
      _SP.Logger.LogError("lt_Common_POVUIKit_TrackPoint:OnTrackPointWidgetCreated WidgetBP is nil for ControllerID: %d", ControllerId)
    else
      local WorldLocation = TrackPointParam.WorldLocation or UE.FVector(0, 0, 0)
      local PivotX = 0.5
      local PivotY = 0.5
      local OffsetX = 0
      local OffsetY = 0
      local ZOrder = TrackPointParam.ZOrder or 0
      local bHoldOnBorder = false
      local bShowInView = true
      local TrackID = TrackBox:AddTrackByWidget_CPP(WidgetBP, WorldLocation.X, WorldLocation.Y, WorldLocation.Z, PivotX, PivotY, OffsetX, OffsetY, ZOrder, bHoldOnBorder, bShowInView)
      local Instance = {
        TrackID = TrackID,
        ControllerID = ControllerId,
        WidgetBP = WidgetBP,
        Controller = Controller,
        WorldLocation = WorldLocation,
        InteractionID = TrackPointParam.InteractionID,
        InteractionButton = TrackPointParam.InteractionButton,
        TrackPointParam = TrackPointParam
      }
      self.TrackPointInstanceMap[TrackID] = Instance
      if Instance.InteractionID ~= nil then
        self.InteractionIDToTrackIDMap[Instance.InteractionID] = TrackID
      end
      if Controller then
        Controller:SetWidgetBP(WidgetBP, TrackID, TrackPointParam)
      end
      ViewModel:OpenWidgetByID(ControllerId)
      local POVUIKitSubModule = _SP.ModuleManager.CurrentModule.SubModules.POVUIKitSubModule
      if POVUIKitSubModule then
        local System = POVUIKitSubModule:GetSubModuleSystem("POVUIKitSystem")
        if System then
          System:AddTrackPointCount(1)
          System:RegisterTrackPoint(TrackID, Instance)
        end
      end
      self.Delegate_OnTrackPointCreated:ExecuteIfBind(TrackID, Instance)
    end
  end
end

function lt_Common_POVUIKit_TrackPoint:GetInstanceByTrackID(TrackID)
  return self.TrackPointInstanceMap[TrackID]
end

function lt_Common_POVUIKit_TrackPoint:GetInstanceByInteractionID(InteractionID)
  local TrackID = self.InteractionIDToTrackIDMap[InteractionID]
  if TrackID then
    return self.TrackPointInstanceMap[TrackID]
  end
  return nil
end

function lt_Common_POVUIKit_TrackPoint:GetAllInstances()
  return self.TrackPointInstanceMap
end

function lt_Common_POVUIKit_TrackPoint:RemoveByTrackID(TrackID)
  local Instance = self.TrackPointInstanceMap[TrackID]
  if not Instance then
    return
  end
  local bWidgetValid = Instance.WidgetBP and Instance.WidgetBP:IsValid()
  local TrackBox = self.ParentTrackPanel:GetTrackBox()
  if TrackBox then
    if bWidgetValid and TrackBox:GetNodeById(TrackID) then
      TrackBox:RemoveTrackWidgetByID_CPP(TrackID)
    else
      _SP.Logger.Log("lt_Common_POVUIKit_TrackPoint:RemoveByTrackID skip TrackBox remove TrackID: %s, bWidgetValid: %s", tostring(TrackID), tostring(bWidgetValid))
    end
  end
  local ViewModel = self.ParentController.ViewModel
  if bWidgetValid and ViewModel then
    ViewModel:CloseWidgetByID(Instance.ControllerID)
  end
  if bWidgetValid and self.WidgetCreateHandle then
    self.WidgetCreateHandle:DestroyWidget(Instance.ControllerID)
  end
  if Instance.InteractionID ~= nil then
    self.InteractionIDToTrackIDMap[Instance.InteractionID] = nil
  end
  self.TrackPointInstanceMap[TrackID] = nil
  local POVUIKitSubModule = _SP.ModuleManager.CurrentModule.SubModules.POVUIKitSubModule
  if POVUIKitSubModule then
    local System = POVUIKitSubModule:GetSubModuleSystem("POVUIKitSystem")
    if System then
      System:SubTrackPointCount(1)
      System:UnRegisterTrackPoint(TrackID)
    end
  end
end

function lt_Common_POVUIKit_TrackPoint:RemoveByInteractionID(InteractionID)
  local TrackID = self.InteractionIDToTrackIDMap[InteractionID]
  if TrackID then
    self:RemoveByTrackID(TrackID)
  end
end

function lt_Common_POVUIKit_TrackPoint:RemoveAll()
  local TrackIDsToRemove = {}
  for TrackID, _ in pairs(self.TrackPointInstanceMap) do
    TrackIDsToRemove[#TrackIDsToRemove + 1] = TrackID
  end
  for _, TrackID in ipairs(TrackIDsToRemove) do
    self:RemoveByTrackID(TrackID)
  end
end

function lt_Common_POVUIKit_TrackPoint:BindOnTrackPointCreated(LuaObject, Callback)
  self.Delegate_OnTrackPointCreated:Bind(LuaObject, Callback)
end

function lt_Common_POVUIKit_TrackPoint:UnBindOnTrackPointCreated()
  self.Delegate_OnTrackPointCreated:UnBind()
end

function lt_Common_POVUIKit_TrackPoint:OnDestruct()
  self:RemoveAll()
  if self.WidgetCreateHandle then
    self.WidgetCreateHandle:ReleaseAll()
    self.WidgetCreateHandle = nil
  end
  self.Delegate_OnTrackPointCreated:UnBind()
  self.ParentTrackPanel:UnBindOnTrackBoxReady()
  self.TrackPointInstanceMap = {}
  self.InteractionIDToTrackIDMap = {}
  self.PendingTrackPointParams = nil
  self.ParentController = nil
  self.ParentTrackPanel = nil
end

return lt_Common_POVUIKit_TrackPoint
