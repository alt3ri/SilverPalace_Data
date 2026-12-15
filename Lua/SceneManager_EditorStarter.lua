local SceneManager_EditorStarter = {}
SceneManager_EditorStarter.SceneManagerConfig = require("Global/GlobalSystem/SceneManager/SceneManagerConfig")
local SwitchState = UE.ESPGameMainLevelSwitchState
local funtbl = {
  [SwitchState.BreakOut] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.Normal")
    self:OnBreakOut()
  end,
  [SwitchState.BeforeShowLoading] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.BeforeShowLoading")
  end,
  [SwitchState.ShowLoading] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.ShowLoading")
    if not self.LoadingInfo.bCustomeLoading then
      self:ShowLoading()
    end
  end,
  [SwitchState.AfterShowLoading] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.AfterShowLoading")
  end,
  [SwitchState.UnInitializeMainModule] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.UnInitializeMainModule")
  end,
  [SwitchState.ConstructMainModule] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.ConstructMainModule")
  end,
  [SwitchState.AfterTravelMainLevel] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.AfterTravelMainLevel")
  end,
  [SwitchState.BeforeHideLoading] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.BeforeHideLoading")
  end,
  [SwitchState.OnInitNetworkData] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.OnInitNetworkData")
  end,
  [SwitchState.InitializeMainModule] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.BeforeHideLoading")
  end,
  [SwitchState.HideLoading] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.HideLoading")
  end,
  [SwitchState.AfterHideLoading] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.AfterHideLoading")
  end,
  [SwitchState.SwitchMainLevelOver] = function(self)
    _SP.Logger.Log("SceneManager_EditorStarter:RealSwitchState SwitchState.SwitchMainLevelOver")
    self:SwitchMainLevelOver(self.LoadingInfo.CurrentMainLevel, self.LoadingInfo.SwitchToMainLevel)
  end
}

function SceneManager_EditorStarter:OnInitialize(SwitchToMainLevelPath, SwitchToModule)
  self.WaitingList = _SP.DeclarationUtil:WaitingList()
  self.WaitingList:OnInitialize()
  self.LoadingInfo = {
    bCustomeLoading = false,
    CurrentState = SwitchState.None,
    SwitchToMainLevel = SwitchToMainLevelPath,
    SwitchToModule = SwitchToModule,
    StateStack = {},
    callback = nil,
    callbackobject = nil,
    CurrentMainLevel = nil,
    FromModule = _SP.CommonDefine.ModuleType.None,
    SwitcherWaitingMap = {},
    WaitingList = self.WaitingList
  }
  self.WaitingList.Delegate_OnWaitingListOverCallBack:Bind(self, self.OnCurrentStateWaitingListWaitingOver)
  self:AppendState(SwitchState.BeforeShowLoading)
  self.CppWaitingListEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAllCppModuleWaitingListOver, self, self.OnAllCppModuleWaitingListOver)
end

function SceneManager_EditorStarter:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.CppWaitingListEventID)
end

function SceneManager_EditorStarter:OnAllCppModuleWaitingListOver()
  self.WaitingList:OnWaitingCountDown(UE.ULuaEventCenter:StaticClass():GetName())
end

function SceneManager_EditorStarter:OnFastCoreTick(DeltaTime)
  if #self.LoadingInfo.StateStack > 0 then
    local stackstate = self.LoadingInfo.StateStack[1]
    table.remove(self.LoadingInfo.StateStack, 1)
    self:RealSwitchState(stackstate)
  end
  self.WaitingList:CheckAndExecuteWaitingList()
end

function SceneManager_EditorStarter:CheckCurrentStateIsOver()
  if self:CheckCurrentStateWaitingMapIsEmpty(self.LoadingInfo.CurrentState) == true then
    self:OnCurrentStateWaitingListWaitingOver()
  end
end

function SceneManager_EditorStarter:OnCurrentStateWaitingListWaitingOver()
  local TickFunTable = {
    [SwitchState.BreakOut] = function()
    end,
    [SwitchState.BeforeShowLoading] = function()
      self:AppendState(SwitchState.ShowLoading)
    end,
    [SwitchState.ShowLoading] = function()
      local LoadingWidget = _SP.UIManager.CommonLoadingWidget
      if LoadingWidget then
        if LoadingWidget.Image_LoadingBG then
          LoadingWidget.Image_LoadingBG:SetColorAndOpacity(UE.FLinearColor(0, 0, 0, 1))
        end
        if LoadingWidget.Image_LoadingBG_1 then
          LoadingWidget.Image_LoadingBG_1:SetColorAndOpacity(UE.FLinearColor(0, 0, 0, 1))
        end
      end
      self:AppendState(SwitchState.AfterShowLoading)
    end,
    [SwitchState.AfterShowLoading] = function()
      self:AppendState(SwitchState.UnInitializeMainModule)
      _SP.InitConfig:InitializeStartUpDevCppConfig()
      _SP.InitConfig:InitializeCppConfig()
    end,
    [SwitchState.UnInitializeMainModule] = function()
      self:AppendState(SwitchState.ConstructMainModule)
    end,
    [SwitchState.ConstructMainModule] = function()
      self:AppendState(SwitchState.AfterTravelMainLevel)
    end,
    [SwitchState.AfterTravelMainLevel] = function()
      self:AppendState(SwitchState.BeforeHideLoading)
    end,
    [SwitchState.BeforeHideLoading] = function()
      self:AppendState(SwitchState.OnInitNetworkData)
    end,
    [SwitchState.OnInitNetworkData] = function()
      self:AppendState(SwitchState.InitializeMainModule)
    end,
    [SwitchState.InitializeMainModule] = function()
      self:AppendState(SwitchState.HideLoading)
    end,
    [SwitchState.HideLoading] = function()
      self:AppendState(SwitchState.AfterHideLoading)
      if not self.LoadingInfo.bCustomeLoading then
        self:HideLoading()
      end
    end,
    [SwitchState.AfterHideLoading] = function()
      self:AppendState(SwitchState.SwitchMainLevelOver)
    end,
    [SwitchState.SwitchMainLevelOver] = function()
    end
  }
  local func = TickFunTable[self.LoadingInfo.CurrentState]
  if type(func) == "function" then
    func(self)
  end
end

function SceneManager_EditorStarter:CheckCurrentStateWaitingMapIsEmpty(CurrentState)
  return self.WaitingList:CheckWaitingListIsEmpty()
end

function SceneManager_EditorStarter:ShowLoading()
  _SP.UIManager:ShowLoadingWidget(self.LoadingInfo.FromModule, self.LoadingInfo.SwitchToModule, _SP.CommonDefine.CommonLoadingType.SwitchModule)
  _SP.OwningGameInstance:ShowLoading()
end

function SceneManager_EditorStarter:HideLoading()
  _SP.UIManager:HideLoadingWidget()
end

function SceneManager_EditorStarter:CheckCurrentMainLevel()
  local world = _SP.GetWorld()
  local name = UE.UGameplayStatics.GetCurrentLevelName(world, true)
  if name == self.CurrentMainLevel then
    _SP.Logger.Log("SceneManager:CheckCurrentMainLevel true")
  else
    _SP.Logger.Log(string.format("SceneManager:CheckCurrentMainLevel false CurrentMainLevel : %s LevelName : %s", self.CurrentMainLevel, name))
  end
end

function SceneManager_EditorStarter:AppendState(TargetState)
  table.insert(self.LoadingInfo.StateStack, TargetState)
end

function SceneManager_EditorStarter:RealSwitchState(TargetState)
  local func = funtbl[TargetState]
  if type(func) == "function" then
    func(self)
  end
  self.LoadingInfo.CurrentState = TargetState
  self:BroadcastSwitchStateChange(TargetState, self.LoadingInfo.SwitchToModule)
end

function SceneManager_EditorStarter:SwitchMainLevelOver(FromMainLevel, ToMainLevel)
  _SP.SceneManager:OnMainLevelSwitchOver(FromMainLevel, ToMainLevel)
  _SP.OwningGameInstance:HideLoading()
end

function SceneManager_EditorStarter:BroadcastSwitchStateChange(ArriveState, SwitchToTargetModuleType)
  _SP.Logger.Log("SceneManager_EditorStarter:BroadcastSwitchStateChange")
  self.WaitingList:StopCheck()
  self.WaitingList:EmptyWaitingList()
  _SP.SceneManager.OnMainLevelSwitchStateChange:Broadcast(SwitchToTargetModuleType, ArriveState, self.WaitingList)
  local LuaEventCenter = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.ULuaEventCenter.StaticClass())
  local LevelName = UE.USPGameLuaFunctionLibrary.LongPackageNameToFilename(self.LoadingInfo.SwitchToMainLevel)
  local CPPRegisterList = LuaEventCenter:OnMainSceneSwitchStateChange(LevelName, ArriveState)
  for i = 1, CPPRegisterList:Num() do
    self.WaitingList:RegisterWaitingList(CPPRegisterList:Get(i))
  end
  if ArriveState == SwitchState.ShowLoading then
    _SP.GlobalManager:StartSystemAsyncLoadAsset(self.WaitingList)
  elseif ArriveState == SwitchState.ConstructMainModule then
    self.WaitingList:RegisterWaitingList(self.SceneManagerConfig.MainModuleLoadingKey)
    _SP.ModuleManager:SwitchMainModule(self.LoadingInfo.SwitchToModule)
  elseif ArriveState == SwitchState.InitializeMainModule then
    _SP.ModuleManager.Delegate_OnMainModuleInitializeOver:Bind(self, self.OnMainModuleInitializeOver)
    self.WaitingList:RegisterWaitingList(self.SceneManagerConfig.MainModuleInitializeKey)
    _SP.ModuleManager:InitializeMainModule()
  elseif ArriveState == SwitchState.OnInitNetworkData then
    _SP.ModuleManager.Delegate_OnMainModuleInitNetDataOver:Bind(self, self.OnMainModuleInitNetDataOver)
    self.WaitingList:RegisterWaitingList(self.SceneManagerConfig.MainModuleInitNetworkDataKey)
    _SP.ModuleManager:InitializeMainModuleNetworkData()
  end
  self.WaitingList:StartCheck()
end

function SceneManager_EditorStarter:OnMainModuleInitializeOver()
  _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:OnMainModuleInitializeOver")
  _SP.ModuleManager.Delegate_OnMainModuleInitializeOver:UnBind()
  self.WaitingList:OnWaitingCountDown(self.SceneManagerConfig.MainModuleInitializeKey)
end

function SceneManager_EditorStarter:OnMainModuleInitNetDataOver()
  _SP.Logger.LogWithGFrameNumber("MainLevelSwitcher:OnMainModuleInitNetDataOver")
  _SP.ModuleManager.Delegate_OnMainModuleInitNetDataOver:UnBind()
  self.WaitingList:OnWaitingCountDown(self.SceneManagerConfig.MainModuleInitNetworkDataKey)
end

function SceneManager_EditorStarter:OnMainModuleSwitchOver()
  _SP.ModuleManager.Delegate_OnMainModuleInitializeOver:UnBind()
  self.WaitingList:OnWaitingCountDown(self.SceneManagerConfig.MainModuleLoadingKey)
end

return SceneManager_EditorStarter
