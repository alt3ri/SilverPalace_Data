local s_CSM_S_ShopSequencePlayer = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_S_ShopSequencePlayer:OnConstruct()
  self.OnShopSequenceLoadFinishDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.MainShopSystem = self:GetSubModuleOtherSystem("MainShopSystem")
end

function s_CSM_S_ShopSequencePlayer:OnInitialize()
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  if SPSequenceManager then
    self.SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  end
  self.BuyResultSequenceInfo = {}
  self.ShopSequenceList = {}
  self.SequenceType = {Background = 1, Buy = 2}
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ShopBuySequence
  })
end

function s_CSM_S_ShopSequencePlayer:OnUnInitialize()
  self.BuyResultSequenceInfo = nil
  self.ShopSequenceList = nil
  self.SequenceType = nil
  self.DeactiveFinishTimer = nil
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.LoadHandle_WidgetBP then
    _SP.LoadManager:ReleaseLoadHandle(self.LoadHandle_WidgetBP)
    self.LoadHandle_WidgetBP = nil
  end
end

function s_CSM_S_ShopSequencePlayer:OnCoreTick(DeltaTime)
  if self.DeactiveFinishTimer then
    self.DeactiveFinishTimer:TickEvent(DeltaTime)
  end
end

function s_CSM_S_ShopSequencePlayer:GetShopSequenceList(ShopID)
  if self.ShopSequenceList[ShopID] then
    return self.ShopSequenceList[ShopID]
  end
  self.ShopSequenceList[ShopID] = {}
  local ShopUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopUITable, ShopID)
  if ShopUIInfo and ShopUIInfo.SequenceID then
    local SequenceInfo = {}
    SequenceInfo.ID = ShopUIInfo.SequenceID
    SequenceInfo.SequenceLocation = _SP.TypeConversion.toUEVector(ShopUIInfo.SequenceLocation or {
      x = 0,
      y = 0,
      z = 0
    })
    SequenceInfo.SequenceRotation = _SP.TypeConversion.toUERotator(ShopUIInfo.SequenceRotation or {
      x = 0,
      y = 0,
      z = 0
    })
    self.ShopSequenceList[ShopID][self.SequenceType.Background] = SequenceInfo
  end
  local BuffShopUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffShopUITable, ShopID)
  if BuffShopUIInfo then
    local SequenceInfo = {}
    local PlayerInfo = _SP.NetWork:GetPlayerInfo()
    if PlayerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE then
      SequenceInfo.ID = BuffShopUIInfo.SequenceID_Man
    else
      SequenceInfo.ID = BuffShopUIInfo.SequenceID
    end
    if SequenceInfo.ID then
      SequenceInfo.SequenceLocation = _SP.TypeConversion.toUEVector(BuffShopUIInfo.SequenceLocation or {
        x = 0,
        y = 0,
        z = 0
      })
      SequenceInfo.SequenceRotation = _SP.TypeConversion.toUERotator(BuffShopUIInfo.SequenceRotation or {
        x = 0,
        y = 0,
        z = 0
      })
      SequenceInfo.SkipEnableEventID = BuffShopUIInfo.SkipEnableEventID
      SequenceInfo.SettlementEventID = BuffShopUIInfo.SettlementEventID
      SequenceInfo.StopEventID = BuffShopUIInfo.StopEventID
      SequenceInfo.SequenceAudioID = BuffShopUIInfo.SequenceAudioID
      self.ShopSequenceList[ShopID][self.SequenceType.Buy] = SequenceInfo
    end
  end
  return self.ShopSequenceList[ShopID]
end

function s_CSM_S_ShopSequencePlayer:LoadShopSequence(WaitingList, ShopID, LuaObject, Callback)
  if LuaObject and Callback then
    self.OnShopSequenceLoadFinishDelegate:Bind(LuaObject, Callback, ShopID)
  end
  local SequenceList = self:GetShopSequenceList(ShopID)
  if next(SequenceList) == nil then
    _SP.Logger.LogFormat("[Shop]s_CSM_S_ShopSequencePlayer:LoadShopSequence ShopID:%q dont has any sequence", ShopID)
    self.OnShopSequenceLoadFinishDelegate:ExecuteIfBind()
    return
  end
  self.LoadingList = {}
  for _, v in pairs(SequenceList) do
    if self.SPSequenceSystem:HasSPSequenceLoaded(v.ID) ~= true then
      self.LoadingList[v.ID] = {
        ID = v.ID,
        LoadHandle = nil
      }
    end
  end
  for _, v in pairs(self.LoadingList) do
    v.LoadHandle = self.SPSequenceSystem:RegisterSPSequenceLoadedCallback(v.ID, self, self.OnSPSequenceLoaded)
    self.SPSequenceSystem:LoadSPShopSequence(v.ID)
  end
  if nil ~= next(self.LoadingList) then
    self.WaitingListHandle_LoadSequence = WaitingList:RegisterWaitingList(self.SubSystemPath .. tostring("LoadSequence"))
    if true == _SP.LoadManager:IsValid(self.SubModuleConfig.SequenceAssetList[1]) then
      self.LoadHandle_WidgetBP = _SP.LoadManager:SyncLoadAsset(self.SubModuleConfig.SequenceAssetList[1], "OutsideShopUI")
    end
  else
    self.OnShopSequenceLoadFinishDelegate:ExecuteIfBind()
  end
end

function s_CSM_S_ShopSequencePlayer:OnSPSequenceLoaded(LoadedSequenceID)
  if nil == LoadedSequenceID then
    return
  end
  self.SPSequenceSystem:UnRegisterSPSequenceLoadedCallback(self.LoadingList[LoadedSequenceID].ID, self.LoadingList[LoadedSequenceID].LoadHandle)
  for _, LoadInfo in pairs(self.LoadingList) do
    if self.SPSequenceSystem:HasSPSequenceLoaded(LoadInfo.ID) ~= true then
      return
    end
  end
  self.LoadingList = nil
  if self.WaitingListHandle_LoadSequence then
    self.WaitingListHandle_LoadSequence:OnWaitingOver()
    self.WaitingListHandle_LoadSequence = nil
  end
  _SP.Logger.LogFormat("[Shop]s_CSM_S_ShopSequencePlayer:OnSPSequenceLoaded All Sequence Load Finish")
  self.OnShopSequenceLoadFinishDelegate:ExecuteIfBind()
end

function s_CSM_S_ShopSequencePlayer:UnloadShopSequence(ShopID, SequenceType)
  local SequenceList = self:GetShopSequenceList(ShopID)
  for k, v in pairs(SequenceList) do
    if (nil == SequenceType or SequenceType == k) and not self.SequenceSwitcherHandle then
      _SP.Logger.LogFormat("[Shop]s_CSM_S_ShopSequencePlayer:UnloadShopSequence ShopID:%q Unload SequenceID:%q", ShopID, v.ID)
      self.SPSequenceSystem:StopSPSequence(v.ID)
      self.SPSequenceSystem:UnLoadSPSequence(v.ID)
      if self.LoadHandle_WidgetBP then
        _SP.LoadManager:ReleaseLoadHandle(self.LoadHandle_WidgetBP)
        self.LoadHandle_WidgetBP = nil
      end
    end
  end
end

function s_CSM_S_ShopSequencePlayer:OnSystemFunctionActive(Params)
  if Params.ActiveParams.ShopBuySequence and Params.ActiveParams.ShopBuySequence.SequenceInfo then
    self.SystemFunctionSequenceInfo = Params.ActiveParams.ShopBuySequence.SequenceInfo
    self.SystemFunctionSequenceInfo.ShopID = Params.ActiveParams.ShopBuySequence.ShopID
    self.AudioPlayID = nil
    if self.SystemFunctionSequenceInfo.SequenceAudioID then
      self.AudioPlayID = _SP.AudioUtil.PlayAudioAt2DSync(self.SystemFunctionSequenceInfo.SequenceAudioID)
    end
    self.SPSequenceSystem:PlaySPSequence(self.SystemFunctionSequenceInfo.ID, self.SystemFunctionSequenceInfo.SequenceLocation, self.SystemFunctionSequenceInfo.SequenceRotation)
    self.SequenceEventBindID = self.SPSequenceSystem:RegisterSequenceEventDelegate(self.SystemFunctionSequenceInfo.ID, self, self.OnSequenceEvent)
    local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
    if nil ~= SystemStateObserverModule then
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.ConversationNPC, true, "s_CSM_S_ShopSequencePlayer")
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Billboard, true, "s_CSM_S_ShopSequencePlayer")
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DTypeScenario, true, "s_CSM_S_ShopSequencePlayer")
    end
    local RoleManagerModule = self:GetOtherSubModule("RoleManager")
    if RoleManagerModule then
      RoleManagerModule:HideCurrentCharacter()
    end
    self._SeqStartTime = os.clock()
    self._SeqEndTracked = false
    self:_TrackShopSeqStart()
    self.HandleProxy:OnSystemFunctionActiveFinish()
  end
end

function s_CSM_S_ShopSequencePlayer:OnSystemFunctionDeActive(Params)
  self.SPSequenceSystem:UnRegisterSequenceEventDelegate(self.SystemFunctionSequenceInfo.ID, self.SequenceEventBindID)
  if not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  self.DeactiveFinishTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.DeactiveFinishTimer:Bind(self, self.OnSystemDeactiveTimerEnd)
  self.DeactiveFinishTimer:Start(false, 0.3)
end

function s_CSM_S_ShopSequencePlayer:OnSystemDeactiveTimerEnd()
  self.DeactiveFinishTimer = nil
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.SystemFunctionSequenceInfo then
    self:UnloadShopSequence(self.SystemFunctionSequenceInfo.ShopID)
    self.SystemFunctionSequenceInfo = nil
  end
  local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if SystemStateObserverModule then
    SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.ConversationNPC, false, "s_CSM_S_ShopSequencePlayer")
    SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Billboard, false, "s_CSM_S_ShopSequencePlayer")
    SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DTypeScenario, false, "s_CSM_S_ShopSequencePlayer")
  end
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    RoleManagerModule:ShowCurrentCharacter()
  end
  self.HandleProxy:OnSystemFunctionDeActiveFinish()
end

function s_CSM_S_ShopSequencePlayer:PlayShopSequence(ShopID, SequenceType, GoodsId, GoodsList)
  _SP.Logger.LogFormat("[Shop]s_CSM_S_ShopSequencePlayer:PlayShopSequence ShopID:%q PlaySequence, Type=%q", ShopID, SequenceType)
  local SequenceList = self:GetShopSequenceList(ShopID)
  if next(SequenceList) == nil then
    _SP.Logger.LogFormat("[Shop]s_CSM_S_ShopSequencePlayer:PlayShopSequence ShopID:%q dont has any sequence", ShopID)
    return false
  end
  if SequenceType == self.SequenceType.Background then
    local SequenceInfo = SequenceList[SequenceType]
    if not SequenceInfo then
      _SP.Logger.LogFormat("[Shop]s_CSM_S_ShopSequencePlayer:PlayShopSequence ShopID:%q dont has Backgroud sequence", ShopID)
      return false
    end
    self.SPSequenceSystem:PlaySPSequence(SequenceInfo.ID, SequenceInfo.SequenceLocation, SequenceInfo.SequenceRotation)
    return true
  elseif SequenceType == self.SequenceType.Buy then
    local SequenceInfo = SequenceList[SequenceType]
    if not SequenceInfo then
      _SP.Logger.LogFormat("[Shop]s_CSM_S_ShopSequencePlayer:PlayShopSequence ShopID:%q dont has Backgroud sequence", ShopID)
      return false
    end
    self._TrackGoodsId = GoodsId
    self._BuyGoodsList = GoodsList
    self.SequenceSwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("ShopBuySequence", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "ShopBuySequence", {SequenceInfo = SequenceInfo, ShopID = ShopID})
    return nil ~= self.SequenceSwitcherHandle
  end
  return false
end

function s_CSM_S_ShopSequencePlayer:OnSequenceEvent(EventID)
  if EventID == self.SystemFunctionSequenceInfo.SkipEnableEventID then
    self:SkipEnable()
  elseif EventID == self.SystemFunctionSequenceInfo.SettlementEventID then
    self:ShowBuyResultUI()
    self:SkipDisable()
  elseif EventID == self.SystemFunctionSequenceInfo.StopEventID then
    self:StopSequence()
  end
end

function s_CSM_S_ShopSequencePlayer:SkipEnable()
  local bSkippable = _SP.LocalCacheManager:GetLCUserSetting(1, _SP.LocalCacheManager.SystemType.ShopSkipSeq, self.SystemFunctionSequenceInfo.ID)
  if "true" ~= bSkippable then
    _SP.Logger.Log("[Shop]s_CSM_S_ShopSequencePlayer:SkipEnable FirstTime not Skippable")
    _SP.LocalCacheManager:SaveUserSetting(1, _SP.LocalCacheManager.SystemType.ShopSkipSeq, self.SystemFunctionSequenceInfo.ID, "true")
    return
  end
  self.SkipHandle = _SP.SystemFunctionController:SwitchDependentGroup("SkipUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Skip", {
    LuaObject = self,
    CallBack = self.OnUserSkip
  })
  if not self.SkipHandle then
    _SP.Logger.LogWarn("[Shop]s_CSM_S_ShopSequencePlayer:SkipEnable Switch Skip Handle Failed")
  end
  _SP.Logger.Log("[Shop]s_CSM_S_ShopSequencePlayer:SkipEnable Skip Enabled")
end

function s_CSM_S_ShopSequencePlayer:SkipDisable()
  if self.SkipHandle then
    self.SkipHandle:OnSystemExit()
    self.SkipHandle = nil
    _SP.Logger.Log("[Shop]s_CSM_S_ShopSequencePlayer:SkipDisable Skip Disabled")
  end
end

function s_CSM_S_ShopSequencePlayer:OnUserSkip()
  if not self.SkipHandle then
    _SP.Logger.Log("[Shop]s_CSM_S_ShopSequencePlayer:OnUserSkip no SkipHandle, cannot skip")
    return
  end
  if not self.SystemFunctionSequenceInfo.SettlementEventID then
    _SP.Logger.Log("[Shop]s_CSM_S_ShopSequencePlayer:OnUserSkip no SettlementEventID Set, cannot skip")
    return
  end
  _SP.Logger.Log("[Shop]s_CSM_S_ShopSequencePlayer:OnUserSkip User Skip Sequence")
  self:_TrackShopSeqEnd("2")
  self.SPSequenceSystem:BScenario_JumpTo(self.SystemFunctionSequenceInfo.ID, self.SystemFunctionSequenceInfo.SettlementEventID, "UserSkip")
  if self.AudioPlayID ~= nil and self.SystemFunctionSequenceInfo.SequenceAudioID then
    local AudioPos = self.SPSequenceSystem:GetSequencePlayingTime(self.SystemFunctionSequenceInfo.ID)
    _SP.AudioUtil.SeekToPosition(self.SystemFunctionSequenceInfo.SequenceAudioID, self.AudioPlayID, AudioPos * 1000)
  end
end

function s_CSM_S_ShopSequencePlayer:ShowBuyResultUI()
  self.OutsideShopUIDependentHandle = _SP.SystemFunctionController:SwitchDependentGroup("OutsideShopUIDependent", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "OutsideShopUI", {
    GoodsList = self._BuyGoodsList
  }, false)
  self._BuyGoodsList = nil
end

function s_CSM_S_ShopSequencePlayer:StopSequence()
  _SP.Logger.Log("[Shop]s_CSM_S_ShopSequencePlayer:StopSequence Stop Shop Buy Sequence")
  self:_TrackShopSeqEnd("1")
  if self.SequenceSwitcherHandle then
    self.SequenceSwitcherHandle:OnSystemExit()
    self.SequenceSwitcherHandle = nil
  end
end

function s_CSM_S_ShopSequencePlayer:_TrackShopSeqStart()
  if not self.SystemFunctionSequenceInfo then
    return
  end
  local TrackHelper = self.MainShopSystem:GetShop_TrackHelper()
  TrackHelper:TrackShopSeqStart(self.SystemFunctionSequenceInfo.ID, self._TrackGoodsId, _SP.TrackSystem:GetActionID("Shop") or -1)
end

function s_CSM_S_ShopSequencePlayer:_TrackShopSeqEnd(EndType)
  if not self.SystemFunctionSequenceInfo then
    return
  end
  if self._SeqEndTracked then
    return
  end
  self._SeqEndTracked = true
  local DurationSec
  if self._SeqStartTime then
    DurationSec = os.clock() - self._SeqStartTime
  end
  local TrackHelper = self.MainShopSystem:GetShop_TrackHelper()
  TrackHelper:TrackShopSeqEnd(self.SystemFunctionSequenceInfo.ID, self._TrackGoodsId, EndType, DurationSec, _SP.TrackSystem:GetActionID("Shop") or -1)
end

return s_CSM_S_ShopSequencePlayer
