local s_CSM_MO_MobileOperation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local HorAlignment = _SP.DataManager.DataEnumTypeConfig.WidgetHorAlignment
local VerAlignment = _SP.DataManager.DataEnumTypeConfig.WidgetVerAlignment
local HorAlignmentMap = {
  [HorAlignment.HAlign_Center] = UE.EHorizontalAlignment.HAlign_Center,
  [HorAlignment.HAlign_Fill] = UE.EHorizontalAlignment.HAlign_Fill,
  [HorAlignment.HAlign_Left] = UE.EHorizontalAlignment.HAlign_Left,
  [HorAlignment.HAlign_Right] = UE.EHorizontalAlignment.HAlign_Right
}
local VerAlignmentMap = {
  [VerAlignment.VAlign_Fill] = UE.EVerticalAlignment.VAlign_Fill,
  [VerAlignment.VAlign_Top] = UE.EVerticalAlignment.VAlign_Top,
  [VerAlignment.VAlign_Center] = UE.EVerticalAlignment.VAlign_Center,
  [VerAlignment.VAlign_Bottom] = UE.EVerticalAlignment.VAlign_Bottom
}

local function FormatTrackVec2(InVec2)
  if not InVec2 then
    return ""
  end
  return string.format("%.2f,%.2f", InVec2.X or 0, InVec2.Y or 0)
end

local function GetTrackScreenResolution()
  return FormatTrackVec2(UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld()))
end

local function AbsoluteToViewportPixel(InVec2)
  if not InVec2 then
    return nil
  end
  local World = _SP.GetWorld()
  if not World then
    return nil
  end
  local ViewportGeometry = UE.UWidgetLayoutLibrary.GetViewportWidgetGeometry(World)
  if not ViewportGeometry then
    return nil
  end
  local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(ViewportGeometry, InVec2)
  if not LocalPos then
    return nil
  end
  local Scale = UE.UWidgetLayoutLibrary.GetViewportScale(World)
  if not Scale or Scale <= 0 then
    Scale = 1
  end
  return UE.FVector2D(LocalPos.X * Scale, LocalPos.Y * Scale)
end

function s_CSM_MO_MobileOperation:OnConstruct(waitingList)
  self.DelegateIDBase = 1
  self.CurActiveDelegateID = nil
  self.CurMobileOperationType = _SP.DataManager.DataEnumTypeConfig.EMobileOperationType.None
  self.ControllerMap = {}
  self.ActiveDelegateIDStack = {}
  self.DynamicButtonHandleMap = {}
  self.WidgetNameToEntryIDMap = {}
  self.CurListenSystemFunctionTypeMap = {}
  self.CurDisplayEntryIDMap = {}
  self.TagPriorityMap = {}
  self.Counter = 0
  self:InitConfig()
end

function s_CSM_MO_MobileOperation:OnInitialize(waitingList)
  self.CheckFunctionSystem = self:GetSubModuleOtherSystem("MobileOperationCheckFunction")
  self.MainPanel_BP = self.ViewModel:GetWidgetBlueprintObject("UMG_MobileOperation_Main_New")
  self.MobileOperation_Lua = self.ViewModel:GetWidgetLuaObject("UMG_MobileOperation_Main_New")
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnSystemFunctionEnableChangedHandle = _SP.SystemFunctionController:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnableChanged)
  self.OnSystemFunctionUnlockStateChangedHandle = _SP.SystemFunctionController:RegisterOnSystemFunctionUnlock(self, self.OnSystemFunctionUnlockStateChanged)
end

function s_CSM_MO_MobileOperation:OnUnInitialize()
  if self.OnSystemFunctionEnableChangedHandle then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionEnable(self.OnSystemFunctionEnableChangedHandle)
    self.OnSystemFunctionEnableChangedHandle = nil
  end
  if self.OnSystemFunctionUnlockStateChangedHandle then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionUnlock(self.OnSystemFunctionUnlockStateChangedHandle)
    self.OnSystemFunctionUnlockStateChangedHandle = nil
  end
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
  for DelegateID, Controller in pairs(self.ControllerMap) do
    self:DeActivateControllerByDelegateID(DelegateID)
    Controller:OnDestruct()
  end
  self.ControllerMap = {}
end

function s_CSM_MO_MobileOperation:InitConfig()
  self.MobileOperationEntryConfigMap = {}
  self.MobileOperationTypeConfigMap = {}
  local C_HUD_MobileOperation = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HUD_MobileOperation)
  local C_HUD_MobileOperationEntry = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HUD_MobileOperationEntry)
  if not C_HUD_MobileOperation or not C_HUD_MobileOperationEntry then
    return
  end
  for _, Row in pairs(C_HUD_MobileOperation) do
    local CopyRow = _SP.DeepCopyTable(Row, {})
    local RealEntryList = {}
    local RealWorldStateList = {}
    if Row.EntryList then
      local Map = {}
      for _, EntryID in pairs(Row.EntryList) do
        if not Map[EntryID] then
          Map[EntryID] = true
          table.insert(RealEntryList, EntryID)
        end
      end
    end
    if Row.WorldStateList then
      for _, WorldStateStr in pairs(Row.WorldStateList) do
        if UE.EWorldState[WorldStateStr] then
          RealWorldStateList[#RealWorldStateList + 1] = UE.EWorldState[WorldStateStr]
        end
      end
    end
    CopyRow.EntryList = RealEntryList
    CopyRow.WorldStateList = RealWorldStateList
    self.MobileOperationTypeConfigMap[Row.MobileOperationType] = CopyRow
  end
  for EntryID, Row in pairs(C_HUD_MobileOperationEntry) do
    local MobileOperationEntryConfig = _SP.DeepCopyTable(Row, {})
    if MobileOperationEntryConfig.WidgetHorAlignment then
      MobileOperationEntryConfig.WidgetHorAlignment = HorAlignmentMap[MobileOperationEntryConfig.WidgetHorAlignment] or UE.EHorizontalAlignment.HAlign_Center
    else
      MobileOperationEntryConfig.WidgetHorAlignment = UE.EHorizontalAlignment.HAlign_Center
    end
    if MobileOperationEntryConfig.WidgetVerAlignment then
      MobileOperationEntryConfig.WidgetVerAlignment = VerAlignmentMap[MobileOperationEntryConfig.WidgetVerAlignment] or UE.EVerticalAlignment.VAlign_Center
    else
      MobileOperationEntryConfig.WidgetVerAlignment = UE.EVerticalAlignment.VAlign_Center
    end
    self.MobileOperationEntryConfigMap[EntryID] = MobileOperationEntryConfig
  end
  local C_HUD_MobileOperationTag = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HUD_MobileOperationTag)
  if C_HUD_MobileOperationTag then
    for key, Config in pairs(C_HUD_MobileOperationTag) do
      if Config.Tag and Config.Priority then
        self.TagPriorityMap[Config.Tag] = Config.Priority
      end
    end
  end
end

function s_CSM_MO_MobileOperation:OnActive()
end

function s_CSM_MO_MobileOperation:OnClear(waitingList)
end

function s_CSM_MO_MobileOperation:RefreshCurMobileOperation()
  if self.CurMobileOperationType then
    local CurConfig = self.MobileOperationTypeConfigMap[self.CurMobileOperationType]
    if CurConfig and CurConfig.EntryList then
      self:ShowButton(CurConfig.EntryList)
    end
  end
end

function s_CSM_MO_MobileOperation:DisableAllMobileOperation(ExceptEntryIDMap)
  if self.CurMobileOperationType then
    local CurConfig = self.MobileOperationTypeConfigMap[self.CurMobileOperationType]
    if CurConfig and CurConfig.EntryList then
      for _, EntryID in pairs(CurConfig.EntryList) do
        if ExceptEntryIDMap and ExceptEntryIDMap[EntryID] then
        else
          local EntryConfig = self.MobileOperationEntryConfigMap[EntryID]
          if EntryConfig and EntryConfig.WidgetName then
            local WidgetController = self.ViewModel:GetWidgetLuaObject(EntryConfig.WidgetName)
            if WidgetController and type(WidgetController.OnSystemFunctionEnableChanged) == "function" then
              WidgetController:OnSystemFunctionEnableChanged(false)
            end
          end
        end
      end
    end
  end
end

function s_CSM_MO_MobileOperation:GetMobileOperationController(Tag, UsedMobileOperationTypeList)
  local DelegateID = self.DelegateIDBase
  self.DelegateIDBase = self.DelegateIDBase + 1
  local Controller = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Controller/lt_MO_Controller_MobileOperation").New(self, DelegateID, Tag, UsedMobileOperationTypeList)
  self.ControllerMap[DelegateID] = Controller
  return Controller
end

function s_CSM_MO_MobileOperation:SetMobileOperationTypeByDelegateID(DelegateID, ...)
  if not self:IsDelegateIDActive(DelegateID) then
    return
  end
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  self:SetCurMobileOperationType(Controller.CurMobileOperationType, Controller.Tag)
end

function s_CSM_MO_MobileOperation:ActiveControllerByDelegateID(DelegateID)
  if not DelegateID or self:IsDelegateIDActive(DelegateID) then
    return
  end
  if self.CurActiveDelegateID == DelegateID then
    return
  end
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  _SP.Logger.Log("s_CSM_MO_MobileOperation:ActiveController", Controller.Tag)
  self:RemoveDelegateIDFromStack(DelegateID)
  table.insert(self.ActiveDelegateIDStack, 1, DelegateID)
  self:SortActiveDelegateIDStack()
  if self.ActiveDelegateIDStack[1] == DelegateID then
    _SP.Logger.Log("s_CSM_MO_MobileOperation:ActiveController,CurActiveTag is", Controller.Tag)
    self.CurActiveDelegateID = DelegateID
    self:SetMobileOperationTypeByDelegateID(DelegateID, Controller.CurMobileOperationType)
  end
end

function s_CSM_MO_MobileOperation:DeActivateControllerByDelegateID(DelegateID)
  if not DelegateID then
    return
  end
  if not self:RemoveDelegateIDFromStack(DelegateID) then
    return
  end
  if self.CurActiveDelegateID == DelegateID then
    self.CurActiveDelegateID = nil
    self:ActiveControllerByDelegateID(self.ActiveDelegateIDStack[1])
  end
  if 0 == #self.ActiveDelegateIDStack then
    self:SetCurMobileOperationType(_SP.DataManager.DataEnumTypeConfig.EMobileOperationType.None)
  end
  local Controller = self.ControllerMap[DelegateID]
  if Controller then
    _SP.Logger.Log("s_CSM_MO_MobileOperation:DeActiveController", Controller.Tag)
  end
  self:TryDeleteDynamicButtonByDelegateID(DelegateID)
end

function s_CSM_MO_MobileOperation:RemoveDelegateIDFromStack(DelegateID)
  local RemoveIndex
  for index, TempDelegateID in pairs(self.ActiveDelegateIDStack) do
    if TempDelegateID == DelegateID then
      RemoveIndex = index
      break
    end
  end
  if RemoveIndex then
    table.remove(self.ActiveDelegateIDStack, RemoveIndex)
    return true
  end
  return false
end

function s_CSM_MO_MobileOperation:ReleaseControllerByDelegateID(DelegateID)
  local Controller = self.ControllerMap[DelegateID]
  if Controller then
    self:DeActivateControllerByDelegateID(DelegateID)
    Controller:OnDestruct()
    self.ControllerMap[DelegateID] = nil
  end
end

function s_CSM_MO_MobileOperation:IsDelegateIDActive(DelegateID)
  if not DelegateID then
    return false
  end
  return self.CurActiveDelegateID == DelegateID
end

function s_CSM_MO_MobileOperation:GetCurActiveController()
  if not self.CurActiveDelegateID then
    return nil
  end
  return self.ControllerMap[self.CurActiveDelegateID]
end

function s_CSM_MO_MobileOperation:SortActiveDelegateIDStack()
  table.sort(self.ActiveDelegateIDStack, function(A, B)
    local AController = self.ControllerMap[A]
    local BController = self.ControllerMap[B]
    if not AController or not BController then
      return nil ~= AController
    end
    local A_Priority = self.TagPriorityMap[AController.Tag] or 0
    local B_Priority = self.TagPriorityMap[BController.Tag] or 0
    return A_Priority > B_Priority
  end)
end

function s_CSM_MO_MobileOperation:SetCurMobileOperationType(InMobileOperationType, Tag)
  if not InMobileOperationType or self.CurMobileOperationType == InMobileOperationType or not self.MobileOperationTypeConfigMap[InMobileOperationType] then
    return
  end
  local HideButtonList, ShowButtonList = self:DiffButtonFromCurOperationType(InMobileOperationType)
  self.CurMobileOperationType = InMobileOperationType
  self:HideButton(HideButtonList)
  self:ShowButton(ShowButtonList)
  self:SetCurMobileOperationTypeShow(self:IsMobileOperationTypeShouldShow(self.CurMobileOperationType))
  self:CheckShouldShowWalkHandle()
  _SP.Logger.LogFormat("s_CSM_MO_MobileOperation:SetCurMobileOperationType MobileOperationType is %s,Tag is %s", InMobileOperationType, tostring(Tag))
end

function s_CSM_MO_MobileOperation:DiffButtonFromCurOperationType(InMobileOperationType)
  self.CurDisplayEntryIDMap = {}
  local HideButtonList = {}
  local ShowButtonList = {}
  local NewEntryIDMap = {}
  self.CurListenSystemFunctionTypeMap = {}
  local Config = self.MobileOperationTypeConfigMap[InMobileOperationType]
  for _, EntryID in pairs(Config.EntryList) do
    self.CurDisplayEntryIDMap[EntryID] = true
    local EntryConfig = self.MobileOperationEntryConfigMap[EntryID]
    if EntryConfig then
      if EntryConfig.CheckUnlockFunction and type(self.CheckFunctionSystem[EntryConfig.CheckUnlockFunction]) == "function" then
        if self.CheckFunctionSystem[EntryConfig.CheckUnlockFunction](self.CheckFunctionSystem) then
          NewEntryIDMap[EntryID] = true
        end
      elseif EntryConfig.SystemFunctionType then
        if _SP.SystemFunctionController:IsSystemFunctionUnlock(EntryConfig.SystemFunctionType) and _SP.SystemFunctionController:IsSystemFunctionValid(EntryConfig.SystemFunctionType) then
          NewEntryIDMap[EntryID] = true
        end
        self.CurListenSystemFunctionTypeMap[EntryConfig.SystemFunctionType] = EntryID
      elseif EntryConfig.BanSystemFunctionType then
        NewEntryIDMap[EntryID] = true
        self.CurListenSystemFunctionTypeMap[EntryConfig.BanSystemFunctionType] = EntryID
      else
        NewEntryIDMap[EntryID] = true
      end
      if EntryConfig.WidgetName then
        self.WidgetNameToEntryIDMap[EntryConfig.WidgetName] = EntryID
      end
    else
      _SP.Logger.LogWarn("C_HUD_MobileOperationEntry config not found,EntryID is %s", tostring(EntryID))
    end
  end
  if self.CurMobileOperationType then
    local CurConfig = self.MobileOperationTypeConfigMap[self.CurMobileOperationType]
    for _, EntryID in pairs(CurConfig.EntryList) do
      if not NewEntryIDMap[EntryID] then
        table.insert(HideButtonList, EntryID)
      else
        NewEntryIDMap[EntryID] = nil
      end
    end
  end
  for EntryID, _ in pairs(NewEntryIDMap) do
    table.insert(ShowButtonList, EntryID)
  end
  return HideButtonList, ShowButtonList
end

function s_CSM_MO_MobileOperation:HideButton(EntryIDList)
  for _, EntryID in pairs(EntryIDList) do
    local Config = self.MobileOperationEntryConfigMap[EntryID]
    if Config then
      self.ViewModel:CloseWidget(Config.WidgetName)
      if self.DynamicButtonHandleMap[EntryID] and self:CheckShouldDeleteDynamicButton(EntryID) then
        self:DeleteButtonFromHUD(EntryID)
      end
    end
  end
end

function s_CSM_MO_MobileOperation:ShowButton(EntryIDList)
  for _, EntryID in pairs(EntryIDList) do
    local Config = self.MobileOperationEntryConfigMap[EntryID]
    if Config then
      local WidgetController = self.ViewModel:GetWidgetLuaObject(Config.WidgetName)
      if WidgetController then
        self:AddButtonToHUD(EntryID)
        self:TryOpenEntryWidgetByEntryID(EntryID)
      elseif self:IsDynamicButton(EntryID) then
        self:RequestDynamicButton(EntryID)
      end
    end
  end
end

function s_CSM_MO_MobileOperation:OnEnterWorldState(FromStateObj, ToStateObj)
  local ToWorldState = ToStateObj.EWS
  self:SetCurMobileOperationTypeShow(self:IsMobileOperationTypeShouldShow(self.CurMobileOperationType, ToWorldState))
  self:CheckShouldShowWalkHandle(ToWorldState)
end

function s_CSM_MO_MobileOperation:SetCurMobileOperationTypeShow(bIsShow)
  if not self.MobileOperation_Lua then
    return
  end
  if bIsShow == self.MobileOperation_Lua.bIsShow then
    return
  end
  if bIsShow then
    self.ViewModel:OpenWidget("UMG_MobileOperation_Main_New")
  else
    self.ViewModel:CloseWidget("UMG_MobileOperation_Main_New")
  end
  for EntryID, _ in pairs(self.CurDisplayEntryIDMap) do
    local EntryConfig = self.MobileOperationEntryConfigMap[EntryID]
    if EntryConfig and EntryConfig.WidgetName then
      local WidgetController = self.ViewModel:GetWidgetLuaObject(EntryConfig.WidgetName)
      if WidgetController and type(WidgetController.NotifyParentShownChanged) == "function" then
        WidgetController:NotifyParentShownChanged(bIsShow)
      end
    end
  end
end

function s_CSM_MO_MobileOperation:CheckShouldShowWalkHandle(ToWorldState)
  local bCanWorldStateMove = false
  ToWorldState = ToWorldState or _SP.WorldStateSystem:GetCurrentWorldState()
  for _, WorldState in pairs(self.ParentSubModule.SubModuleConfig.CanMoveWorldStateList) do
    if WorldState == ToWorldState then
      bCanWorldStateMove = true
      break
    end
  end
  local bCanMobileOperationMove = true
  if self.CurMobileOperationType then
    local Config = self.MobileOperationTypeConfigMap[self.CurMobileOperationType]
    if Config and Config.HideMoveHandle and self:IsMobileOperationTypeShouldShow(self.CurMobileOperationType) then
      bCanMobileOperationMove = false
    end
  end
  if bCanMobileOperationMove and bCanWorldStateMove then
    self.ViewModel:OpenWidget("UMG_MobileOperation_Move_Handle")
  else
    self.ViewModel:CloseWidget("UMG_MobileOperation_Move_Handle")
  end
end

function s_CSM_MO_MobileOperation:IsDynamicButton(EntryID)
  local Config = self.MobileOperationEntryConfigMap[EntryID]
  if Config then
    if Config.WidgetPath and Config.ControllerPath then
      return true
    elseif Config.WidgetPath then
      _SP.Logger.LogFormat("s_CSM_MO_MobileOperation:IsDynamicButton, EntryID: %s is a Dynamic Button, but no find ControllerPath", tostring(EntryID))
    elseif Config.ControllerPath then
      _SP.Logger.LogFormat("s_CSM_MO_MobileOperation:IsDynamicButton, EntryID: %s is a Dynamic Button, but no find WidgetPath", tostring(EntryID))
    end
  end
  return false
end

function s_CSM_MO_MobileOperation:AddButtonToHUD(EntryID)
  local Config = self.MobileOperationEntryConfigMap[EntryID]
  if not (Config and Config.OverlayName) or not Config.WidgetName then
    _SP.Logger.LogWarn("s_CSM_MO_MobileOperation:AddButtonToHUD,Could not find EntryID: %s in Config in C_HUD_MobileOperationEntry,Please Check", tostring(EntryID))
    return
  end
  local Overlay = self.MainPanel_BP[Config.OverlayName]
  if not Overlay then
    _SP.Logger.LogWarn("s_CSM_MO_MobileOperation:AddButtonToHUD, can not find OverlayName %s, EntryID: %s", Config.OverlayName, tostring(EntryID))
    return
  end
  local Widget = self.ViewModel:GetWidgetBlueprintObject(Config.WidgetName)
  if not Widget then
    _SP.Logger.LogFormat("s_CSM_MO_MobileOperation:AddButtonToHUD, can not find WidgetName %s, EntryID: %s", Config.WidgetName, tostring(EntryID))
    return
  end
  if Overlay:HasChild(Widget) then
    return
  end
  local OverlaySlot = Overlay:AddChild(Widget)
  if not OverlaySlot then
    _SP.Logger.LogWarn("s_CSM_MO_MobileOperation:AddButtonToHUD, AddChild failed, OverlayName: %s, EntryID: %s", Config.OverlayName, tostring(EntryID))
    return
  end
  OverlaySlot:SetHorizontalAlignment(Config.WidgetHorAlignment)
  OverlaySlot:SetVerticalAlignment(Config.WidgetVerAlignment)
  self.bAdded = true
  self.Counter = 0
  UE.USPUIFunctionLibrary.TriggerInvalidate()
end

function s_CSM_MO_MobileOperation:OnCoreTick(DeltaTime)
  if self.bAdded == true then
    self.Counter = (self.Counter or 0) + DeltaTime
    if self.Counter < 0.3 then
      return
    end
    self.bAdded = false
    UE.USPUIFunctionLibrary.TriggerInvalidate()
  end
end

function s_CSM_MO_MobileOperation:DeleteButtonFromHUD(EntryID)
  if not self:IsDynamicButton(EntryID) then
    return
  end
  local DynamicInfo = self.DynamicButtonHandleMap[EntryID]
  if not DynamicInfo then
    return
  end
  local Widget = self.ViewModel:GetWidgetBlueprintObject(DynamicInfo.WidgetName)
  if Widget then
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget:RemoveFromParent()
  end
  if DynamicInfo.ControllerID then
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(DynamicInfo.ControllerID)
  end
  if DynamicInfo.LoadedHandle then
    _SP.UIManager.UILoader:ReleaseLoadedAsset(DynamicInfo.LoadedHandle)
  end
  self.DynamicButtonHandleMap[EntryID] = nil
  UE.USPUIFunctionLibrary.TriggerInvalidate()
end

function s_CSM_MO_MobileOperation:IsMobileOperationTypeShouldShow(InMobileOperationType, WorldState)
  if not InMobileOperationType or not self.MobileOperationTypeConfigMap[InMobileOperationType] then
    return false
  end
  local WorldStateList = self.MobileOperationTypeConfigMap[InMobileOperationType].WorldStateList
  if not WorldStateList or 0 == #WorldStateList then
    return true
  end
  local CurrentWorldState = WorldState or _SP.WorldStateSystem:GetCurrentWorldState()
  for _, WorldState in pairs(WorldStateList) do
    if WorldState == CurrentWorldState then
      return true
    end
  end
  return false
end

function s_CSM_MO_MobileOperation:IsButtonInCurMobileOperationType(InEntryID)
  if not self.CurMobileOperationType then
    return false
  end
  return self.CurDisplayEntryIDMap[InEntryID] or false
end

function s_CSM_MO_MobileOperation:TryOpenWidgetByWidgetName(WidgetName)
  if not self.CurMobileOperationType or not self.WidgetNameToEntryIDMap[WidgetName] then
    return
  end
  local EntryID = self.WidgetNameToEntryIDMap[WidgetName]
  self:TryOpenEntryWidgetByEntryID(EntryID)
  UE.USPUIFunctionLibrary.TriggerInvalidate()
end

function s_CSM_MO_MobileOperation:TryOpenEntryWidgetByEntryID(EntryID)
  if not EntryID then
    return
  end
  local EntryConfig = self.MobileOperationEntryConfigMap[EntryID]
  if not EntryConfig or not EntryConfig.WidgetName then
    return
  end
  local WidgetController = self.ViewModel:GetWidgetLuaObject(EntryConfig.WidgetName)
  if not WidgetController then
    return
  end
  local bIsEnable = true
  local bIsUnLock = true
  if EntryConfig.SystemFunctionType then
    bIsUnLock = _SP.SystemFunctionController:IsSystemFunctionUnlock(EntryConfig.SystemFunctionType)
    bIsEnable = _SP.SystemFunctionController:IsSystemFunctionEnable(EntryConfig.SystemFunctionType)
  elseif EntryConfig.BanSystemFunctionType then
    bIsEnable = not _SP.SystemFunctionController:IsSystemFunctionEnable(EntryConfig.BanSystemFunctionType)
  end
  if EntryConfig.CheckEnableFunction and type(self.CheckFunctionSystem[EntryConfig.CheckEnableFunction]) == "function" then
    bIsEnable = self.CheckFunctionSystem[EntryConfig.CheckEnableFunction](self.CheckFunctionSystem)
  end
  if EntryConfig.CheckUnlockFunction and "function" == type(self.CheckFunctionSystem[EntryConfig.CheckUnlockFunction]) then
    bIsUnLock = self.CheckFunctionSystem[EntryConfig.CheckUnlockFunction](self.CheckFunctionSystem)
  end
  if "function" == type(WidgetController.OnSystemFunctionEnableChanged) then
    WidgetController:OnSystemFunctionEnableChanged(bIsEnable)
  end
  if not bIsUnLock then
    return
  end
  if self:IsButtonInCurMobileOperationType(EntryID) then
    if "function" == type(WidgetController.ShouldOpenWidget) then
      if WidgetController:ShouldOpenWidget() then
        self.ViewModel:OpenWidget(EntryConfig.WidgetName)
      end
    else
      self.ViewModel:OpenWidget(EntryConfig.WidgetName)
    end
  end
  UE.USPUIFunctionLibrary.TriggerInvalidate()
end

function s_CSM_MO_MobileOperation:OnSystemFunctionEnableChanged(SystemFunctionType, IsEnable, Params)
  local EntryID = self.CurListenSystemFunctionTypeMap[SystemFunctionType]
  if not EntryID then
    return
  end
  local EntryConfig = self.MobileOperationEntryConfigMap[EntryID]
  if EntryConfig and EntryConfig.WidgetName then
    local TempIsEnable = IsEnable
    if EntryConfig.BanSystemFunctionType == SystemFunctionType then
      TempIsEnable = not IsEnable
    end
    local WidgetController = self.ViewModel:GetWidgetLuaObject(EntryConfig.WidgetName)
    if type(WidgetController.OnSystemFunctionEnableChanged) == "function" then
      WidgetController:OnSystemFunctionEnableChanged(TempIsEnable)
    end
  end
  UE.USPUIFunctionLibrary.TriggerInvalidate()
end

function s_CSM_MO_MobileOperation:OnSystemFunctionUnlockStateChanged(SystemFunctionType, IsUnlock, Params)
  local EntryID = self.CurListenSystemFunctionTypeMap[SystemFunctionType]
  if not EntryID then
    return
  end
  if IsUnlock and _SP.SystemFunctionController:IsSystemFunctionValid(SystemFunctionType) then
    self:ShowButton({EntryID})
  else
    self:HideButton({EntryID})
  end
  UE.USPUIFunctionLibrary.TriggerInvalidate()
end

function s_CSM_MO_MobileOperation:LoadDynamicButtonByDelegateID(DelegateID)
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  local RequireDynamicButtonMap = Controller.RequireDynamicButtonMap
  for EntryID, _ in pairs(RequireDynamicButtonMap) do
    if not self.DynamicButtonHandleMap[EntryID] then
      self:RequestDynamicButton(EntryID)
    end
  end
  UE.USPUIFunctionLibrary.TriggerInvalidate()
end

function s_CSM_MO_MobileOperation:RequestDynamicButton(EntryID)
  if not EntryID then
    return
  end
  local DynamicInfo = {}
  local Config = self.MobileOperationEntryConfigMap[EntryID]
  if not (Config and Config.WidgetPath and Config.ControllerPath) or not Config.WidgetName then
    _SP.Logger.Log("s_CSM_MO_MobileOperation:RequestDynamicButton,Could not find Dynamic Button Config in C_HUD_MobileOperationEntry,Please Check", EntryID)
    return
  elseif self.DynamicButtonHandleMap[EntryID] then
    _SP.Logger.Log("s_CSM_MO_MobileOperation:RequestDynamicButton,this Widget Has Request Create", EntryID)
    return
  else
    DynamicInfo = {
      WidgetName = Config.WidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
      WidgetPath = Config.WidgetPath,
      ZOrder = 0,
      LuaFile = Config.ControllerPath
    }
    self.DynamicButtonHandleMap[EntryID] = {}
    self.DynamicButtonHandleMap[EntryID].WidgetName = Config.WidgetName
  end
  local HandleIDList = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, {DynamicInfo}, "s_CSM_MO_MobileOperation", self, self.OnWidgetAssetLoaded, EntryID)
  self.DynamicButtonHandleMap[EntryID].LoadedHandle = HandleIDList[1]
  UE.USPUIFunctionLibrary.TriggerInvalidate()
end

function s_CSM_MO_MobileOperation:OnWidgetAssetLoaded(HandleID, LoadedAssetList, EntryID)
  _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self.ParentSubModule, self.ViewModel.ViewModelID, self, self.OnCreateWidgetFinish, EntryID)
end

function s_CSM_MO_MobileOperation:OnCreateWidgetFinish(HandleID, EntryID)
  local Info = self.DynamicButtonHandleMap[EntryID]
  if not Info then
    return
  end
  local Controller = self.ViewModel:GetWidgetLuaObject(Info.WidgetName)
  if not Controller then
    self.DynamicButtonHandleMap[EntryID] = nil
    return
  end
  local ControllerID = Controller.ControllerID
  Info.ControllerID = ControllerID
  if self:CheckShouldDeleteDynamicButton(EntryID) then
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
    _SP.UIManager.UILoader:ReleaseLoadedAsset(Info.LoadedHandle)
    self.DynamicButtonHandleMap[EntryID] = nil
  else
    self:AddButtonToHUD(EntryID)
    self:TryOpenEntryWidgetByEntryID(EntryID)
  end
end

function s_CSM_MO_MobileOperation:TryDeleteDynamicButtonByDelegateID(DelegateID)
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  local UsefulDynamicButtonMap = {}
  for index, ControllerDelegateID in pairs(self.ActiveDelegateIDStack) do
    local Controller = self.ControllerMap[ControllerDelegateID]
    if Controller then
      local RequireDynamicButtonMap = Controller.RequireDynamicButtonMap
      for EntryID, _ in pairs(RequireDynamicButtonMap) do
        UsefulDynamicButtonMap[EntryID] = true
      end
    end
  end
  local RequireDynamicButtonMap = Controller.RequireDynamicButtonMap
  for EntryID, _ in pairs(RequireDynamicButtonMap) do
    if not UsefulDynamicButtonMap[EntryID] then
      self:DeleteButtonFromHUD(EntryID)
    end
  end
end

function s_CSM_MO_MobileOperation:CheckShouldDeleteDynamicButton(EntryID)
  local CurActiveController = self:GetCurActiveController()
  if not CurActiveController or not self.CurMobileOperationType then
    return true
  end
  if self:IsButtonInCurMobileOperationType(EntryID) then
    return false
  end
  local RequireDynamicButtonMap = CurActiveController.RequireDynamicButtonMap
  if RequireDynamicButtonMap[EntryID] then
    return false
  end
  return true
end

function s_CSM_MO_MobileOperation:GetMobileOperationTypeConfig(InMobileOperationType)
  if not InMobileOperationType then
    return nil
  end
  return self.MobileOperationTypeConfigMap[InMobileOperationType]
end

function s_CSM_MO_MobileOperation:UpdateMobileOperationEntryState(EntryIDList)
  if not EntryIDList then
    return
  end
  local HideButtonList = {}
  local ShowButtonList = {}
  for _, EntryID in ipairs(EntryIDList) do
    local EntryConfig = self.MobileOperationEntryConfigMap[EntryID]
    if EntryConfig and self:IsButtonInCurMobileOperationType(EntryID) then
      if EntryConfig.CheckUnlockFunction and type(self.CheckFunctionSystem[EntryConfig.CheckUnlockFunction]) == "function" then
        if not self.CheckFunctionSystem[EntryConfig.CheckUnlockFunction](self.CheckFunctionSystem) then
          HideButtonList[#HideButtonList + 1] = EntryID
        else
          ShowButtonList[#ShowButtonList + 1] = EntryID
        end
      elseif EntryConfig.CheckEnableFunction and "function" == type(self.CheckFunctionSystem[EntryConfig.CheckEnableFunction]) then
        local WidgetController = self.ViewModel:GetWidgetLuaObject(EntryConfig.WidgetName)
        if WidgetController and "function" == type(WidgetController.OnSystemFunctionEnableChanged) then
          WidgetController:OnSystemFunctionEnableChanged(self.CheckFunctionSystem[EntryConfig.CheckEnableFunction](self.CheckFunctionSystem))
        end
      end
    end
  end
  if #HideButtonList > 0 then
    self:HideButton(HideButtonList)
  end
  if #ShowButtonList > 0 then
    self:ShowButton(ShowButtonList)
  end
end

function s_CSM_MO_MobileOperation:TrackDataReport_MobileControl_SilverHand(Params)
  Params = Params or {}
  if not Params.click_type and not Params.duration then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  if Params.click_type then
    event_data.action_id = _SP.TrackSystem:UpdateActionID("MobileControl")
    event_data.click_type = math.floor(tonumber(Params.click_type) or 0)
    if 1 == Params.click_type then
      event_data.duration = math.floor(tonumber(Params.duration) or 0)
      event_data.resolution = GetTrackScreenResolution()
      event_data.begin_coord = FormatTrackVec2(AbsoluteToViewportPixel(Params.begin_pos))
      event_data.end_coord = FormatTrackVec2(AbsoluteToViewportPixel(Params.end_pos))
    end
  end
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Mobile_Control, config.SubCategoryType.Silver_Hand, event_data)
end

function s_CSM_MO_MobileOperation:TrackDataReport_MobileControl_SilverHorse(Params)
  Params = Params or {}
  if not Params.click_type and not Params.duration then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  if Params.click_type then
    event_data.action_id = _SP.TrackSystem:UpdateActionID("MobileControl")
    event_data.click_type = Params.click_type or 1
    event_data.button_name = tostring(Params.button_name or "1")
    if 1 == Params.click_type then
      event_data.duration = math.floor(tonumber(Params.duration) or 0)
      event_data.resolution = GetTrackScreenResolution()
      event_data.begin_coord = FormatTrackVec2(AbsoluteToViewportPixel(Params.begin_pos))
      event_data.end_coord = FormatTrackVec2(AbsoluteToViewportPixel(Params.end_pos))
    end
  end
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Mobile_Control, config.SubCategoryType.Silver_Horse, event_data)
end

function s_CSM_MO_MobileOperation:TrackDataReport_MobileControl_TargetChange(Params)
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("MobileControl")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Mobile_Control, config.SubCategoryType.Target_Change, event_data)
end

return s_CSM_MO_MobileOperation
