local GameSubModuleBase_UI = _SP.MakeClass("Module/ModuleBase/GameSubModuleBase")
local SubModuleBaseClass = GameSubModuleBase_UI.Super
local WaitingList_ViewModel = "ViewModel"
local WaitingList_Widgets = "Widgets"

function GameSubModuleBase_UI:OnConstruct_SubModuleBase(MainModuleConfig, SubModulePath, MainModule, WaitingList)
  self.bCreatedViewModel = false
  self.bIsFadeSwitch = false
  self.UIWidgetAssetHandleList_Dynamic = {}
  self.bPrepareLoading = false
  SubModuleBaseClass.OnConstruct_SubModuleBase(self, MainModuleConfig, SubModulePath, MainModule, WaitingList)
  self.Delegate_OnWidgetFadeOutAnimationEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnSubModuleUnInitialize = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function GameSubModuleBase_UI:OnInitialize_SubModuleBase(MainModuleConfig, WaitingList)
  SubModuleBaseClass.OnInitialize_SubModuleBase(self, MainModuleConfig, WaitingList)
  self:ApplyPathResidentPoolCounts()
  self.ViewModelName = self.SubModuleName
  if self.SubModuleConfig.WidgetPanelList and #self.SubModuleConfig.WidgetPanelList > 0 then
    for key, value in pairs(self.SubModuleConfig.WidgetPanelList) do
      local controller = self:GetViewModel():GetWidgetLuaObject(value.WidgetName)
      if nil ~= controller and nil ~= controller.OnInitialize_ControllerBase then
        controller:OnInitialize_ControllerBase(WaitingList)
      else
        _SP.Logger.LogWarn("GameSubModuleBase:OnInitialize_SubModuleBase controller is nil WidgetName : " .. tostring(value.WidgetName))
      end
    end
  end
end

function GameSubModuleBase_UI:ApplyPathResidentPoolCounts()
  local counts = self.SubModuleConfig and self.SubModuleConfig.PathResidentPoolCounts
  if type(counts) ~= "table" or next(counts) == nil then
    return
  end
  _SP.UIManager:UpdatePathResidentPoolCounts(counts)
  self.bPathResidentPoolCountsApplied = true
end

function GameSubModuleBase_UI:ClearPathResidentPoolCounts()
  if not self.bPathResidentPoolCountsApplied then
    return
  end
  local counts = self.SubModuleConfig and self.SubModuleConfig.PathResidentPoolCounts
  if type(counts) == "table" then
    local clearCounts = {}
    for path, _ in pairs(counts) do
      if type(path) == "string" then
        clearCounts[path] = 0
      end
    end
    if next(clearCounts) ~= nil then
      _SP.UIManager:UpdatePathResidentPoolCounts(clearCounts)
    end
  end
  self.bPathResidentPoolCountsApplied = false
end

function GameSubModuleBase_UI:OpenWidget(WidgetName)
  local ViewModel = self:GetViewModel()
  if nil ~= ViewModel then
    ViewModel:OpenWidget(WidgetName)
  else
    _SP.Logger.LogWarn("GameSubModuleBase:OpenWidget WidgetName : " .. tostring(WidgetName) .. "ViewModel is nil")
  end
end

function GameSubModuleBase_UI:CloseWidget(WidgetName)
  local ViewModel = self:GetViewModel()
  if nil ~= ViewModel then
    ViewModel:CloseWidget(WidgetName)
  else
    _SP.Logger.LogWarn("GameSubModuleBase:CloseWidget WidgetName : " .. tostring(WidgetName) .. " ViewModel is nil")
  end
end

function GameSubModuleBase_UI:OnControllerFadeInAnimationEnd(WidgetName, ControllerID, SystemType)
  if nil == SystemType then
    return
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil == SystemFunctionController then
    return
  end
  local Handle = SystemFunctionController:RequestSystemFunctionHandle(SystemType)
  if nil == Handle then
    _SP.Logger.LogWarn("GameSubModuleBase:OnControllerFadeInAnimationEnd SystemType : " .. tostring(SystemType) .. " is not exist")
    return
  end
  Handle:OnSystemFunctionActiveFinish()
end

function GameSubModuleBase_UI:OnControllerFadeOutAnimationEnd(WidgetName, ControllerID, SystemType)
  self.Delegate_OnWidgetFadeOutAnimationEnd:Broadcast(WidgetName, ControllerID, SystemType)
  if nil == SystemType then
    return
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil == SystemFunctionController then
    return
  end
  local Handle = SystemFunctionController:RequestSystemFunctionHandle(SystemType)
  if nil == Handle then
    _SP.Logger.LogWarn("GameSubModuleBase:OnControllerFadeInAnimationEnd SystemType : " .. tostring(SystemType) .. " is not exist")
    return
  end
  Handle:OnSystemFunctionDeActiveFinish()
end

function GameSubModuleBase_UI:StartLoadAsset_OnConstruct_SubModuleBase(MainModuleConfig, SubModulePath, WaitingList)
  SubModuleBaseClass.StartLoadAsset_OnConstruct_SubModuleBase(self, MainModuleConfig, SubModulePath, WaitingList)
  if self:IsAutoLoadUIAssets() == true then
    self:LoadUIAssets(WaitingList)
  end
end

function GameSubModuleBase_UI:LoadUIAssets(WaitingList)
  self.UIViewModelAssetHandle = _SP.UIManager.UILoader:LoadViewModel_Static(self, self.SubModuleName, self.SubModulePath)
  if self.SubModuleConfig.WidgetPanelList ~= nil and #self.SubModuleConfig.WidgetPanelList > 0 then
    self.WaitingListHandle_Construct_Widgets = WaitingList:RegisterWaitingList(self.SubModulePath .. WaitingList_Widgets)
  end
  self:OnViewModelLoadFinish(self.UIViewModelAssetHandle)
end

function GameSubModuleBase_UI:IsAutoLoadUIAssets()
  return true
end

function GameSubModuleBase_UI:OnCoreTick_SubModuleBase(DeltaTime)
  SubModuleBaseClass.OnCoreTick_SubModuleBase(self, DeltaTime)
  if self.bCreatedViewModel == true then
    self.ViewModel = self.ViewModel or self:GetViewModel()
    self.ViewModel:OnCoreTick(DeltaTime)
  end
end

function GameSubModuleBase_UI:OnUnInitialize_SubModuleBase(MainModuleConfig)
  if _SP.LuaCoreTicker ~= nil and nil ~= _SP.LuaCoreTicker.NotifySubModuleUnregistered then
    _SP.LuaCoreTicker:NotifySubModuleUnregistered(self)
  end
  _SP.UIManager:UILog("GameSubModuleBase:OnUnInitialize_SubModuleBase CurrentMainModuleType : %s , SubModulePath : %s", tostring(MainModuleConfig.ModuleType), tostring(self.SubModulePath))
  self:ClearPathResidentPoolCounts()
  if nil ~= self.ControllerIDList then
    for i = 1, #self.ControllerIDList do
      _SP.UIManager.UILoader:DestroyCreatedUserWidget(self.ControllerIDList[i])
    end
  end
  _SP.UIManager.UILoader:DestroyCreatedUserWidgets_FromSubModule(self)
  local SystemList = self.SystemListConfig.value
  for i = 1, #SystemList do
    local SubSystem = self.SubSystems[SystemList[#SystemList - i + 1].SystemName]
    if nil ~= SubSystem then
      SubSystem:OnUnInitialize_SubModuleSystemBase()
    end
  end
  self:ReleaseAllProxies()
  self:OnUnInitialize(MainModuleConfig)
  if nil ~= self.Delegate_OnSubModuleUnInitialize then
    self.Delegate_OnSubModuleUnInitialize:Broadcast(self)
  end
  _SP.UIManager.UILoader:DestroyTargetViewModel(self.ViewModelID)
  if nil ~= self.UIWidgetAssetHandleList_Static then
    for i = 1, #self.UIWidgetAssetHandleList_Static do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(self.UIWidgetAssetHandleList_Static[i])
    end
    self.UIWidgetAssetHandleList_Static = nil
  end
  if nil ~= self.UIViewModelAssetHandle then
    _SP.UIManager.UILoader:ReleaseLoadedAsset(self.UIViewModelAssetHandle)
    self.UIViewModelAssetHandle = nil
  end
  if nil ~= self.UIWidgetAssetHandleList_Dynamic then
    for k, v in pairs(self.UIWidgetAssetHandleList_Dynamic) do
      _SP.UIManager:UILog("GameSubModuleBase_UI LoadUserWidgetFromUILoader_Dynamic Release : %s", tostring(v))
      _SP.UIManager.UILoader:ReleaseLoadedAsset_FromSubModule(k)
    end
    self.UIWidgetAssetHandleList_Dynamic = {}
  end
end

function GameSubModuleBase_UI:MarkLoadUserWidgetFromUILoader_Dynamic(HandleID, Path)
  if self.bPrepareLoading == true then
    return
  end
  self.UIWidgetAssetHandleList_Dynamic[HandleID] = Path
end

function GameSubModuleBase_UI:OnViewModelLoadFinish(LoadingHandle)
  _SP.UIManager:UILog("GameSubModuleBase_UI:OnViewModelLoadFinish LoadingHandle : %s", tostring(LoadingHandle))
  _SP.UIManager.UILoader:CreateViewModel(self.UIViewModelAssetHandle, self)
end

function GameSubModuleBase_UI:OnViewModelCreatedFinish(UIViewModelID)
  _SP.UIManager:UILog("GameSubModuleBase_UI:OnViewModelCreatedFinish SubModule : %s", tostring(self.SubModulePath))
  self.ViewModelID = UIViewModelID
  self.bPrepareLoading = true
  self.UIWidgetAssetHandleList_Static = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self, self.SubModuleConfig.WidgetPanelList, self.SubModulePath, self, self.OnUserWidgetLoadFinish)
  self.bPrepareLoading = false
  self.bCreatedViewModel = true
  local ViewModel = self:GetViewModel()
  if nil ~= ViewModel then
    ViewModel:SetParentSubModule(self)
  end
end

function GameSubModuleBase_UI:OnUserWidgetLoadFinish()
  _SP.UIManager:UILog("GameSubModuleBase_UI:OnUserWidgetLoadFinish SubModule : %s", tostring(self.SubModulePath))
  self.ControllerIDList = _SP.UIManager.UILoader:CreateUserWidget_Dynamic(self.UIWidgetAssetHandleList_Static, false, self, self.ViewModelID, self, self.OnUserWidgetCreateFinish)
end

function GameSubModuleBase_UI:OnUserWidgetCreateFinish()
  _SP.UIManager:UILog("GameSubModuleBase_UI:OnUserWidgetCreateFinish SubModule : %s", tostring(self.SubModulePath))
  if self.WaitingListHandle_Construct_Widgets ~= nil then
    self.WaitingListHandle_Construct_Widgets:OnWaitingOver()
    self.WaitingListHandle_Construct_Widgets = nil
  end
end

function GameSubModuleBase_UI:GetViewModel()
  if not self.bCreatedViewModel then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_UI:GetViewModel ViewModel is not created SubModulePath : %s", self.SubModulePath)
    return nil
  end
  if self.ViewModelID ~= nil then
    return _SP.UIManager:GetViewModel(self.ViewModelID)
  end
  return nil
end

return GameSubModuleBase_UI
