local c_UMG_Navigation_TrackPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Navigation_TrackPanel:OnInitialize()
  self.NavigationTrackManager = self.ParentSubModule:GetSubModuleSystem("NavigationTrackManager")
  self.NavigationUISys = self.ParentSubModule:GetSubModuleSystem("NavigationUISystem")
  if self.NavigationTrackManager == nil then
    _SP.Logger.LogError("c_UMG_Navigation_TrackPanel:OnInitialize NavigationTrackManager is nil !")
  end
  self.TrackControllerIDToTrackIDMap = {}
  if self.NavigationTrackManager then
    self.NavigationTrackManager.Delegate_OnNavigationTrackCreated_ReleaseToTrackPanel:Bind(self, self.OnNavigationTrackReleaseToTrackPanel)
  end
  local NavSubModule = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule
  if NavSubModule then
    self.NavSys = NavSubModule:GetSubModuleSystem("Navigation")
  end
  if self.NavSys and self.WidgetBP.TrackBox_TrackMain then
    local LongAxisRatio = self.WidgetBP.TrackBox_TrackMain.LongAxisRatio
    local MinorAxisRatio = self.WidgetBP.TrackBox_TrackMain.MinorAxisRatio
    local YOffset = self.WidgetBP.TrackBox_TrackMain.YOffset
    self.NavSys:SetStyleParams(LongAxisRatio, MinorAxisRatio, YOffset)
  end
end

function c_UMG_Navigation_TrackPanel:OnUnInitialize()
  if self.NavigationTrackManager then
    self.NavigationTrackManager.Delegate_OnNavigationTrackCreated_ReleaseToTrackPanel:UnBind()
  end
end

function c_UMG_Navigation_TrackPanel:OnShow()
end

function c_UMG_Navigation_TrackPanel:OnHidden()
end

function c_UMG_Navigation_TrackPanel:OnNavigationTrackReleaseToTrackPanel(ControllerID, ...)
  local WidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
  self.TrackControllerIDToTrackIDMap[ControllerID] = self.WidgetBP.TrackBox_TrackMain:AddTrackByWidget_CPP(WidgetBP, ...)
  self.NavigationTrackManager:SetTrackControllerIDToTrackIDMap(self.TrackControllerIDToTrackIDMap)
  self.ViewModel:OpenWidgetByID(ControllerID)
  local OffsetLocationX = select(11, ...) or 0
  local OffsetLocationY = select(12, ...) or 0
  local OffsetLocationZ = select(13, ...) or 0
  self.WidgetBP.TrackBox_TrackMain:UpdateLocationOffset_CPP(self.TrackControllerIDToTrackIDMap[ControllerID], OffsetLocationX, OffsetLocationY, OffsetLocationZ)
end

function c_UMG_Navigation_TrackPanel:OnNavigationTrackCreated(ControllerID, ...)
  local WidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
  local NavType = select(14, ...)
  local PointID = select(15, ...)
  local FunctionConsumerType = select(16, ...)
  local ConsumerID = select(17, ...)
  local SocketName = select(18, ...)
  local StyleTypeID = select(19, ...)
  local bAddToTrackPanelRightNow = select(20, ...)
  if bAddToTrackPanelRightNow then
    if not WidgetBP or not WidgetBP:IsValid() then
      _SP.Logger.LogWarn("c_UMG_Navigation_TrackPanel:OnNavigationTrackCreated WidgetBP is nil or invalid ! ControllerID: %d", ControllerID)
      return
    end
    self.TrackControllerIDToTrackIDMap[ControllerID] = self.WidgetBP.TrackBox_TrackMain:AddTrackByWidget_CPP(WidgetBP, ...)
    self.NavigationTrackManager:SetTrackControllerIDToTrackIDMap(self.TrackControllerIDToTrackIDMap)
    self:OpenTrackWidget(ControllerID)
    if WidgetBP.RootPanel then
      WidgetBP.RootPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.NavigationTrackManager.TrackControllerIDToTrackIDMap[ControllerID] then
      local CurViewModel = self.ParentSubModule:GetViewModel()
      if CurViewModel then
        local WidgetController = CurViewModel:GetWidgetLuaObjectByID(ControllerID)
        if WidgetController then
          WidgetController:OnPreInitialize(NavType, PointID, self.NavigationTrackManager.TrackControllerIDToTrackIDMap[ControllerID], FunctionConsumerType, ConsumerID, SocketName)
          WidgetController:OnInitialize()
        end
      end
    end
    local OffsetLocationX = select(11, ...) or 0
    local OffsetLocationY = select(12, ...) or 0
    local OffsetLocationZ = select(13, ...) or 0
    self.WidgetBP.TrackBox_TrackMain:UpdateLocationOffset_CPP(self.TrackControllerIDToTrackIDMap[ControllerID], OffsetLocationX, OffsetLocationY, OffsetLocationZ)
  else
    local CurViewModel = self.ParentSubModule:GetViewModel()
    if CurViewModel then
      local WidgetController = CurViewModel:GetWidgetLuaObjectByID(ControllerID)
      if WidgetController then
        WidgetController:OnPreInitialize(NavType, PointID, -1, FunctionConsumerType, ConsumerID, SocketName)
        WidgetController:OnInitialize()
      end
    end
    self.NavigationTrackManager:NotAddToTrackPanelRightNow(ControllerID, StyleTypeID)
  end
end

function c_UMG_Navigation_TrackPanel:OpenTrackWidget(ControllerID)
  local WidgetLuaObject = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if not WidgetLuaObject then
    _SP.Logger.LogError("c_UMG_Navigation_TrackPanel:OpenTrackWidget WidgetLuaObject is nil ! ControllerID: %d", ControllerID)
    return
  end
  local WidgetBP = WidgetLuaObject.WidgetBP
  UE.USPUIFunctionLibrary.SetWidgetVisibility(WidgetBP, UE.ESlateVisibility.SelfHitTestInvisible)
  if WidgetBP.Common_In then
    WidgetBP:PlayAnimation(WidgetBP.Common_In)
  end
  WidgetLuaObject:OnShow()
end

function c_UMG_Navigation_TrackPanel:CloseTrackWidget(ControllerID)
  local WidgetLuaObject = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if not WidgetLuaObject then
    _SP.Logger.LogError("c_UMG_Navigation_TrackPanel:CloseTrackWidget WidgetLuaObject is nil ! ControllerID: %d", ControllerID)
    return
  end
  local WidgetBP = WidgetLuaObject.WidgetBP
  WidgetLuaObject:OnHidden()
  UE.USPUIFunctionLibrary.SetWidgetVisibility(WidgetBP, UE.ESlateVisibility.Collapsed)
end

function c_UMG_Navigation_TrackPanel:OnNavigationTrackDestroyed(ControllerID)
  if self.TrackControllerIDToTrackIDMap[ControllerID] then
    local RemoveTrackID = self.TrackControllerIDToTrackIDMap[ControllerID]
    self:CloseTrackWidget(ControllerID)
    self.WidgetBP.TrackBox_TrackMain:RemoveTrackWidgetByID_CPP(RemoveTrackID)
    self.TrackControllerIDToTrackIDMap[ControllerID] = nil
  end
end

function c_UMG_Navigation_TrackPanel:OnNavigationUpdateWorldLocationByControllerId(ControllerID, WorldLocationX, WorldLocationY, WorldLocationZ)
  if self.TrackControllerIDToTrackIDMap[ControllerID] then
    local TrackID = self.TrackControllerIDToTrackIDMap[ControllerID]
    self.WidgetBP.TrackBox_TrackMain:UpdateWorldById_CPP(TrackID, WorldLocationX, WorldLocationY, WorldLocationZ)
  end
end

function c_UMG_Navigation_TrackPanel:SetTrackZOrderByControllerId(ControllerID, InZOrder)
  if self.TrackControllerIDToTrackIDMap[ControllerID] then
    local TrackID = self.TrackControllerIDToTrackIDMap[ControllerID]
    self.WidgetBP.TrackBox_TrackMain:SetTrackZOrder_CPP(TrackID, InZOrder)
  end
end

return c_UMG_Navigation_TrackPanel
