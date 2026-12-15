local s_WP_WPHUD_WantedPosterHUD = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPHUD_WantedPosterHUD:OnConstruct(waitingList)
  self.RegisterUIHandleList = {}
  self.MulticastDelegate_OnBattleEndPopupEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.AudioIdTab = {
    14293,
    30014,
    30013
  }
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.MultiCastDelegate_InitDataFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnKilledMonsterCountChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPlayerTakenMonsterDamageHitCountChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CurKilledMonsterCount = 0
  self.CurKilledTotalMonsterCount = 0
  self.CurPlayerTakenMonsterDamageHitCount = 0
  self.bShowCountdown = false
  self.bInBattle = false
  self.BattleDescID = nil
  self.bIsUninjuredBattle = false
  self.bIsZombieBattle = false
  self.CurZombieBattleInfo = nil
end

function s_WP_WPHUD_WantedPosterHUD:OnInitialize(waitingList)
  self.ProgressTips_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WPUI_ProgressTips")
  self.HilbertHotelExploreHUD_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WPUI_HUD")
  self.ReactorWidget_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_ReactorWidget")
  self:InitCountdownController()
  self.RegisterUIHandleList = {}
  self.CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if self.CommonUISubModule then
    self.Controller_TraceInfo = self.CommonUISubModule:GetTraceInfoController("WantedPosterHUDFight")
    self.Controller_TraceInfo:SetIconName("Normal")
  end
  self.Timer_DelayOpenCountdown = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_DelayOpenCountdown:Bind(self, self.DelayOpenCountdown)
  self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if self.WantedPosterGameplayModule then
    self.WantedPosterState = self.WantedPosterGameplayModule.SubModuleConfig.EState
    self.OnWantedPosterStateChangeHandle = self.WantedPosterGameplayModule:RegisterStateChangedEvent(self, self.OnWantedPosterStateChange)
    self.OnWantedPosterStepUpdateHandle = self.WantedPosterGameplayModule:RegisterStepUpdateEvent(self, self.OnWantedPosterStepUpdate)
    self.OnBattleSuccessHandle = self.WantedPosterGameplayModule:RegisterStepBattleSuccessEvent(self, self.OnBattleSuccess)
    self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  end
  self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterHUD,
    WidgetName = "UMG_WP_HilbertHotelExploreHUD"
  })
  self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterHUD_RoomInfo,
    WidgetName = "UMG_WP_HilbertHUDInfo_DifficultyText_V2"
  })
  self.BattleReactorProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterReactorUI,
    WidgetName = "UMG_WP_ReactorWidget"
  })
  self.MainHUDSwitchHandle = nil
  self.bIsFirstEventBegin = true
end

function s_WP_WPHUD_WantedPosterHUD:OnUnInitialize()
  self:UnInitCountdownController()
  if self.Controller_TraceInfo then
    self.Controller_TraceInfo:Release()
  end
  if self.WantedPosterGameplayModule then
    self.WantedPosterGameplayModule:UnregisterStateChangedEvent(self.OnWantedPosterStateChangeHandle)
    self.WantedPosterGameplayModule:UnregisterStepUpdateEvent(self.OnWantedPosterStepUpdateHandle)
    self.WantedPosterGameplayModule:UnRegisterStepBattleSuccessEvent(self.OnBattleSuccessHandle)
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
end

function s_WP_WPHUD_WantedPosterHUD:OnCoreTick(DeltaTime)
  self:UpdateCountdownTime()
  self:CheckHideCountDown()
  self.Timer_DelayOpenCountdown:TickEvent(DeltaTime)
  self:UpdateBattleTrackInfo()
end

function s_WP_WPHUD_WantedPosterHUD:TryExitWantedPosterMode()
end

function s_WP_WPHUD_WantedPosterHUD:CancelExitWantedPosterMode()
end

function s_WP_WPHUD_WantedPosterHUD:OnActive()
  self:InitData()
  self.MultiCastDelegate_InitDataFinish:Broadcast()
  self:UpdateTrackTargetInfo()
end

function s_WP_WPHUD_WantedPosterHUD:InitData()
  self.CurMaxProgress = 0
  local WantedStepInfo = self.WantedPosterGameplayModule:GetWantedStepInfo()
  local RouteID = WantedStepInfo.RouterID
  local P_WantedPosterProcessTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterProcessTable)
  if not P_WantedPosterProcessTable then
    return
  end
  local CurMaxStepInfo = {StepCount = -1, StepType = 1}
  for _, Config in pairs(P_WantedPosterProcessTable) do
    if Config.RouteID == RouteID and Config.StepCount and CurMaxStepInfo.StepCount < Config.StepCount then
      CurMaxStepInfo.StepCount = Config.StepCount
      CurMaxStepInfo.StepType = Config.StepType
    end
  end
  if 2 == CurMaxStepInfo.StepType then
    self.CurMaxProgress = CurMaxStepInfo.StepCount - 1
  else
    self.CurMaxProgress = CurMaxStepInfo.StepCount
  end
end

function s_WP_WPHUD_WantedPosterHUD:OnClear(waitingList)
end

function s_WP_WPHUD_WantedPosterHUD:OnInitializeNetworkData(waitingList)
end

function s_WP_WPHUD_WantedPosterHUD:OnWantedPosterStateChange(OldState, NewState)
  _SP.Logger.Log("s_WP_WPHUD_WantedPosterHUD:OnWantedPosterStateChange")
  self.bInBattle = false
  if NewState == self.WantedPosterState.InBattle then
    self.bIsFirstEventBegin = false
    if self.ProgressTips_Lua then
      self.ProgressTips_Lua:OnBattleStart()
    end
    self.CurKilledMonsterCount = 0
    self.CurPlayerTakenMonsterDamageHitCount = 0
    self:UpdateBattleTargetDescID()
    self.bInBattle = true
    if self.WantedPosterGameplayModule:IsZombieBattle() then
      self.bIsZombieBattle = true
      self.CurZombieBattleInfo = {}
      local ZombieBattleTargetList = self.WantedPosterGameplayModule:GetZombieBattleData()
      self.CurZombieBattleInfo.TargetList = ZombieBattleTargetList or {}
      self.CurZombieBattleInfo.CurCounter = 0
      self.CurZombieBattleInfo.TargetList[1] = self.CurZombieBattleInfo.TargetList[1] or 20
      self.CurZombieBattleInfo.TargetList[2] = self.CurZombieBattleInfo.TargetList[2] or 40
      self.CurZombieBattleInfo.TargetList[3] = self.CurZombieBattleInfo.TargetList[3] or 60
    elseif self.WantedPosterGameplayModule:IsUninjuredBattle() then
      self.bIsUninjuredBattle = true
      self.CurZombieBattleInfo = {}
      local UninjuredBattleTargetList = self.WantedPosterGameplayModule:GetUninjuredBattleData()
      self.CurZombieBattleInfo.TargetList = UninjuredBattleTargetList or {}
      self.CurZombieBattleInfo.CurCounter = 0
      self.CurZombieBattleInfo.TargetList[1] = self.CurZombieBattleInfo.TargetList[1] or 3
      self.CurZombieBattleInfo.TargetList[2] = self.CurZombieBattleInfo.TargetList[2] or 5
      self.CurZombieBattleInfo.TargetList[3] = self.CurZombieBattleInfo.TargetList[3] or 10
    else
      self.CurZombieBattleInfo = nil
      self.bIsZombieBattle = false
      self.bIsUninjuredBattle = false
    end
    if self.Controller_TraceInfo then
      self.Controller_TraceInfo:SetIconName("Fight")
      self.Controller_TraceInfo:Activate()
    end
    self:CheckCountDown()
    if self.ReactorWidget_Lua then
      self.ReactorWidget_Lua:SetUseBeginValue(false)
    end
  elseif NewState == self.WantedPosterState.InAllDie then
    if self.ReactorWidget_Lua then
      self.ReactorWidget_Lua:SetUseBeginValue(true)
    end
  elseif OldState == self.WantedPosterState.InBattle then
    if self.bIsZombieBattle or self.bIsUninjuredBattle then
      self.bIsZombieBattle = false
      self.bIsUninjuredBattle = false
      self.ViewModel:CloseWidget("UMG_WP_Horde_HUDIntegralTop")
    end
    self:UpdateTrackTargetInfo()
  end
end

function s_WP_WPHUD_WantedPosterHUD:OnEnterWorldState(FromStateObj, ToStateObj)
  _SP.Logger.Log("s_WP_WPHUD_WantedPosterHUD:OnEnterWorldState")
  if (ToStateObj and ToStateObj.EWS == UE.EWorldState.EWS_Normal or ToStateObj and ToStateObj.EWS == UE.EWorldState.EWS_UISystem) and self.MainHUDSwitchHandle then
    self.MainHUDSwitchHandle:OnSystemExit()
    self.MainHUDSwitchHandle = nil
  end
end

function s_WP_WPHUD_WantedPosterHUD:OnBattleSuccess()
  if self.ProgressTips_Lua then
    self.ProgressTips_Lua:OnBattleEnd()
  end
  self.MainHUDSwitchHandle = _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_Observe", _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupSwitchReason.SystemLogic)
end

function s_WP_WPHUD_WantedPosterHUD:DelayOpenCountdown()
  if self.CountDownController then
    self:UpdateCountdownTime()
    self.CountDownController:Activate()
  end
  if self.bIsZombieBattle or self.bIsUninjuredBattle then
    self.ViewModel:OpenWidget("UMG_WP_Horde_HUDIntegralTop")
  end
end

function s_WP_WPHUD_WantedPosterHUD:OnWantedPosterStepUpdate(CurrentStepInfo)
  self.bIsFirstEventBegin = true
  self:UpdateTrackTargetInfo()
end

function s_WP_WPHUD_WantedPosterHUD:GetWantedPosterProgress()
  local CurProgress = 0
  local MaxProgress = 0
  if self.WantedPosterGameplayModule then
    local WantedStepInfo = self.WantedPosterGameplayModule:GetWantedStepInfo()
    if WantedStepInfo then
      CurProgress = WantedStepInfo.CurrentStepInfo.Step
      MaxProgress = self.CurMaxProgress
    end
  end
  return CurProgress, MaxProgress
end

function s_WP_WPHUD_WantedPosterHUD:CheckCountDown()
  local ReamingTime = self.WantedPosterGameplayModule:GetRemainingTime()
  if ReamingTime > 0 then
    if not self.bShowCountdown then
      self.bShowCountdown = true
      self.Timer_DelayOpenCountdown:Start(false, 1.5)
    end
  elseif self.bShowCountdown then
    self.bShowCountdown = false
    self.Timer_DelayOpenCountdown:Reset()
    if self.CountDownController then
      self.CountDownController:DeActivate()
    end
  end
end

function s_WP_WPHUD_WantedPosterHUD:CheckHideCountDown()
  local ReamingTime = self.WantedPosterGameplayModule:GetRemainingTime()
  if ReamingTime <= 0 and self.bShowCountdown then
    self.bShowCountdown = false
    self.Timer_DelayOpenCountdown:Reset()
    if self.CountDownController then
      self.CountDownController:DeActivate()
    end
  end
end

function s_WP_WPHUD_WantedPosterHUD:UpdateBattleTrackInfo()
  if not self.bInBattle then
    return
  end
  if self.WantedPosterGameplayModule then
    local bNeedUpdate = false
    local CurKilledCount = self.WantedPosterGameplayModule:GetKilledMonsterNumOfCurrentBattleLevel()
    local TotalCount = self.WantedPosterGameplayModule:GetMonsterNumOfCurrentBattleLevel()
    if self.CurKilledMonsterCount ~= CurKilledCount then
      self.CurKilledMonsterCount = CurKilledCount
      bNeedUpdate = true
      if self.CurZombieBattleInfo then
        self.CurZombieBattleInfo.CurCounter = CurKilledCount
      end
      self.MultiCastDelegate_OnKilledMonsterCountChange:Broadcast(CurKilledCount)
    end
    if self.CurKilledTotalMonsterCount ~= TotalCount then
      self.CurKilledTotalMonsterCount = TotalCount
      bNeedUpdate = true
    end
    if self.bIsUninjuredBattle then
      local CurPlayerTakenMonsterDamageHitCount = self.WantedPosterGameplayModule:GetPlayerTakenMonsterDamageHitCount()
      if self.CurZombieBattleInfo then
        self.CurZombieBattleInfo.CurCounter = CurPlayerTakenMonsterDamageHitCount
      end
      if self.CurPlayerTakenMonsterDamageHitCount ~= CurPlayerTakenMonsterDamageHitCount then
        self.CurPlayerTakenMonsterDamageHitCount = CurPlayerTakenMonsterDamageHitCount
        self.OnPlayerTakenMonsterDamageHitCountChange:Broadcast(CurPlayerTakenMonsterDamageHitCount)
      end
    end
    if bNeedUpdate and self.Controller_TraceInfo then
      self.Controller_TraceInfo:SetTextByTransID(self.BattleDescID, nil, CurKilledCount, TotalCount)
    end
  end
end

function s_WP_WPHUD_WantedPosterHUD:UpdateBattleTargetDescID()
  self.BattleDescID = nil
  self.CurKilledTotalMonsterCount = 0
  self.CurKilledMonsterCount = 0
  local BattleFieldID = -1
  if self.WantedPosterGameplayModule then
    BattleFieldID = self.WantedPosterGameplayModule:GetBattleFiledInfo()
  end
  local BattleUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPoster_BattleUITable, BattleFieldID)
  if BattleUIConfig and BattleUIConfig.BattleTarget then
    self.BattleDescID = BattleUIConfig.BattleTarget
  end
  if self.Controller_TraceInfo then
    self.Controller_TraceInfo:SetTextByTransID(self.BattleDescID, nil, self.CurKilledMonsterCount, self.CurKilledTotalMonsterCount)
  end
end

function s_WP_WPHUD_WantedPosterHUD:UpdateTrackTargetInfo()
  if self.WantedPosterGameplayModule then
    local StepInfo = self.WantedPosterGameplayModule:GetWantedStepInfo()
    if StepInfo and StepInfo.CurrentStepInfo then
      StepInfo = StepInfo.CurrentStepInfo
      local EventID = StepInfo.EventID
      local EventState = StepInfo.Status
      local DescID
      local EventConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEventTable, EventID)
      if EventConfig then
        if EventState == _SP.MsgEnum.EnmWantedStepStatus.ENM_WSS_START then
          if self.bIsFirstEventBegin then
            DescID = EventConfig.EventBeginDescFirst
          else
            DescID = EventConfig.EventFinishBeforeDesc
          end
        else
          DescID = EventConfig.EventFinishAfterDesc
        end
      end
      _SP.Logger.Log("s_WP_WPHUD_WantedPosterHUD:UpdateTrackTargetInfo EventID: ", EventID, " EventState: ", EventState, " DescID: ", DescID)
      if self.Controller_TraceInfo then
        self.Controller_TraceInfo:SetIconName("Normal")
        self.Controller_TraceInfo:SetTextByTransID(DescID)
        self.Controller_TraceInfo:Activate()
      end
    end
  end
end

function s_WP_WPHUD_WantedPosterHUD:UpdateCountdownTime()
  if not (self.CountDownController and self.WantedPosterGameplayModule) or not self.bShowCountdown then
    return
  end
  local CurCountdownTime = self.WantedPosterGameplayModule:GetRemainingTime()
  if CurCountdownTime > 0 then
    self.CountDownController:SetTime(CurCountdownTime)
  end
end

function s_WP_WPHUD_WantedPosterHUD:InitCountdownController()
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.CountDownController = CommonUISubModule:GetCountdownController("s_WP_WPHUD_WantedPosterHUD", 10)
  end
end

function s_WP_WPHUD_WantedPosterHUD:UnInitCountdownController()
  if self.CountDownController then
    self.CountDownController:Release()
    self.CountDownController = nil
  end
end

function s_WP_WPHUD_WantedPosterHUD:RegisterOnKilledMonsterCountChange(LuaObject, Callback, ...)
  self.MultiCastDelegate_OnKilledMonsterCountChange:Register(LuaObject, Callback, ...)
end

function s_WP_WPHUD_WantedPosterHUD:UnRegisterOnKilledMonsterCountChange(Handle)
  self.MultiCastDelegate_OnKilledMonsterCountChange:UnRegister(Handle)
end

function s_WP_WPHUD_WantedPosterHUD:RegisterOnPlayerTakenMonsterDamageHitCountChange(LuaObject, Callback, ...)
  self.OnPlayerTakenMonsterDamageHitCountChange:Register(LuaObject, Callback, ...)
end

function s_WP_WPHUD_WantedPosterHUD:UnRegisterOnPlayerTakenMonsterDamageHitCountChange(Handle)
  self.OnPlayerTakenMonsterDamageHitCountChange:UnRegister(Handle)
end

function s_WP_WPHUD_WantedPosterHUD:GetCurZombieBattleInfo()
  return self.CurZombieBattleInfo
end

return s_WP_WPHUD_WantedPosterHUD
