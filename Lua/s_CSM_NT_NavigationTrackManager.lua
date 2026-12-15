local s_CSM_NT_NavigationTrackManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TempVar = {}

function s_CSM_NT_NavigationTrackManager:OnConstruct(waitingList)
  self.PreTrackStyleTbl = {}
  self.TrackControllerIDToTrackIDMap = {}
  self.PendingDeadEyeDestroyIDs = {}
  self.Delegate_OnNavigationTrackCreated = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnNavigationTrackCreated_NotAddToTrackPanelRightNow = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnNavigationTrackCreated_ReleaseToTrackPanel = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_NT_NavigationTrackManager:OnInitialize(waitingList)
  local TrackStyleConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TrackStyleTable)
  if TrackStyleConfig then
    for ID, v in pairs(TrackStyleConfig) do
      self:PrepareTrackStyle(ID)
    end
  end
end

function s_CSM_NT_NavigationTrackManager:OnInitializeNetworkData(waitingList)
end

function s_CSM_NT_NavigationTrackManager:OnActive()
end

function s_CSM_NT_NavigationTrackManager:OnClear()
  self.ControllerIDTable = nil
end

function s_CSM_NT_NavigationTrackManager:OnUnInitialize()
  self.PendingDeadEyeDestroyIDs = {}
  for _, TrackStyleInfo in pairs(self.PreTrackStyleTbl or {}) do
    for _, HandleID in pairs(TrackStyleInfo.HandleIDList or {}) do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
    end
  end
  self.PreTrackStyleTbl = {}
end

function s_CSM_NT_NavigationTrackManager:SetTrackControllerIDToTrackIDMap(InTrackIDTable)
  self.TrackControllerIDToTrackIDMap = InTrackIDTable
end

function s_CSM_NT_NavigationTrackManager:PrepareTrackStyle(StyleTypeID)
  if self.PreTrackStyleTbl[StyleTypeID] ~= nil then
    _SP.Logger.LogWarn("s_CSM_NT_NavigationTrackManager:PrepareTrackStyle StyleTypeID : %s already exist", tostring(StyleTypeID))
    return
  end
  local TrackStyleConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TrackStyleTable, StyleTypeID)
  if nil == TrackStyleConfig then
    _SP.Logger.LogCfgError("C_TrackStyleTable", StyleTypeID, nil, "s_CSM_NT_NavigationTrackManager:PrepareTrackStyle StyleTypeID : %s not exist in config", tostring(StyleTypeID))
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_NT_NavigationTrackManager:PrepareTrackStyle StyleTypeID : %s", StyleTypeID)
  self.PreTrackStyleTbl[StyleTypeID] = {
    WidgetName = tostring(StyleTypeID),
    WindowLayer = 1,
    WidgetPath = TrackStyleConfig.WidgetPath,
    ZOrder = TrackStyleConfig.ZOrder,
    LuaFile = TrackStyleConfig.ControllerPath,
    SystemName = TrackStyleConfig.SystemName,
    OffsetPosition = TrackStyleConfig.OffsetPosition,
    OffsetLocation = TrackStyleConfig.OffsetLocation,
    bHoldOnBorder = TrackStyleConfig.bHoldOnBorder,
    bAddToTrackPanelRightNow = TrackStyleConfig.bAddToTrackPanelRightNow,
    bLoadFinish = false,
    Pivot_X = TrackStyleConfig.Pivot_X,
    Pivot_Y = TrackStyleConfig.Pivot_Y,
    bShowInView = TrackStyleConfig.bShowInView
  }
  local HandleIDList = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, {
    self.PreTrackStyleTbl[StyleTypeID]
  }, "s_CSM_NT_NavigationTrackManager", self, self.OnTrackStylePrepared, StyleTypeID)
  self.PreTrackStyleTbl[StyleTypeID].HandleIDList = HandleIDList
end

function s_CSM_NT_NavigationTrackManager:OnTrackStylePrepared(HandleID, LoadedAssetList, StyleTypeID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_NT_NavigationTrackManager:OnTrackStylePrepared StyleTypeID : %s", StyleTypeID)
  if self.PreTrackStyleTbl[StyleTypeID] and LoadedAssetList[1] then
    self.PreTrackStyleTbl[StyleTypeID].LoadedClass = LoadedAssetList[1]
  end
end

function s_CSM_NT_NavigationTrackManager:RequestCreateNavigationTrack(StyleTypeID, TrackPosX, TrackPosY, TrackPosZ, NavType, PointID, FunctionConsumerType, ConsumerID, SocketName, OffsetLocationX, OffsetLocationY, OffsetLocationZ)
  if self.PreTrackStyleTbl[StyleTypeID] then
    local ResourceHandle = self.PreTrackStyleTbl[StyleTypeID].HandleIDList[1]
    local LoadedAsset = _SP.UIManager.UILoader:GetLoadedAsset_ByLoadingID(ResourceHandle)
    if LoadedAsset then
      return _SP.UIManager.UILoader:CreateUserWidget_Dynamic(self.PreTrackStyleTbl[StyleTypeID].HandleIDList, false, self.ParentSubModule, self.ParentSubModule.ViewModelID, self, self.OnNavigationTrackCreated, StyleTypeID, TrackPosX, TrackPosY, TrackPosZ, NavType, PointID, FunctionConsumerType, ConsumerID, SocketName, OffsetLocationX, OffsetLocationY, OffsetLocationZ)
    end
  end
end

function s_CSM_NT_NavigationTrackManager:OnNavigationTrackCreated(ControllerIDList, StyleTypeID, TrackPosX, TrackPosY, TrackPosZ, NavType, PointID, FunctionConsumerType, ConsumerID, SocketName, InOffsetLocationX, InOffsetLocationY, InOffsetLocationZ)
  local CreatedControllerID = ControllerIDList[1]
  if self.PreTrackStyleTbl[StyleTypeID] then
    TempVar = self.PreTrackStyleTbl[StyleTypeID]
    local OffsetLocationX = TempVar.OffsetLocation.x
    local OffsetLocationY = TempVar.OffsetLocation.y
    local OffsetLocationZ = TempVar.OffsetLocation.z
    if InOffsetLocationX and InOffsetLocationY and InOffsetLocationZ then
      OffsetLocationX = InOffsetLocationX
      OffsetLocationY = InOffsetLocationY
      OffsetLocationZ = InOffsetLocationZ
    end
    local UMG_Navigation_TrackPanel = self.ViewModel:GetWidgetLuaObject("UMG_Navigation_TrackPanel")
    if UMG_Navigation_TrackPanel then
      UMG_Navigation_TrackPanel:OnNavigationTrackCreated(CreatedControllerID, TrackPosX, TrackPosY, TrackPosZ, TempVar.Pivot_X, TempVar.Pivot_Y, TempVar.OffsetPosition.x, TempVar.OffsetPosition.y, TempVar.ZOrder, TempVar.bHoldOnBorder, TempVar.bShowInView, OffsetLocationX, OffsetLocationY, OffsetLocationZ, NavType, PointID, FunctionConsumerType, ConsumerID, SocketName, StyleTypeID, TempVar.bAddToTrackPanelRightNow)
    else
      _SP.Logger.LogError("s_CSM_NT_NavigationTrackManager:OnNavigationTrackCreated UMG_Navigation_TrackPanel is nil!")
    end
  end
end

function s_CSM_NT_NavigationTrackManager:NotAddToTrackPanelRightNow(ControllerIDList, StyleTypeID)
  if ControllerIDList then
    self.Delegate_OnNavigationTrackCreated_NotAddToTrackPanelRightNow:Broadcast(ControllerIDList, StyleTypeID)
  end
end

function s_CSM_NT_NavigationTrackManager:RequestDestroyNavigationTrack(ControllerID)
  if self.PendingDeadEyeDestroyIDs[ControllerID] then
    return
  end
  local UMG_Navigation_TrackPanel = self.ViewModel:GetWidgetLuaObject("UMG_Navigation_TrackPanel")
  local TrackID = self.TrackControllerIDToTrackIDMap[ControllerID]
  if UMG_Navigation_TrackPanel and nil ~= TrackID then
    local WidgetController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
    if WidgetController and WidgetController.NavType == _SP.DataManager.DataEnumTypeConfig.NavType.TrainCarDeadEye then
      local WidgetBP = WidgetController.WidgetBP
      local TrackBox = UMG_Navigation_TrackPanel.WidgetBP and UMG_Navigation_TrackPanel.WidgetBP.TrackBox_TrackMain
      if WidgetBP and WidgetBP:IsValid() and WidgetBP.Common_Out and not WidgetController.bDisableAllAnimation and TrackBox and TrackBox:IsTrackVisibleById_CPP(TrackID) then
        self.PendingDeadEyeDestroyIDs[ControllerID] = true
        WidgetController:StopUserWidgetAnimation(WidgetBP, "Common_In")
        local PlaySuccess = WidgetController:PlayUserWidgetAnimation({
          WidgetBP = WidgetBP,
          AnimationName = "Common_Out",
          LuaObject = self,
          Callback = self.OnDeadEyeCommonOutFinished,
          CallbackParams = {ControllerID}
        })
        if PlaySuccess then
          return
        end
        self.PendingDeadEyeDestroyIDs[ControllerID] = nil
      end
    end
  end
  if UMG_Navigation_TrackPanel then
    UMG_Navigation_TrackPanel:OnNavigationTrackDestroyed(ControllerID)
  end
  _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
end

function s_CSM_NT_NavigationTrackManager:OnDeadEyeCommonOutFinished(ControllerID)
  if not self.PendingDeadEyeDestroyIDs[ControllerID] then
    return
  end
  self.PendingDeadEyeDestroyIDs[ControllerID] = nil
  local WidgetController = self.ViewModel and self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if not WidgetController or WidgetController.bControllerUnInitializeStarted then
    return
  end
  local UMG_Navigation_TrackPanel = self.ViewModel:GetWidgetLuaObject("UMG_Navigation_TrackPanel")
  if UMG_Navigation_TrackPanel and not UMG_Navigation_TrackPanel.bControllerUnInitializeStarted then
    UMG_Navigation_TrackPanel:OnNavigationTrackDestroyed(ControllerID)
  end
  _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
end

function s_CSM_NT_NavigationTrackManager:AddTrackNodeToPanelByControllerID(InControllerID, StyleTypeID, TrackPosX, TrackPosY, TrackPosZ, NavType, PointID, FunctionConsumerType, ConsumerID, SocketName)
  if self.PreTrackStyleTbl[StyleTypeID] then
    TempVar = self.PreTrackStyleTbl[StyleTypeID]
    self.Delegate_OnNavigationTrackCreated_ReleaseToTrackPanel:Execute(InControllerID, TrackPosX, TrackPosY, TrackPosZ, TempVar.Pivot_X, TempVar.Pivot_Y, TempVar.OffsetPosition.x, TempVar.OffsetPosition.y, TempVar.ZOrder, TempVar.bHoldOnBorder, TempVar.bShowInView, TempVar.OffsetLocation.x, TempVar.OffsetLocation.y, TempVar.OffsetLocation.z)
  end
end

function s_CSM_NT_NavigationTrackManager:OnNavigationUpdateWorldLocationByControllerId(ControllerID, UIWorldLocationX, UIWorldLocationY, UIWorldLocationZ)
  local UMG_Navigation_TrackPanel = self.ViewModel:GetWidgetLuaObject("UMG_Navigation_TrackPanel")
  if UMG_Navigation_TrackPanel then
    UMG_Navigation_TrackPanel:OnNavigationUpdateWorldLocationByControllerId(ControllerID, UIWorldLocationX, UIWorldLocationY, UIWorldLocationZ)
  end
end

function s_CSM_NT_NavigationTrackManager:SetTrackZOrderByControllerId(ControllerID, InZOrder)
  local UMG_Navigation_TrackPanel = self.ViewModel:GetWidgetLuaObject("UMG_Navigation_TrackPanel")
  if UMG_Navigation_TrackPanel then
    UMG_Navigation_TrackPanel:SetTrackZOrderByControllerId(ControllerID, InZOrder)
  end
end

return s_CSM_NT_NavigationTrackManager
