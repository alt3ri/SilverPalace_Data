local s_CSM_CAPUI_ConfirmAndPauseUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LevelInfoWidgetName = "UMG_ConfirmAndPauseUI_LevelInfoEntry"

local function AppendBuffDescList(BuffDescList, BuffDesc)
  if type(BuffDesc) ~= "table" then
    if BuffDesc then
      BuffDescList[#BuffDescList + 1] = BuffDesc
    end
    return
  end
  local SortedIndexList = {}
  for Index, _ in pairs(BuffDesc) do
    SortedIndexList[#SortedIndexList + 1] = Index
  end
  table.sort(SortedIndexList, function(Left, Right)
    return (tonumber(Left) or 0) < (tonumber(Right) or 0)
  end)
  for _, Index in ipairs(SortedIndexList) do
    local DescID = BuffDesc[Index]
    if DescID then
      BuffDescList[#BuffDescList + 1] = DescID
    end
  end
end

function s_CSM_CAPUI_ConfirmAndPauseUI:OnConstruct()
  self.MainBtnEventTbl = {
    [_SP.DataManager.DataEnumTypeConfig.PauseButton.Continue] = self.TryContinue,
    [_SP.DataManager.DataEnumTypeConfig.PauseButton.Rechallenge] = self.TryRechallenge,
    [_SP.DataManager.DataEnumTypeConfig.PauseButton.Save] = self.TrySave,
    [_SP.DataManager.DataEnumTypeConfig.PauseButton.Quit] = self.TryQuit,
    [_SP.DataManager.DataEnumTypeConfig.PauseButton.BattleTutorial] = self.TryOpenBattleTutorialInfo
  }
  self.ButtomBtnEventTbl = {
    [_SP.DataManager.DataEnumTypeConfig.PauseFeature.Setting] = self.OpenSetting,
    [_SP.DataManager.DataEnumTypeConfig.PauseFeature.Camera] = self.OpenCamera,
    [_SP.DataManager.DataEnumTypeConfig.PauseFeature.Unstuck] = self.TryUnstuck
  }
end

function s_CSM_CAPUI_ConfirmAndPauseUI:OnInitialize()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ConfirmAndPauseUI,
    AudioID = 0,
    WidgetName = "UMG_ConfirmAndPauseUI_Main"
  })
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
end

function s_CSM_CAPUI_ConfirmAndPauseUI:OnUnInitialize()
  for _, ControllerID in pairs(self.ControllerMap or {}) do
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
  end
  self.ControllerMap = {}
  for _, HandleID in pairs(self.LoadingHandleList or {}) do
    _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
  end
  self.LoadingHandleList = {}
  self.HandleProxy = nil
  self.PauseButtonTextMap = nil
end

function s_CSM_CAPUI_ConfirmAndPauseUI:OnSystemFunctionLoad(Params, WaitingList)
  local ParamsVars = Params.LoadParams.PauseUI
  if not ParamsVars then
    _SP.Logger.LogWarn("s_CSM_CAPUI_ConfirmAndPauseUI:OnSystemFunctionLoad Params invalid")
    self:TryExitSystem()
    return
  end
  self.PauseParam = ParamsVars.PauseParam
  self.PauseType = self.PauseParam.PauseType or self.SubModuleConfig.DefaultPauseType
  local PauseTypeRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CommonPause, self.PauseType)
  if not PauseTypeRow then
    _SP.Logger.LogCfgError("C_CommonPause", self.PauseType, nil, "s_CSM_CAPUI_ConfirmAndPauseUI:OnSystemFunctionLoad, PauseType:%q invalid", self.PauseType)
    self:TryExitSystem()
    return
  end
  self.PauseButtonTextMap = {
    [1] = PauseTypeRow.ContinueTextID,
    [2] = PauseTypeRow.RechallengeTextID,
    [3] = PauseTypeRow.SaveTextID,
    [4] = PauseTypeRow.QuitTextID,
    [5] = PauseTypeRow.BattleTutorialTextID or self.SubModuleConfig.BattleTutorialTextID
  }
  self:_CheckAndLoadWidget(self.PauseType, WaitingList)
end

function s_CSM_CAPUI_ConfirmAndPauseUI:OnSystemFunctionActive(Params, WaitingList)
  if not self.PauseType then
    _SP.Logger.LogWarn("s_CSM_CAPUI_ConfirmAndPauseUI:OnSystemFunctionActive PauseType is nil")
    return
  end
  local PauseUIController = self.ViewModel:GetWidgetLuaObject("UMG_ConfirmAndPauseUI_Main")
  for k, v in pairs(self.WidgetInfoToLoad or {}) do
    local Widget = self.ViewModel:GetWidgetBlueprintObjectByID(self.ControllerMap[k])
    if not Widget then
      _SP.Logger.LogWarn("s_CSM_CAPUI_ConfirmAndPauseUI:OnSystemFunctionActive can not find Widget for ControllerID:%q", self.ControllerMap[k])
      return
    end
    PauseUIController:AddChild(v.SlotName, Widget)
    self.ViewModel:OpenWidgetByID(self.ControllerMap[k])
  end
  self.ParentSubModule:OpenWidget("UMG_ConfirmAndPauseUI_Main")
end

function s_CSM_CAPUI_ConfirmAndPauseUI:OnSystemFunctionDeActive(Params, WaitingList)
  if self.ControllerMap then
    for _, ControllerID in pairs(self.ControllerMap) do
      self.ViewModel:CloseWidgetByID(ControllerID)
    end
  end
  self.ParentSubModule:CloseWidget("UMG_ConfirmAndPauseUI_Main")
end

function s_CSM_CAPUI_ConfirmAndPauseUI:OnSystemFunctionUnLoad(Params, WaitingList)
  self.PauseType = nil
  for _, ControllerID in pairs(self.ControllerMap or {}) do
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
  end
  self.ControllerMap = {}
  for _, HandleID in pairs(self.LoadingHandleList or {}) do
    _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
  end
  self.LoadingHandleList = {}
  self.WidgetInfoToLoad = nil
  self.HandleProxy = nil
end

function s_CSM_CAPUI_ConfirmAndPauseUI:CollectLevelInfoBuffDescList()
  local BuffDescList = {}
  local Dispatcher = self:GetOtherSubModule("DungeonUIDispatcher")
  if not Dispatcher or not Dispatcher.GetCurAbyssLayerID then
    return BuffDescList
  end
  local CurLayerID = Dispatcher:GetCurAbyssLayerID()
  if not CurLayerID then
    return BuffDescList
  end
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable, CurLayerID)
  if Config then
    AppendBuffDescList(BuffDescList, Config.BuffDesc)
  end
  return BuffDescList
end

function s_CSM_CAPUI_ConfirmAndPauseUI:_CheckAndLoadWidget(PauseType, WaitingList)
  local PauseTypeRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CommonPause, PauseType)
  if PauseTypeRow and PauseTypeRow.SubWidgetList then
    self.WidgetInfoToLoad = {}
    for _, WidgetTypeID in pairs(PauseTypeRow.SubWidgetList) do
      local WidgetTypeInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_PauseWidgetType, WidgetTypeID)
      if WidgetTypeInfo then
        local BuffDescList
        if WidgetTypeInfo.WidgetName == LevelInfoWidgetName then
          BuffDescList = self:CollectLevelInfoBuffDescList()
        end
        if BuffDescList and 0 == #BuffDescList then
          _SP.Logger.LogFormat("[DEBUG-LOG] pause level info skipped widget=%s buff=0", tostring(WidgetTypeInfo.WidgetName))
        else
          local WidgetInfo = {
            WidgetName = WidgetTypeInfo.WidgetName,
            WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
            WidgetPath = WidgetTypeInfo.WidgetPath,
            ZOrder = 0,
            LuaFile = WidgetTypeInfo.ControllerPath,
            SystemName = self.SubSystemName,
            SlotName = WidgetTypeInfo.SlotName
          }
          table.insert(self.WidgetInfoToLoad, WidgetInfo)
        end
      end
    end
    self.LoadingHandleList = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, self.WidgetInfoToLoad, self.SubSystemName, self, self._OnLoadFinish)
    if next(self.LoadingHandleList) then
      self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubSystemPath .. tostring("LoadWidget"))
      _SP.Logger.Log("s_CSM_CAPUI_ConfirmAndPauseUI:_CheckAndLoadWidget Begin load widgets")
    end
  else
    _SP.Logger.Log("s_CSM_CAPUI_ConfirmAndPauseUI:_CheckAndLoadWidget, no widget need to load")
  end
end

function s_CSM_CAPUI_ConfirmAndPauseUI:_OnLoadFinish()
  _SP.Logger.Log("s_CSM_CAPUI_ConfirmAndPauseUI:OnLoadFinish")
  self.ControllerMap = _SP.UIManager.UILoader:CreateUserWidget_Dynamic(self.LoadingHandleList, true, self.ParentSubModule, self.ViewModel.ViewModelID, self, self._OnCreatedFinish)
end

function s_CSM_CAPUI_ConfirmAndPauseUI:_OnCreatedFinish()
  _SP.Logger.Log("s_CSM_CAPUI_ConfirmAndPauseUI:OnCreatedFinish")
  self.LoadingHandleList = {}
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_CAPUI_ConfirmAndPauseUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_CAPUI_ConfirmAndPauseUI:GetPauseType()
  return self.PauseType
end

function s_CSM_CAPUI_ConfirmAndPauseUI:GetPauseFeatureKey()
  local PauseTypeInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CommonPause, self.PauseType)
  if PauseTypeInfo and PauseTypeInfo.FeatureInfoKey then
    local ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
    if ConfirmAndPauseModule then
      local bVisible, Reason = ConfirmAndPauseModule:GetFeatureInfoVisible()
      if not bVisible then
        _SP.Logger.LogFormat("s_CSM_CAPUI_ConfirmAndPauseUI:GetPauseFeatureKey FeatureInfo hidden, Reason: %s", Reason or "nil")
        return nil
      end
    end
    return PauseTypeInfo.FeatureInfoKey
  end
  return nil
end

function s_CSM_CAPUI_ConfirmAndPauseUI:GetPauseButtonList()
  local PauseTypeInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CommonPause, self.PauseType)
  if nil == PauseTypeInfo then
    _SP.Logger.LogWarn("s_CSM_CAPUI_ConfirmAndPauseUI:GetPauseButtonList PauseTypeInfo is nil")
    return {}
  end
  local TargetButtonList = PauseTypeInfo.ButtonList
  if self:CheckInDungeonBattle() and PauseTypeInfo.BattleStartButtonList then
    _SP.Logger.Log("s_CSM_CAPUI_ConfirmAndPauseUI:GetPauseButtonList PauseTypeInfo.BattleStartButtonList")
    TargetButtonList = PauseTypeInfo.BattleStartButtonList
  end
  if nil == TargetButtonList then
    _SP.Logger.LogWarn("s_CSM_CAPUI_ConfirmAndPauseUI:GetPauseButtonList ButtonList invalid")
    return {}
  end
  if self:CheckWorldCondition_bNeedDisableQuitBattle() then
    local Result = {}
    for _, v in ipairs(TargetButtonList) do
      if v ~= _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
        table.insert(Result, v)
      end
    end
    return Result
  end
  return TargetButtonList
end

function s_CSM_CAPUI_ConfirmAndPauseUI:GetPauseFeatureList()
  local PauseTypeInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CommonPause, self.PauseType)
  if PauseTypeInfo and PauseTypeInfo.FeatureList then
    if self:CheckWorldCondition_bNeedDisableQuitBattle() or self:CheckWorldCondition_bNeedDisableUnstuck() then
      local Result = {}
      for _, v in ipairs(PauseTypeInfo.FeatureList) do
        if v ~= _SP.DataManager.DataEnumTypeConfig.PauseFeature.Unstuck then
          table.insert(Result, v)
        end
      end
      return Result
    end
    return PauseTypeInfo.FeatureList
  else
    _SP.Logger.LogWarn("s_CSM_CAPUI_ConfirmAndPauseUI:GetPauseFeatureList PauseTypeInfo.FeatureList invalid")
    return {}
  end
end

function s_CSM_CAPUI_ConfirmAndPauseUI:ExcuteMainBtnEvent(Enum)
  local Func = self.MainBtnEventTbl[Enum]
  if nil ~= Func then
    Func(self)
  else
    _SP.Logger.LogWarn("s_CSM_CAPUI_ConfirmAndPauseUI:ExcuteMainBtnEvent: Func is nil")
  end
end

function s_CSM_CAPUI_ConfirmAndPauseUI:TryContinue()
  self:TryExitSystem()
  self:_ExecuteCallBack(_SP.DataManager.DataEnumTypeConfig.PauseButton.Continue)
end

function s_CSM_CAPUI_ConfirmAndPauseUI:TryRechallenge()
  self:TryExitSystem()
  self:_ExecuteCallBack(_SP.DataManager.DataEnumTypeConfig.PauseButton.Rechallenge)
end

function s_CSM_CAPUI_ConfirmAndPauseUI:TrySave()
  self:_ExecuteCallBack(_SP.DataManager.DataEnumTypeConfig.PauseButton.Save)
end

function s_CSM_CAPUI_ConfirmAndPauseUI:TryOpenBattleTutorialInfo()
  _SP.SystemFunctionController:SwitchMutexGroup("BattleTutorialInfoUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "s_CSM_CAPUI_ConfirmAndPauseUI", {}, false)
end

function s_CSM_CAPUI_ConfirmAndPauseUI:TryQuit()
  if self.PauseType == _SP.DataManager.DataEnumTypeConfig.PauseType.WantedPoster then
    local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
    if not WantedPosterGameplayModule then
      _SP.Logger.LogFormat("s_CSM_CAPUI_ConfirmAndPauseUI:TryQuit WantedPosterGameplayModule is nil")
      return
    end
    local Step = WantedPosterGameplayModule:GetWantedStepInfo().CurrentStepInfo.Step
    local Status = WantedPosterGameplayModule:GetWantedStepInfo().CurrentStepInfo.Status
    if Status < _SP.MsgEnum.EnmWantedStepStatus.ENM_WSS_FINISHED then
      Step = Step - 1
    end
    if 0 == Step then
      local WantedPosterSettlement_SubModule = self:GetOtherSubModule("WantedPosterSettlement")
      if not WantedPosterSettlement_SubModule then
        _SP.Logger.LogWarn("s_CSM_CAPUI_ConfirmAndPauseUI : WantedPosterSettlement_SubModule is nil")
        return
      end
      WantedPosterSettlement_SubModule:CloseWPSettlementConfirmPopup(true)
    else
      WantedPosterGameplayModule:EndGameplay()
    end
    return
  end
  local popUpSubModule = self:GetOtherSubModule("Popup")
  if not popUpSubModule then
    _SP.Logger.LogFormat("s_CSM_CAPUI_ConfirmAndPauseUI:TryQuit popUpSubModule is nil")
    return
  end
  local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
  if not popSystem then
    _SP.Logger.LogFormat("s_CSM_CAPUI_ConfirmAndPauseUI:TryQuit popSystem is nil")
    return
  end
  local PauseTypeInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CommonPause, self.PauseType)
  if not PauseTypeInfo then
    _SP.Logger.LogFormat("s_CSM_CAPUI_ConfirmAndPauseUI:TryQuit PauseTypeInfo is nil")
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(PauseTypeInfo.QuitTitleID)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(PauseTypeInfo.QuitContentID)
  args.ConfirmDescId = PauseTypeInfo.QuitConfirmBtnID
  args.CancelDescId = PauseTypeInfo.QuitCancelBtnID
  args.luaObject = self
  args.confirmCallBack = self.Quit_Internal
  
  function args.cancelCallBack()
  end
  
  popSystem:OnOpenDialog(args)
end

function s_CSM_CAPUI_ConfirmAndPauseUI:Quit_Internal()
  self:TryExitSystem()
  self:_ExecuteCallBack(_SP.DataManager.DataEnumTypeConfig.PauseButton.Quit)
end

function s_CSM_CAPUI_ConfirmAndPauseUI:_ExecuteCallBack(PauseButtonEnum)
  if self.PauseParam.LuaObject and self.PauseParam.PauseButtonCallback then
    _SP.Logger.LogFormat("s_CSM_CAPUI_ConfirmAndPauseUI:TrySave: Call PauseButtonCallback")
    self.PauseParam.PauseButtonCallback(self.PauseParam.LuaObject, PauseButtonEnum)
  end
  local ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
  if ConfirmAndPauseModule then
    ConfirmAndPauseModule:GetConfirmAndPauseSystem().OnButtonActionDelegate:Broadcast(PauseButtonEnum)
  end
end

function s_CSM_CAPUI_ConfirmAndPauseUI:ExcuteButtomBtnEvent(Enum)
  local Func = self.ButtomBtnEventTbl[Enum]
  if nil ~= Func then
    Func(self)
  else
    _SP.Logger.LogWarn("s_CSM_CAPUI_ConfirmAndPauseUI:ExcuteButtomBtnEvent: Func is nil")
  end
end

function s_CSM_CAPUI_ConfirmAndPauseUI:OpenSetting()
  _SP.SystemFunctionController:ExecuteSystemJump(11603, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function s_CSM_CAPUI_ConfirmAndPauseUI:OpenCamera()
  local PhotoModule = self:GetOtherSubModule("PhotoModule")
  if PhotoModule then
    PhotoModule:StartNormalPhoto(PhotoModule.SubModuleConfig.OpenPhotoSource.GamePauseUI)
  end
end

function s_CSM_CAPUI_ConfirmAndPauseUI:TryUnstuck()
  local HorseRaceModule = self:GetOtherSubModule("HorseRaceGameplay")
  if HorseRaceModule then
    self:TryExitSystem()
    HorseRaceModule:RelieveStagnate()
    return
  end
  local ModuleType = _SP.ModuleManager.CurrentModuleType
  if ModuleType == _SP.CommonDefine.ModuleType.Story then
    local StoryModule = _SP.ModuleManager:GetSubModule("Story")
    if nil ~= StoryModule then
      _SP.Logger.Log(string.format("s_CSM_CAPUI_ConfirmAndPauseUI:TryUnstuck, Story"))
      self:TryExitSystem()
      StoryModule:Rechallenge()
      return
    end
  end
  self:TryExitSystem()
  _SP.SystemFunctionController:SwitchFloatingGroup("GetAwayFromStuck", "active_reason", {}, false)
end

function s_CSM_CAPUI_ConfirmAndPauseUI:CheckInDungeonBattle()
  if self.DungeonModule then
    local DungeonProcessSystem = self.DungeonModule:GetDungeonProcessSystem()
    if DungeonProcessSystem then
      return DungeonProcessSystem:IsInDungeonBattle()
    end
  else
    local ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
    if ConfirmAndPauseModule then
      return ConfirmAndPauseModule:HasEnteredFightWorldState()
    end
  end
  return false
end

function s_CSM_CAPUI_ConfirmAndPauseUI:CheckWorldCondition_bNeedDisableQuitBattle()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if not WorldRegionModule then
    return false
  end
  local WorldID = WorldRegionModule:GetCurrentWorldID()
  local WorldData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WorldData, WorldID)
  if WorldData then
    local WorldStateList = {
      [UE.EWorldState.EWS_Fight] = true,
      [UE.EWorldState.EWS_PreFight] = true,
      [UE.EWorldState.EWS_PostFight] = true
    }
    local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
    if WorldStateList[CurrentWorldState] then
      if true == WorldData.bDisableQuitBattle then
        return true
      end
    elseif true == WorldData.bDisableQuit then
      return true
    end
  end
  return false
end

function s_CSM_CAPUI_ConfirmAndPauseUI:CheckWorldCondition_bNeedDisableUnstuck()
  local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if not SystemStateObserverModule then
    _SP.Logger.LogWarn("s_CSM_CAPUI_ConfirmAndPauseUI:CheckWorldCondition_bNeedDisableUnstuck SystemStateObserverModule is nil")
    return false
  end
  local CurrentSystemState = SystemStateObserverModule:GetConditionState(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Fighting)
  return true == CurrentSystemState
end

return s_CSM_CAPUI_ConfirmAndPauseUI
