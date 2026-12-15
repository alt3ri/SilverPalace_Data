local s_CSM_GUI_GachaUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DrawCardState = {
  None = 0,
  DisplayCardPool = 1,
  StartPerformDrawCard = 2,
  EndPerformDrawCard = 3,
  StartShowResult = 4,
  EndShowResult = 5
}

function s_CSM_GUI_GachaUI:OnConstruct()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.GachaUI
  })
  self.WaitingListKey = "GachaUI_ReqAllPoolList"
  self.WaitingListKey_UILoader = "GachaUI_UILoader"
  self.CurrState = DrawCardState.None
  self.CurPoolID = 0
  self.CurrDrawCount = 0
  self.PendingDisplayDrawPoolID = 0
  self.PendingDisplayDrawCount = 0
  self.bPoolBackgroundPaused = false
  self.bPoolBackgroundPauseEnabled = false
  self.OnPoolBackgroundPauseChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ExchangePopupBlockReason = "GachaUI"
  self.bExchangePoppupBlocked = false
  self.CurrPoolDetailData = nil
  self.FadeInBlackBoardTime = 0.1
  self.FadeOutBlackBoardTime = 0.5
  self.OnGachaUIStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bDisconnected = false
  self._ActiveSelfSelectPoolID = nil
  self.GachaModule = self.ParentSubModule:GetOtherSubModule("Gacha")
  if not self.GachaModule then
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:OnConstruct GachaModule is nil")
    return
  end
  self.PoolList = {}
  self.PoolID2PoolList = {}
  self.ValidPoolList = {}
  self.PoolID2ValidPoolList = {}
  self.OnPoolListUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGachaPerformStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_GUI_GachaUI:OnInitialize()
  self:InitGachaUIConfigs()
  self.SwitcherHandle = nil
  self.BindIDRecvPoolList = self.GachaModule:RegisterOnRecvPoolListDelegate(self, self.OnRecvPoolList)
  self.BindID_OnRecvDoGachaResult = self.GachaModule:RegisterOnRecvDoGachaResultDelegate(self, self.OnRecvDoGachaResult)
  self.BindID_OnGachaInterrupted = self.GachaModule:RegisterOnGachaInterruptedDelegate(self, self.OnGachaInterrupted)
  self.BindID_OnGachaSelfSelectClaim = self.GachaModule:RegisterOnGachaSelfSelectClaimDelegate(self, self.OnGachaSelfSelectClaim)
  self.SelectGiftUI = self:GetOtherSubModule("SelectGiftUI")
  if not self.SelectGiftUI then
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:OnInitialize SelectGiftUI is nil")
  end
  self.ItemExchangeModule = self:GetOtherSubModule("ItemExchange")
  if self.ItemExchangeModule then
    self.BindID_OnExchangeItemCompleted = self.ItemExchangeModule:RegisterOnItemExchangeCompleteDelegate(self, self.OnItemExchangeCompleted)
  else
    self.BindID_OnExchangeItemCompleted = nil
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:OnConstruct ItemExchangeModule is nil")
  end
  self.GachaModule = self.ParentSubModule:GetOtherSubModule("Gacha")
  if not self.GachaModule then
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:OnConstruct GachaModule is nil")
  end
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.BindID_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
  self.BindID_NetOnEstablish = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
end

function s_CSM_GUI_GachaUI:OnClear(WaitingList)
  self:_ClearPoolBackgroundPause("OnClear")
  self:UnblockExchangePopup()
end

function s_CSM_GUI_GachaUI:OnUnInitialize()
  self:_ClearPoolBackgroundPause("OnUnInitialize")
  self.OnPoolBackgroundPauseChangedDelegate:RemoveAll()
  self:UnblockExchangePopup()
  if self.WaitingListHandle then
    _SP.Logger.Log("[Gacha] s_CSM_GUI_GachaUI:OnUnInitialize WaitingList OnWaitingOver, Key:" .. self.WaitingListKey)
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if self.WaitingList_UILoaderHandle then
    _SP.Logger.Log("[Gacha] s_CSM_GUI_GachaUI:OnUnInitialize WaitingList OnWaitingOver, Key:" .. self.WaitingListKey_UILoader)
    self.WaitingList_UILoaderHandle:OnWaitingOver()
    self.WaitingList_UILoaderHandle = nil
  end
  if self.OnGachaUIStateChanged then
    self.OnGachaUIStateChanged:RemoveAll()
  end
  if self.OnGachaPerformStateChanged then
    self.OnGachaPerformStateChanged:RemoveAll()
  end
  if self.BindIDRecvPoolList then
    self.GachaModule:UnRegisterOnRecvPoolListDelegate(self.BindIDRecvPoolList)
    self.BindIDRecvPoolList = nil
  end
  if self.BindID_OnRecvDoGachaResult then
    self.GachaModule:UnRegisterOnRecvDoGachaResultDelegate(self.BindID_OnRecvDoGachaResult)
    self.BindID_OnRecvDoGachaResult = nil
  end
  if self.BindID_OnGachaInterrupted then
    self.GachaModule:UnRegisterOnGachaInterruptedDelegate(self.BindID_OnGachaInterrupted)
    self.BindID_OnGachaInterrupted = nil
  end
  if self.BindID_OnGachaSelfSelectClaim then
    self.GachaModule:UnRegisterOnGachaSelfSelectClaimDelegate(self.BindID_OnGachaSelfSelectClaim)
    self.BindID_OnGachaSelfSelectClaim = nil
  end
  if self.BindID_OnExchangeItemCompleted and self.ItemExchangeModule then
    self.ItemExchangeModule:UnRegisterOnItemExchangeCompleteDelegate(self.BindID_OnExchangeItemCompleted)
    self.BindID_OnExchangeItemCompleted = nil
  end
  if self.BindID_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.BindID_NetDisConnected)
    self.BindID_NetDisConnected = nil
  end
  if self.BindID_NetOnEstablish then
    _SP.NetWork:UnRegisterNetHandler(self.BindID_NetOnEstablish)
    self.BindID_NetOnEstablish = nil
  end
  self._ActiveSelfSelectPoolID = nil
  self.SelectGiftUI = nil
end

function s_CSM_GUI_GachaUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_GUI_GachaUI:OnDisConnected()
  _SP.Logger.Log("[GachaUI] s_CSM_GUI_GachaUI:OnDisConnected")
  self.bDisconnected = true
end

function s_CSM_GUI_GachaUI:OnEstablished()
  _SP.Logger.LogFormat("[GachaUI] s_CSM_GUI_GachaUI:OnEstablished bDisconnected=%s WaitingListHandle=%s CurrState=%s", tostring(self.bDisconnected), tostring(self.WaitingListHandle ~= nil), tostring(self.CurrState))
  if self.bDisconnected or self.WaitingListHandle ~= nil then
    self.bDisconnected = false
    if self.CurrState > DrawCardState.DisplayCardPool then
      self:_SetDrawCardState(DrawCardState.DisplayCardPool)
    end
    if self.GachaModule then
      _SP.Logger.Log("[GachaUI] s_CSM_GUI_GachaUI:OnEstablished retry pool list request")
      self.GachaModule:TryReqPoollist()
    else
      _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:OnEstablished GachaModule is nil")
    end
  end
end

function s_CSM_GUI_GachaUI:OnRecvPoolList()
  _SP.Logger.Log("[Gacha] s_CSM_GUI_GachaUI:OnRecvPoolList")
  if self.WaitingListHandle then
    _SP.Logger.Log("[Gacha] s_CSM_GUI_GachaUI:OnRecvPoolList WaitingList OnWaitingOver, Key:" .. self.WaitingListKey)
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self.PoolList = self.GachaModule:GetPoolList()
  self.PoolID2PoolList = {}
  self.ValidPoolList = {}
  self.PoolID2ValidPoolList = {}
  for _, PoolData in pairs(self.PoolList) do
    self.PoolID2PoolList[PoolData.PoolID] = PoolData
    if self:_PoolDataIsActive(PoolData) then
      table.insert(self.ValidPoolList, PoolData)
      self.PoolID2ValidPoolList[PoolData.PoolID] = PoolData
    end
  end
  table.sort(self.ValidPoolList, function(A, B)
    local GachaUIConfigA = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, A.PoolID)
    local GachaUIConfigB = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, B.PoolID)
    if not GachaUIConfigA then
      _SP.Logger.LogCfgError("C_GachaTable", A.PoolID, nil, "[GachaUI] s_CSM_GUI_GachaUI:OnRecvPoolList GachaUIConfigA is nil! PoolID: %s", A.PoolID)
    end
    if not GachaUIConfigB then
      _SP.Logger.LogCfgError("C_GachaTable", B.PoolID, nil, "[GachaUI] s_CSM_GUI_GachaUI:OnRecvPoolList GachaUIConfigB is nil! PoolID: %s", B.PoolID)
    end
    local SortOrderA = GachaUIConfigA and GachaUIConfigA.SortOrder or 0
    local SortOrderB = GachaUIConfigB and GachaUIConfigB.SortOrder or 0
    return SortOrderA > SortOrderB
  end)
  self.ParentSubModule:TryLoadUI()
  self.OnPoolListUpdateDelegate:Broadcast()
end

function s_CSM_GUI_GachaUI:OnRecvDoGachaResult()
  _SP.Logger.Log("[Gacha] s_CSM_GUI_GachaUI:OnRecvDoGachaResult")
  self.PendingDisplayDrawPoolID = self.CurPoolID or 0
  self.PendingDisplayDrawCount = self.CurrDrawCount or 0
  _SP.Logger.LogFormat("[GachaUI] OnRecvDoGachaResult snapshot DrawPoolID:%d DrawCount:%d", self.PendingDisplayDrawPoolID, self.PendingDisplayDrawCount)
end

function s_CSM_GUI_GachaUI:OnGachaInterrupted()
  _SP.Logger.LogFormat("[Gacha] s_CSM_GUI_GachaUI:OnGachaInterrupted CurrState:%s", self.CurrState)
  self.PendingDisplayDrawPoolID = 0
  self.PendingDisplayDrawCount = 0
  if self.CurrState == DrawCardState.StartPerformDrawCard then
    self:_SetDrawCardState(DrawCardState.DisplayCardPool)
    self.GachaModule:TryReqPoollist()
  end
end

function s_CSM_GUI_GachaUI:OnItemExchangeCompleted(Result, TargetItemID, TargetItemCount, SourceItemID, SourceItemCount)
  _SP.Logger.LogFormat("[GachaUI] s_CSM_GUI_GachaUI:OnItemExchangeCompleted: Result:%d, TargetItemID:%d, TargetItemCount:%d, SourceItemID:%d, SourceItemCount:%d", Result, TargetItemID, TargetItemCount, SourceItemID, SourceItemCount)
end

function s_CSM_GUI_GachaUI:OpenSelfSelectGift(PoolID)
  PoolID = tonumber(PoolID) or 0
  if not (not (PoolID <= 0) and self.GachaModule) or not self.SelectGiftUI then
    _SP.Logger.LogWarn("[GachaUI] s_CSM_GUI_GachaUI:OpenSelfSelectGift invalid dependency or PoolID:%s", tostring(PoolID))
    return false
  end
  local GachaPoolData = self.GachaModule:GetGachaPoolData(PoolID)
  if not GachaPoolData or not GachaPoolData:HasSelfSelect() then
    _SP.Logger.LogWarn("[GachaUI] s_CSM_GUI_GachaUI:OpenSelfSelectGift self select is not configured, PoolID:%s", tostring(PoolID))
    return false
  end
  local ItemIDList = GachaPoolData:GetSelfSelectItemList()
  if type(ItemIDList) ~= "table" or #ItemIDList <= 0 then
    _SP.Logger.LogWarn("[GachaUI] s_CSM_GUI_GachaUI:OpenSelfSelectGift candidate list is empty, PoolID:%s", tostring(PoolID))
    return false
  end
  local LocID = self.ParentSubModule.SubModuleConfig.LocID
  if not (LocID.SelfSelectTitle and LocID.SelfSelectLockedTip and LocID.SelfSelectClaimableTip) or not LocID.SelfSelectClaimedTip then
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:OpenSelfSelectGift self select LocID is incomplete")
    return false
  end
  local bConfirmEnable = GachaPoolData:IsSelfSelectClaimable()
  local TipText, ConfirmBtnText
  if GachaPoolData:IsSelfSelectClaimed() then
    TipText = _SP.MultiLanguageManager:GetLanguageTransData(LocID.SelfSelectClaimedTip)
    ConfirmBtnText = _SP.MultiLanguageManager:GetLanguageTransData(1971000037)
  elseif bConfirmEnable then
    TipText = _SP.MultiLanguageManager:GetLanguageTransData(LocID.SelfSelectClaimableTip)
    ConfirmBtnText = _SP.MultiLanguageManager:GetLanguageTransData(1971000037)
  else
    TipText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(LocID.SelfSelectLockedTip), GachaPoolData.TakeSelfSelectDraws - GachaPoolData.AccumulateDrawCount)
    ConfirmBtnText = _SP.MultiLanguageManager:GetLanguageTransData(1971000038)
  end
  local SecondTitle = _SP.MultiLanguageManager:GetLanguageTransData(LocID.SelfSelectTitle)
  local Title = _SP.MultiLanguageManager:GetLanguageTransData(1971000031)
  local OpenParams = {
    ItemIDList = ItemIDList,
    Title = Title,
    TipText = TipText,
    ConfirmBtnText = ConfirmBtnText,
    ConfirmEnable = bConfirmEnable,
    ConfirmCallbackTarget = self,
    ConfirmCallback = self.OnConfirmSelfSelectGift,
    ConfirmCallbackContext = PoolID,
    SecondTitle = SecondTitle,
    IsGachaSelfSeletct = true,
    TitleIcon = "/Game/UI/Common/Atlas/Icon/Title/icon_title_gacha.icon_title_gacha"
  }
  local bOpened = self.SelectGiftUI:OpenItemSelection(OpenParams)
  if bOpened then
    self._ActiveSelfSelectPoolID = PoolID
  end
  return bOpened
end

function s_CSM_GUI_GachaUI:OnConfirmSelfSelectGift(SelectedItemID, PoolID)
  PoolID = tonumber(PoolID) or 0
  if PoolID <= 0 or PoolID ~= self._ActiveSelfSelectPoolID then
    _SP.Logger.LogWarn("[GachaUI] s_CSM_GUI_GachaUI:OnConfirmSelfSelectGift stale context, ActivePoolID:%s, PoolID:%s", tostring(self._ActiveSelfSelectPoolID), tostring(PoolID))
    return false
  end
  if not self.SelectGiftUI then
    _SP.Logger.LogWarn("[GachaUI] s_CSM_GUI_GachaUI:OnConfirmSelfSelectGift SelectGiftUI is nil")
  else
    self.SelectGiftUI:TryExitSelectGiftUI()
  end
  if not self.GachaModule then
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:OnConfirmSelfSelectGift GachaModule is nil")
    return false
  end
  local bRequestSent = self.GachaModule:TryReqSelfSelectClaim(PoolID, SelectedItemID)
  if not bRequestSent then
    return false
  end
  return true
end

function s_CSM_GUI_GachaUI:OnGachaSelfSelectClaim(PoolID, bSuccess, SelectedItemID)
  if PoolID ~= self._ActiveSelfSelectPoolID then
    _SP.Logger.LogFormat("[GachaUI] s_CSM_GUI_GachaUI:OnGachaSelfSelectClaim ignore result, ActivePoolID:%s, PoolID:%s, Success:%s, SelectedItemID:%s", tostring(self._ActiveSelfSelectPoolID), tostring(PoolID), tostring(bSuccess), tostring(SelectedItemID))
    return
  end
  self._ActiveSelfSelectPoolID = nil
  if not bSuccess then
    return
  end
  self.GachaModule:TryReqPoollist()
end

function s_CSM_GUI_GachaUI:OnUILoaderProcessed(BSuccess)
  _SP.Logger.Log("[Gacha] s_CSM_GUI_GachaUI:OnUILoaderProcessed BSuccess:" .. tostring(BSuccess))
  if self.WaitingList_UILoaderHandle then
    _SP.Logger.Log("[Gacha] s_CSM_GUI_GachaUI:OnUILoaderProcessed WaitingList OnWaitingOver, Key:" .. self.WaitingListKey_UILoader)
    self.WaitingList_UILoaderHandle:OnWaitingOver()
    self.WaitingList_UILoaderHandle = nil
  end
end

function s_CSM_GUI_GachaUI:OnSystemFunctionLoad(Params, WaitingList)
  _SP.Logger.Log("[Gacha] s_CSM_GUI_GachaUI:OnSystemFunctionLoad WaitingList RegisterWaitingList Key:" .. self.WaitingListKey)
  _SP.Logger.Log("[Gacha] s_CSM_GUI_GachaUI:OnSystemFunctionLoad WaitingList RegisterWaitingList Key:" .. self.WaitingListKey_UILoader)
  self.GachaModule:TryReqPoollist()
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList(self.WaitingListKey)
    self.WaitingList_UILoaderHandle = WaitingList:RegisterWaitingList(self.WaitingListKey_UILoader)
  end
end

function s_CSM_GUI_GachaUI:OnSystemFunctionActive(Params)
  self.bPoolBackgroundPauseEnabled = true
  self.SwitcherHandle = Params.SwitcherHandle
  local ActivePoolID = 0
  local bHasExternalPoolID = false
  local ActiveParams = Params and Params.ActiveParams
  local SystemJump = type(ActiveParams) == "table" and ActiveParams.SystemJump or nil
  local IntArgs = type(SystemJump) == "table" and SystemJump.IntArgs or nil
  local ExternalPoolIDParam = type(IntArgs) == "table" and IntArgs[1] or nil
  if nil ~= ExternalPoolIDParam then
    local ExternalPoolID = tonumber(ExternalPoolIDParam)
    if ExternalPoolID and ExternalPoolID > 0 then
      if self.PoolID2ValidPoolList[ExternalPoolID] and self:IsPoolUnlocked(ExternalPoolID) then
        ActivePoolID = ExternalPoolID
        bHasExternalPoolID = true
      else
        _SP.Logger.LogWarn("[Gacha] s_CSM_GUI_GachaUI:OnSystemFunctionActive external PoolID is not valid, PoolID:%s", tostring(ExternalPoolIDParam))
      end
    else
      _SP.Logger.LogWarn("[Gacha] s_CSM_GUI_GachaUI:OnSystemFunctionActive external PoolID is invalid, PoolID:%s", tostring(ExternalPoolIDParam))
    end
  end
  if not bHasExternalPoolID and Params.SwitcherParams then
    local SwitcherPoolID = tonumber(Params.SwitcherParams.ActivePoolID) or 0
    if self.PoolID2ValidPoolList[SwitcherPoolID] and self:IsPoolUnlocked(SwitcherPoolID) then
      ActivePoolID = SwitcherPoolID
    end
  end
  if ActivePoolID <= 0 then
    ActivePoolID = self:GetDefaultPoolID()
  end
  if ActivePoolID > 0 then
    self:SetCurrentPoolID(ActivePoolID)
  else
    self.CurPoolID = 0
    self.CurrPoolDetailData = nil
    _SP.Logger.LogWarn("[Gacha] s_CSM_GUI_GachaUI:OnSystemFunctionActive no unlocked pool")
  end
  self:_SetDrawCardState(DrawCardState.DisplayCardPool)
  _SP.Logger.LogFormat("s_CSM_GUI_GachaUI:OnSystemFunctionActive: DrawCardState:%s, DrawCardPoolID:%s", self.CurrState, self.CurPoolID)
  self:TrackDataReport_Gacha_EnterGacha({
    gacha_id = self.CurPoolID,
    gacha_type = self:GetGachaTypeShare(self.CurPoolID),
    into_type = _SP.SystemFunctionController:GetAnotherSwitchingGroup("GachaUI")
  })
end

function s_CSM_GUI_GachaUI:OnSystemFunctionDeActive(Params)
  _SP.Logger.LogWarn("s_CSM_GUI_GachaUI:OnSystemFunctionDeActive")
  self:_ClearPoolBackgroundPause("DeActive")
  self:TrackDataReport_Gacha_ExitGacha({
    gacha_id = self.CurPoolID,
    gacha_type = self:GetGachaTypeShare(self.CurPoolID)
  })
  if self.SwitcherHandle and self.SwitcherHandle:IsSwitcherParamsValuable() then
    self.SwitcherHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.GachaUI, {
      ActivePoolID = self:GetCurrentPoolID()
    })
  end
  self.SwitcherHandle = nil
  self.PendingDisplayDrawPoolID = 0
  self.PendingDisplayDrawCount = 0
  self:_SetDrawCardState(DrawCardState.None)
  if self.bFadeInBlackBoard then
    self:StartFadeOutUIBlackBoard()
  end
  self.ViewModel:CloseWidget("UMG_GachaUI_Main")
end

function s_CSM_GUI_GachaUI:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  _SP.Logger.LogFormat("[GachaUI] s_CSM_GUI_GachaUI:OnSystemFunctionUpdate Reason:%s CurrState:%s", tostring(Reason), self.CurrState)
  if Reason == _SP.SystemFunctionController.Config.UpdateReason.Active and self.CurrState >= DrawCardState.DisplayCardPool then
    self:_SetDrawCardState(DrawCardState.DisplayCardPool)
  end
end

function s_CSM_GUI_GachaUI:StartFadeInUIBlackBoard()
  if self.bFadeInBlackBoard then
    return
  end
  self.bFadeInBlackBoard = true
  self.BlackBoardTransitionID = _SP.UIManager:StartTransition(1, self.FadeInBlackBoardTime, "s_CSM_GUI_GachaUI")
end

function s_CSM_GUI_GachaUI:StartFadeOutUIBlackBoard()
  if self.bFadeOutBlackBoard then
    return
  end
  self.bFadeOutBlackBoard = true
  if self.BlackBoardTransitionID then
    _SP.UIManager:EndTransition(self.BlackBoardTransitionID, self.FadeOutBlackBoardTime, "s_CSM_GUI_GachaUI")
  end
end

function s_CSM_GUI_GachaUI:_IsPermanentGachaType(GachaType)
  local GachaTypeConfig = _SP.DataManager.DataEnumTypeConfig.GachaType
  GachaType = tonumber(GachaType) or 0
  return GachaType == GachaTypeConfig.Character or GachaType == GachaTypeConfig.Motive or GachaType == GachaTypeConfig.Newbie
end

function s_CSM_GUI_GachaUI:InitGachaUIConfigs()
  local C_GachaConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaConstConfig)
  if not C_GachaConstConfig then
    _SP.Logger.LogCfgError("C_GachaConstConfig", nil, nil, "s_CSM_GUI_GachaUI:InitGachaUIConfigs C_GachaConstConfig is nil")
    return
  end
  self.ImageDisplayTime = tonumber(C_GachaConstConfig.ImageDisplayTime)
  self.JumpShopID = tonumber(C_GachaConstConfig.JumpShopID)
  self.GachaCD = tonumber(C_GachaConstConfig.GachaCD)
  self.ShowPreviewBtn = 1 == tonumber(C_GachaConstConfig.ShowPreviewBtn)
end

function s_CSM_GUI_GachaUI:_PoolDataIsActive(PoolData)
  if not PoolData.bValid then
    _SP.Logger.LogFormat("[Gacha] s_CSM_GUI_GachaUI:_PoolDataIsActive: not PoolData.bValid")
    return false
  end
  if not self:_PoolDateIsValid(PoolData.StartTime, PoolData.EndTime) then
    _SP.Logger.LogFormat("[Gacha] s_CSM_GUI_GachaUI:_PoolDataIsActive: pool expire")
    return false
  end
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolData.PoolID)
  if not GachaUIConfig then
    _SP.Logger.LogCfgError("C_GachaTable", PoolData.PoolID, nil, "[Gacha] s_CSM_GUI_GachaUI:_PoolDataIsActive: PoolID Error! PoolID: %s", PoolData.PoolID)
    return false
  end
  return true
end

function s_CSM_GUI_GachaUI:_PoolDateIsValid(StartTime, EndTime)
  if StartTime > 0 and EndTime > 0 then
    local bServerTimeValid = _SP.GameTimeClockSystem:IsServerTimeValid()
    if not bServerTimeValid then
      _SP.Logger.LogWarn("[Gacha] s_CSM_GUI_GachaUI:_PoolDateIsValid: server time is not valid")
      return false
    end
    local CurrentServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    if StartTime > CurrentServerTime or EndTime < CurrentServerTime then
      return false
    end
  end
  return true
end

function s_CSM_GUI_GachaUI:GetDefaultPoolID()
  for _, PoolData in ipairs(self.ValidPoolList) do
    if self:IsPoolUnlocked(PoolData.PoolID) then
      return PoolData.PoolID
    end
  end
  return 0
end

function s_CSM_GUI_GachaUI:_SetCurPoolData(PoolID)
end

function s_CSM_GUI_GachaUI:_SetDrawCardState(State)
  if self.CurrState == State then
    return
  end
  self.CurrState = State
  _SP.Logger.LogFormat("s_CSM_GUI_GachaUI:_SetDrawCardState:DrawCardState:%s", self.CurrState)
  self:_OnDrawCardStateChanged()
end

function s_CSM_GUI_GachaUI:_OnDrawCardStateChanged()
  _SP.Logger.LogFormat("s_CSM_GUI_GachaUI:_OnDrawCardStateChanged:DrawCardState:%s", self.CurrState)
  if self.CurrState == DrawCardState.DisplayCardPool then
    self.ViewModel:OpenWidget("UMG_GachaUI_Main")
  elseif self.CurrState == DrawCardState.StartPerformDrawCard then
  elseif self.CurrState == DrawCardState.EndPerformDrawCard then
  elseif self.CurrState == DrawCardState.EndShowResult then
  end
end

function s_CSM_GUI_GachaUI:SetCurrentPoolID(PoolID)
  if not self.PoolID2ValidPoolList[PoolID] then
    return false
  end
  if not self:CheckPoolUnlocked(PoolID) then
    return false
  end
  if self.CurPoolID == PoolID then
    return true
  end
  _SP.Logger.LogFormat("[GaCha] s_CSM_GUI_GachaUI:SetCurrentPoolID:DrawCardPoolID:%s", self.CurPoolID)
  self.CurPoolID = PoolID
  self:_UpdateCurrentPoolDetailData()
  return true
end

function s_CSM_GUI_GachaUI:IsPoolUnlocked(PoolID)
  local PoolData = self.GachaModule and self.GachaModule:GetGachaPoolData(PoolID)
  return nil ~= PoolData and PoolData:IsUnlocked()
end

function s_CSM_GUI_GachaUI:CheckPoolUnlocked(PoolID)
  local PoolData = self.GachaModule and self.GachaModule:GetGachaPoolData(PoolID)
  if not PoolData or PoolData:IsUnlocked() then
    return true
  end
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.PoolLocked)
  else
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:CheckPoolUnlocked Popup is nil")
  end
  return false
end

function s_CSM_GUI_GachaUI:_SetCurrentDrawCount(DrawCount)
  if self.CurrDrawCount == DrawCount then
    return
  end
  self.CurrDrawCount = DrawCount
  _SP.Logger.LogFormat("[GaCha] s_CSM_GUI_GachaUI:_SetCurrentDrawCount:DrawCardDrawCount:%s", self.CurrDrawCount)
end

function s_CSM_GUI_GachaUI:_ParsePoolDetailItemData(ItemIDs, UpCharacterIDs, UpMotiveIDs)
  if not ItemIDs then
    return {}
  end
  local PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("[GaCha] s_CSM_GUI_GachaUI:_ParsePoolDetailItemData PlayerDetailDataModule is nil!")
    return {}
  end
  local PoolDetailItemData = {}
  for Index, ItemID in ipairs(ItemIDs) do
    local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
    local ItemType = ItemTableReader:GetItemTypeByID(ItemID)
    local ItemConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemID)
    if not ItemConfigRow then
      _SP.Logger.LogCfgError("P_ItemTable", ItemID, nil, "[GaCha] s_CSM_GUI_GachaUI:_ParsePoolDetailItemData ItemConfigRow is nil! ItemID: %s", ItemID)
    else
      local GachaPoolItemData = {}
      GachaPoolItemData.ItemID = ItemID
      GachaPoolItemData.bUp = false
      GachaPoolItemData.CharacterID = -1
      GachaPoolItemData.MotiveID = -1
      GachaPoolItemData.Index = Index
      if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
        GachaPoolItemData.CharacterID = math.tointeger(ItemConfigRow.Param[1]) or -1
        if GachaPoolItemData.CharacterID > 0 and UpCharacterIDs[GachaPoolItemData.CharacterID] then
          GachaPoolItemData.bUp = true
        end
      elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
        GachaPoolItemData.MotiveID = math.tointeger(ItemConfigRow.Param[1]) or -1
        if GachaPoolItemData.MotiveID > 0 and UpMotiveIDs[GachaPoolItemData.MotiveID] then
          GachaPoolItemData.bUp = true
        end
      else
        _SP.Logger.LogError("[GaCha] s_CSM_GUI_GachaUI:_ParsePoolDetailItemData ItemType is not valid! ItemID: %s Type: %s", ItemID, ItemType)
      end
      table.insert(PoolDetailItemData, GachaPoolItemData)
    end
  end
  table.sort(PoolDetailItemData, function(a, b)
    if a.bUp ~= b.bUp then
      return a.bUp
    else
      return a.Index < b.Index
    end
  end)
  return PoolDetailItemData
end

function s_CSM_GUI_GachaUI:_UpdateCurrentPoolDetailData()
  self.CurrPoolDetailData = nil
  if not self.PoolID2ValidPoolList[self.CurPoolID] then
    _SP.Logger.LogError("[GaCha] s_CSM_GUI_GachaUI:_UpdateCurrentPoolDetailData self.PoolID2ValidPoolList[self.CurPoolID] is nil! self.CurPoolID: %d", self.CurPoolID)
    return
  end
  local PoolData = self.PoolID2ValidPoolList[self.CurPoolID]
  if not PoolData then
    _SP.Logger.LogError("[GaCha] s_CSM_GUI_GachaUI:_UpdateCurrentPoolDetailData PoolData is nil! self.CurPoolID: %d", self.CurPoolID)
    return
  end
  local C_GachaTableConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolData.PoolID)
  if not C_GachaTableConfig then
    _SP.Logger.LogCfgError("C_GachaTable", PoolData.PoolID, nil, "[GaCha] s_CSM_GUI_GachaUI:_UpdateCurrentPoolDetailData C_GachaTable is nil! PoolData.PoolID: %d", PoolData.PoolID)
    return
  end
  self.CurrPoolDetailData = {}
  self.CurrPoolDetailData.PoolID = PoolData.PoolID
  self.CurrPoolDetailData.bValid = PoolData.bValid
  self.CurrPoolDetailData.PoolType = C_GachaTableConfig.PoolType
  self.CurrPoolDetailData.bIsPermanent = self:_IsPermanentGachaType(C_GachaTableConfig.GachaTypeShare)
  self.CurrPoolDetailData.SSRItems = {}
  self.CurrPoolDetailData.SRItems = {}
  self.CurrPoolDetailData.RItems = {}
  local UpCharacterIDs = {}
  local UpMotiveIDs = {}
  if not self.CurrPoolDetailData.bIsPermanent then
    if C_GachaTableConfig.SSRCharacters then
      for _, CharacterID in pairs(C_GachaTableConfig.SSRCharacters) do
        UpCharacterIDs[CharacterID] = true
      end
    end
    if C_GachaTableConfig.SRCharacters then
      for _, CharacterID in pairs(C_GachaTableConfig.SRCharacters) do
        UpCharacterIDs[CharacterID] = true
      end
    end
    if C_GachaTableConfig.SSRMotives then
      for _, MotiveID in pairs(C_GachaTableConfig.SSRMotives) do
        UpMotiveIDs[MotiveID] = true
      end
    end
    if C_GachaTableConfig.SRMotives then
      for _, MotiveID in pairs(C_GachaTableConfig.SRMotives) do
        UpMotiveIDs[MotiveID] = true
      end
    end
  end
  self.CurrPoolDetailData.SSRItems = self:_ParsePoolDetailItemData(C_GachaTableConfig.DetailSSRItems, UpCharacterIDs, UpMotiveIDs)
  self.CurrPoolDetailData.SRItems = self:_ParsePoolDetailItemData(C_GachaTableConfig.DetailSRItems, UpCharacterIDs, UpMotiveIDs)
  self.CurrPoolDetailData.RItems = self:_ParsePoolDetailItemData(C_GachaTableConfig.DetailRItems, UpCharacterIDs, UpMotiveIDs)
end

function s_CSM_GUI_GachaUI:TryStartDrawCard(PoolID, DrawCount)
  PoolID = tonumber(PoolID) or 0
  DrawCount = tonumber(DrawCount) or 0
  _SP.Logger.LogFormat("s_CSM_GUI_GachaUI:TryStartDrawCard [GaCha] PoolID:%s, DrawCount:%s", PoolID, DrawCount)
  if not self.PoolID2ValidPoolList[PoolID] then
    _SP.Logger.LogWarn("s_CSM_GUI_GachaUI:TryStartDrawCard [GaCha] PoolID is not valid")
    return false
  end
  if not self:CheckPoolUnlocked(PoolID) then
    return false
  end
  if 1 ~= DrawCount and 10 ~= DrawCount then
    _SP.Logger.LogWarn("s_CSM_GUI_GachaUI:TryStartDrawCard [GaCha] DrawCount is not valid, only 1 or 10 allowed")
    return false
  end
  local bCanDoGacha, GachaCheckResult = self.GachaModule:CanDoGacha(PoolID, DrawCount)
  if not bCanDoGacha then
    if GachaCheckResult == _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.CostNotEnough then
    elseif GachaCheckResult == _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.BagSlotNotEnough then
      self:_ShowBagSlotNotEnoughDialog()
    end
    return false
  end
  if self.GachaModule:TryReqDoGacha(PoolID, DrawCount) then
    self:SetCurrentPoolID(PoolID)
    self:_SetCurrentDrawCount(DrawCount)
    self:OnStartPerformDrawCard()
    _SP.Logger.LogFormat("s_CSM_GUI_GachaUI:TryStartDrawCard: [GaCha] DrawCardState:%s, DrawCardPoolID:%s, DrawCardDrawCount:%s", self.CurrState, self.CurPoolID, self.CurrDrawCount)
    return true
  else
    _SP.Logger.LogWarn("s_CSM_GUI_GachaUI:TryStartDrawCard [GaCha] failed!")
    return false
  end
end

function s_CSM_GUI_GachaUI:_ShowBagSlotNotEnoughDialog()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:_ShowBagSlotNotEnoughDialog Popup module is nil")
    return
  end
  local locID = self.ParentSubModule.SubModuleConfig.LocID
  Popup:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(locID.BagFull_Title) or "",
    content = _SP.MultiLanguageManager:GetLanguageTransData(locID.BagFull_Content) or "",
    isNotShowClose = true
  })
end

function s_CSM_GUI_GachaUI:OnStartPerformDrawCard()
  _SP.Logger.LogFormat("s_CSM_GUI_GachaUI:OnStartPerformDrawCard: [GaCha] DrawCardState:%s, DrawCardPoolID:%s, DrawCardDrawCount:%s", self.CurrState, self.CurPoolID, self.CurrDrawCount)
  self:_SetDrawCardState(DrawCardState.StartPerformDrawCard)
end

function s_CSM_GUI_GachaUI:OnEndPerformDrawCard()
  _SP.Logger.LogFormat("s_CSM_GUI_GachaUI:OnEndPerformDrawCard: [GaCha] DrawCardState:%s, DrawCardPoolID:%s, DrawCardDrawCount:%s", self.CurrState, self.CurPoolID, self.CurrDrawCount)
  self:_SetDrawCardState(DrawCardState.EndPerformDrawCard)
  self:OnStartShowResult()
end

function s_CSM_GUI_GachaUI:OnStartShowResult()
  _SP.Logger.LogFormat("s_CSM_GUI_GachaUI:OnStartShowResult: [GaCha] DrawCardState:%s, DrawCardPoolID:%s, DrawCardDrawCount:%s", self.CurrState, self.CurPoolID, self.CurrDrawCount)
  if self.CurrState == DrawCardState.EndPerformDrawCard then
    self:_SetDrawCardState(DrawCardState.StartShowResult)
    _SP.SystemFunctionController:SwitchGroupBySystemLogic("GachaResult", {
      PoolID = self.CurPoolID,
      DrawCount = self.CurrDrawCount
    })
  else
    _SP.Logger.LogWarn("s_CSM_GUI_GachaUI:OnStartShowResult DrawCardState is not valid: DrawCardState:%s", self.CurrState)
  end
end

function s_CSM_GUI_GachaUI:_TryRefreshPoolListAfterDraw()
  local DrawPoolID = self.PendingDisplayDrawPoolID or 0
  local DrawCount = self.PendingDisplayDrawCount or 0
  local PoolList = self.PoolList or {}
  _SP.Logger.LogFormat("[GachaUI] _TryRefreshPoolListAfterDraw begin DrawPoolID:%d DrawCount:%d PoolCount:%d CurPoolID:%d", DrawPoolID, DrawCount, #PoolList, self.CurPoolID or 0)
  if DrawPoolID <= 0 then
    _SP.Logger.LogWarn("[GachaUI] _TryRefreshPoolListAfterDraw skip invalid DrawPoolID:%d", DrawPoolID)
    return
  end
  if not self.GachaModule then
    _SP.Logger.LogError("[GachaUI] _TryRefreshPoolListAfterDraw skip GachaModule nil DrawPoolID:%d", DrawPoolID)
    return
  end
  for _, PoolData in ipairs(PoolList) do
    if PoolData.PoolID ~= DrawPoolID and not PoolData:IsUnlocked() then
      _SP.Logger.LogFormat("[GachaUI] _TryRefreshPoolListAfterDraw request TryReqPoollist DrawPoolID:%d LockedPoolID:%d CurPoolID:%d", DrawPoolID, PoolData.PoolID, self.CurPoolID or 0)
      self.GachaModule:TryReqPoollist()
      return
    end
  end
  _SP.Logger.LogFormat("[GachaUI] _TryRefreshPoolListAfterDraw skip no locked other pool DrawPoolID:%d PoolCount:%d", DrawPoolID, #PoolList)
end

function s_CSM_GUI_GachaUI:OnEndShowResult()
  _SP.Logger.LogFormat("s_CSM_GUI_GachaUI:OnEndShowResult: [GaCha] DrawCardState:%s, DrawPoolID:%s, DrawCount:%s", self.CurrState, self.PendingDisplayDrawPoolID or 0, self.PendingDisplayDrawCount or 0)
  if not self.GachaModule then
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:OnEndShowResult GachaModule is nil")
  else
    self.GachaModule:RefreshFirstGachaFlag()
  end
  self:_SetDrawCardState(DrawCardState.EndShowResult)
  self:OnRecvPoolList()
  self:_TryRefreshPoolListAfterDraw()
  self.PendingDisplayDrawPoolID = 0
  self.PendingDisplayDrawCount = 0
  self.OnGachaPerformStateChanged:Broadcast(false)
end

function s_CSM_GUI_GachaUI:GetCurrentPoolID()
  return self.CurPoolID or 0
end

function s_CSM_GUI_GachaUI:BlockExchangePopup()
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    _SP.Logger.LogError("[GachaUI][BlockExchangePopup] PopupQueue is nil")
    return false
  end
  local Source = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_MINI_EXCHANGE
  if not PopupQueue:BlockEnqueueSource(Source, self.ExchangePopupBlockReason) then
    _SP.Logger.LogError("[GachaUI][BlockExchangePopup] BlockEnqueueSource returned false")
    return false
  end
  self.bExchangePoppupBlocked = true
  _SP.Logger.LogWithGFrameNumber("[GachaUI] BlockExchangePopup: source=%s, reason=%s", tostring(Source), self.ExchangePopupBlockReason)
  return true
end

function s_CSM_GUI_GachaUI:UnblockExchangePopup()
  if not self.bExchangePoppupBlocked then
    return
  end
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if PopupQueue then
    local Source = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_MINI_EXCHANGE
    PopupQueue:UnblockEnqueueSource(Source, self.ExchangePopupBlockReason)
  end
  self.bExchangePoppupBlocked = false
end

function s_CSM_GUI_GachaUI:GetCurrentDrawCount()
  return self.CurrDrawCount or 0
end

function s_CSM_GUI_GachaUI:OnCloseDrawcardWidget()
  _SP.Logger.LogFormat("s_CSM_GUI_GachaUI:OnCloseDrawcardWidget: [GaCha] DrawCardState:%s, DrawCardPoolID:%s, DrawCardDrawCount:%s", self.CurrState, self.CurPoolID, self.CurrDrawCount)
end

function s_CSM_GUI_GachaUI:GetValidPoolList()
  local PoolList = {}
  for _, PoolData in ipairs(self.ValidPoolList) do
    PoolList[#PoolList + 1] = PoolData:Clone()
  end
  return PoolList
end

function s_CSM_GUI_GachaUI:GetCurPoolData()
  local PoolData = self.PoolID2ValidPoolList[self.CurPoolID]
  if PoolData then
    return PoolData:Clone()
  else
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:GetCurPoolData self.PoolID2ValidPoolList[self.CurPoolID] is nil! self.CurPoolID: %s", self.CurPoolID)
    return nil
  end
end

function s_CSM_GUI_GachaUI:GetJumpActivityID(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.JumpActivityID then
    return GachaUIConfig.JumpActivityID
  end
  return nil
end

function s_CSM_GUI_GachaUI:GetBGUMGName(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.BGUMGName then
    return GachaUIConfig.BGUMGName
  end
  _SP.Logger.LogCfgError("C_GachaTable", PoolID, "BGUMGName", "[GachaUI] s_CSM_GUI_GachaUI:GetBGUMGName BGUMGName is nil! PoolID: %s", PoolID)
  return nil
end

function s_CSM_GUI_GachaUI:GetUIBGUMGName(PoolID)
  local BGUMGName = self:GetBGUMGName(PoolID)
  if BGUMGName then
    return string.format("%s_%s", BGUMGName, PoolID)
  end
  return nil
end

function s_CSM_GUI_GachaUI:GetPageBgImg(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.PageBgImg then
    return GachaUIConfig.PageBgImg
  end
  _SP.Logger.LogCfgError("C_GachaTable", PoolID, "PageBgImg", "[GachaUI] s_CSM_GUI_GachaUI:GetPageBgImg PageBgImg is nil! PoolID: %s", PoolID)
  return nil
end

function s_CSM_GUI_GachaUI:GetPageImg(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.PageImg then
    return GachaUIConfig.PageImg
  end
  _SP.Logger.LogCfgError("C_GachaTable", PoolID, "PageBgImg", "[GachaUI] s_CSM_GUI_GachaUI:GetPageImg PageImg is nil! PoolID: %s", PoolID)
  return nil
end

function s_CSM_GUI_GachaUI:GetGachaTypeShare(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.GachaTypeShare then
    return GachaUIConfig.GachaTypeShare
  end
  return 0
end

function s_CSM_GUI_GachaUI:GetPoolType(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.PoolType then
    if GachaUIConfig.PoolType ~= self.ParentSubModule.SubModuleConfig.EPoolType.Character and GachaUIConfig.PoolType ~= self.ParentSubModule.SubModuleConfig.EPoolType.Motive then
      _SP.Logger.LogCfgError("C_GachaTable", PoolID, nil, "[GachaUI] s_CSM_GUI_GachaUI:GetPoolType PoolType not Valid! PoolID: %s", PoolID)
    end
    return GachaUIConfig.PoolType
  end
  _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:GetPoolType PoolType is nil! PoolID: %s", PoolID)
  return nil
end

function s_CSM_GUI_GachaUI:GetBGDisplayType(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.BGDisplayType then
    return GachaUIConfig.BGDisplayType
  end
  _SP.Logger.LogCfgError("C_GachaTable", PoolID, "BGDisplayType", "[GachaUI] s_CSM_GUI_GachaUI:GetPoolType BGDisplayType is nil! PoolID: %s", PoolID)
  return nil
end

function s_CSM_GUI_GachaUI:GetMoivePath(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig then
    return GachaUIConfig.MoivePath
  end
  local BGDisplayType = self:GetBGDisplayType(PoolID)
  if BGDisplayType == self.ParentSubModule.SubModuleConfig.EBGDisplayType.Movie or BGDisplayType == self.ParentSubModule.SubModuleConfig.EBGDisplayType.Both then
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:GetMoivePath MoivePath is nil! PoolID: %s", PoolID)
  end
  return nil
end

function s_CSM_GUI_GachaUI:GetIsPermanent(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if not GachaUIConfig then
    _SP.Logger.LogCfgError("C_GachaTable", PoolID, nil, "[GachaUI] s_CSM_GUI_GachaUI:GetIsPermanent GachaUIConfig is nil! PoolID: %s", PoolID)
    return false
  end
  return self:_IsPermanentGachaType(GachaUIConfig.GachaTypeShare)
end

function s_CSM_GUI_GachaUI:GetName(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.Name then
    return GachaUIConfig.Name
  end
  _SP.Logger.LogCfgError("C_GachaTable", PoolID, "Name", "[GachaUI] s_CSM_GUI_GachaUI:GetName Name is nil! PoolID: %s", PoolID)
  return nil
end

function s_CSM_GUI_GachaUI:GetDesc(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.Desc then
    return GachaUIConfig.Desc
  end
  _SP.Logger.LogCfgError("C_GachaTable", PoolID, nil, "[GachaUI] s_CSM_GUI_GachaUI:GetDesc Desc is nil! PoolID: %s", PoolID)
  return nil
end

function s_CSM_GUI_GachaUI:GetSRCharacters(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.SRCharacters then
    return _SP.DeepCopyTable(GachaUIConfig.SRCharacters, {})
  end
  return nil
end

function s_CSM_GUI_GachaUI:GetSRMotives(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.SRMotives then
    return _SP.DeepCopyTable(GachaUIConfig.SRMotives, {})
  end
  return nil
end

function s_CSM_GUI_GachaUI:GetSSRCharacters(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.SSRCharacters then
    return _SP.DeepCopyTable(GachaUIConfig.SSRCharacters, {})
  end
  return nil
end

function s_CSM_GUI_GachaUI:GetSSRMotives(PoolID)
  PoolID = PoolID or -1
  local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if GachaUIConfig and GachaUIConfig.SSRMotives then
    return _SP.DeepCopyTable(GachaUIConfig.SSRMotives, {})
  end
  return nil
end

function s_CSM_GUI_GachaUI:GetTypeDesc(PoolID)
  PoolID = PoolID or -1
  local GachaTypeShare = self:GetGachaTypeShare(PoolID)
  local GachaTypeShareConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTypeShare, GachaTypeShare)
  if GachaTypeShareConfig and GachaTypeShareConfig.TypeDesc then
    return GachaTypeShareConfig.TypeDesc
  end
  return nil
end

function s_CSM_GUI_GachaUI:_CreateFieldGetter(fieldName)
  return function(_, PoolID)
    PoolID = PoolID or -1
    local GachaUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
    if GachaUIConfig and GachaUIConfig[fieldName] then
      return GachaUIConfig[fieldName]
    end
    _SP.Logger.LogCfgError("C_GachaTable", PoolID, fieldName, "[GachaUI] s_CSM_GUI_GachaUI:Get%s %s is nil! PoolID: %s", tostring(fieldName), tostring(fieldName), tostring(PoolID))
    return nil
  end
end

s_CSM_GUI_GachaUI.GetDetailTitleID = s_CSM_GUI_GachaUI:_CreateFieldGetter("DetailTitleID")
s_CSM_GUI_GachaUI.GetDetailDescID = s_CSM_GUI_GachaUI:_CreateFieldGetter("DetailDescID")
s_CSM_GUI_GachaUI.GetSecondDetailTitleID = s_CSM_GUI_GachaUI:_CreateFieldGetter("SecondDetailTitleID")
s_CSM_GUI_GachaUI.GetSecondDetailDescID = s_CSM_GUI_GachaUI:_CreateFieldGetter("SecondDetailDescID")
s_CSM_GUI_GachaUI.GetSSRRateID = s_CSM_GUI_GachaUI:_CreateFieldGetter("SSRRateID")
s_CSM_GUI_GachaUI.GetSSRRateDescID = s_CSM_GUI_GachaUI:_CreateFieldGetter("SSRRateDescID")
s_CSM_GUI_GachaUI.GetSRRateID = s_CSM_GUI_GachaUI:_CreateFieldGetter("SRRateID")
s_CSM_GUI_GachaUI.GetSRRateDescID = s_CSM_GUI_GachaUI:_CreateFieldGetter("SRRateDescID")
s_CSM_GUI_GachaUI.GetRRateID = s_CSM_GUI_GachaUI:_CreateFieldGetter("RRateID")
s_CSM_GUI_GachaUI.GetRRateDescID = s_CSM_GUI_GachaUI:_CreateFieldGetter("RRateDescID")
s_CSM_GUI_GachaUI.GetDetailSSRItems = s_CSM_GUI_GachaUI:_CreateFieldGetter("DetailSSRItems")
s_CSM_GUI_GachaUI.GetDetailSRItems = s_CSM_GUI_GachaUI:_CreateFieldGetter("DetailSRItems")
s_CSM_GUI_GachaUI.GetDetailRItems = s_CSM_GUI_GachaUI:_CreateFieldGetter("DetailRItems")
s_CSM_GUI_GachaUI.GetBGWhite = s_CSM_GUI_GachaUI:_CreateFieldGetter("BGWhite")

function s_CSM_GUI_GachaUI:GetImageDisplayTime()
  return self.ImageDisplayTime
end

function s_CSM_GUI_GachaUI:GetJumpShopID()
  return self.JumpShopID
end

function s_CSM_GUI_GachaUI:GetGachaCD()
  return self.GachaCD
end

function s_CSM_GUI_GachaUI:GetShowPreviewBtn()
  return self.ShowPreviewBtn
end

function s_CSM_GUI_GachaUI:RegisterOnPoolListUpdateDelegate(LuaObject, Callback, ...)
  return self.OnPoolListUpdateDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_GUI_GachaUI:UnRegisterOnPoolListUpdateDelegate(BindID)
  return self.OnPoolListUpdateDelegate:UnRegister(BindID)
end

function s_CSM_GUI_GachaUI:GetPoolDetailData(PoolID)
  return self.CurrPoolDetailData or nil
end

function s_CSM_GUI_GachaUI:SetPoolBackgroundPaused(bPaused, Reason)
  if bPaused and (not self.bPoolBackgroundPauseEnabled or self.CurrState == DrawCardState.None) then
    _SP.Logger.LogWithGFrameNumber("[Gacha][MoviePlay] Action=RejectPause PoolID=%s Reason=%s State=%s", tostring(self.CurPoolID), tostring(Reason), tostring(self.CurrState))
    return false
  end
  if self.bPoolBackgroundPaused == bPaused then
    return true
  end
  if self.bPoolBackgroundPauseEnabled and self.CurrState ~= DrawCardState.None then
    self.OnPoolBackgroundPauseChangedDelegate:Broadcast(bPaused, Reason)
  end
  self.bPoolBackgroundPaused = bPaused
  _SP.Logger.LogWithGFrameNumber("[Gacha][MoviePlay] Action=PauseState PoolID=%s Paused=%s Reason=%s State=%s", tostring(self.CurPoolID), tostring(bPaused), tostring(Reason), tostring(self.CurrState))
  return true
end

function s_CSM_GUI_GachaUI:IsPoolBackgroundPaused()
  return self.bPoolBackgroundPaused
end

function s_CSM_GUI_GachaUI:_ClearPoolBackgroundPause(Reason)
  self.bPoolBackgroundPauseEnabled = false
  self.bPoolBackgroundPaused = false
  _SP.Logger.LogWithGFrameNumber("[Gacha][MoviePlay] Action=Clear PoolID=%s Reason=%s", tostring(self.CurPoolID), tostring(Reason))
  self.OnPoolBackgroundPauseChangedDelegate:Broadcast(false, Reason, true)
end

function s_CSM_GUI_GachaUI:RegisterOnPoolBackgroundPauseChangedDelegate(LuaObject, Callback)
  return self.OnPoolBackgroundPauseChangedDelegate:Register(LuaObject, Callback)
end

function s_CSM_GUI_GachaUI:UnRegisterOnPoolBackgroundPauseChangedDelegate(BindID)
  self.OnPoolBackgroundPauseChangedDelegate:UnRegister(BindID)
end

function s_CSM_GUI_GachaUI:OnStartPerformGacha(bIsScenarioCeremony)
  self.OnGachaPerformStateChanged:Broadcast(true, bIsScenarioCeremony)
end

function s_CSM_GUI_GachaUI:OnEndPerformGacha()
  self:OnEndShowResult()
end

function s_CSM_GUI_GachaUI:RegisterOnGachaPerformStateChangedDelegate(LuaObject, Callback, ...)
  return self.OnGachaPerformStateChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_GUI_GachaUI:UnRegisterOnGachaPerformStateChangedDelegate(BindID)
  self.OnGachaPerformStateChanged:UnRegister(BindID)
end

function s_CSM_GUI_GachaUI:GetDrawCardState()
  return self.CurrState
end

function s_CSM_GUI_GachaUI:TrackDataReport_Gacha_EnterGacha(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Gacha")
  event_data.gacha_id = tonumber(Params.gacha_id) or -1
  event_data.gacha_type = tostring(Params.gacha_type or "")
  event_data.into_type = tostring(Params.into_type or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Gacha, config.SubCategoryType.Enter_Gacha, event_data)
end

function s_CSM_GUI_GachaUI:TrackDataReport_Gacha_EnterByproductShop(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Gacha") or -1
  event_data.gacha_id = tonumber(Params.gacha_id) or -1
  event_data.gacha_type = tostring(Params.gacha_type or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Gacha, config.SubCategoryType.Enter_Byproduct_Shop, event_data)
end

function s_CSM_GUI_GachaUI:TrackDataReport_Gacha_GachaPreview(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Gacha") or -1
  event_data.gacha_id = tonumber(Params.gacha_id) or -1
  event_data.gacha_type = tostring(Params.gacha_type or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Gacha, config.SubCategoryType.Gacha_Preview, event_data)
end

function s_CSM_GUI_GachaUI:TrackDataReport_Gacha_GachaDesc(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Gacha") or -1
  event_data.gacha_id = tonumber(Params.gacha_id) or -1
  event_data.gacha_type = tostring(Params.gacha_type or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Gacha, config.SubCategoryType.Gacha_Desc, event_data)
end

function s_CSM_GUI_GachaUI:TrackDataReport_Gacha_GachaHistory(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Gacha") or -1
  event_data.gacha_id = tonumber(Params.gacha_id) or -1
  event_data.gacha_type = tostring(Params.gacha_type or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Gacha, config.SubCategoryType.Gacha_History, event_data)
end

function s_CSM_GUI_GachaUI:TrackDataReport_Gacha_TrialCharacter(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Gacha") or -1
  event_data.gacha_id = tonumber(Params.gacha_id) or -1
  event_data.gacha_type = tostring(Params.gacha_type or "")
  event_data.trial_character_id = tonumber(Params.trial_character_id) or -1
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Gacha, config.SubCategoryType.Trial_Character, event_data)
end

function s_CSM_GUI_GachaUI:TrackDataReport_Gacha_GachaDescContent(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Gacha") or -1
  event_data.gacha_id = tonumber(Params.gacha_id) or -1
  event_data.gacha_type = tostring(Params.gacha_type or "")
  event_data.desc_content = tonumber(Params.desc_content) or -1
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Gacha, config.SubCategoryType.Gacha_Desc_Content, event_data)
end

function s_CSM_GUI_GachaUI:TrackDataReport_Gacha_Gacha(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Gacha") or -1
  event_data.gacha_id = tonumber(Params.gacha_id) or -1
  event_data.gacha_type = tostring(Params.gacha_type or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Gacha, config.SubCategoryType.Gacha, event_data)
end

function s_CSM_GUI_GachaUI:TrackDataReport_Gacha_ExitGacha(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Gacha") or -1
  event_data.gacha_id = tonumber(Params.gacha_id) or -1
  event_data.gacha_type = tostring(Params.gacha_type or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Gacha, config.SubCategoryType.Exit_Gacha, event_data)
end

function s_CSM_GUI_GachaUI:TrackDataReport_BagLimitIntercept()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:TrackDataReport_BagLimitIntercept PlayerDetailDataModule is nil")
    return
  end
  local BagType = _SP.DataManager.DataEnumTypeConfig.BagType
  local P_BagTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BagTable)
  local MotiveBagID = 0
  for _, BagConfig in pairs(P_BagTable or {}) do
    if BagConfig.BagType == BagType.MotiveBag then
      MotiveBagID = BagConfig.ID
      break
    end
  end
  if MotiveBagID <= 0 then
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:TrackDataReport_BagLimitIntercept P_Bag MotiveBag row not found!")
    return
  end
  PlayerDetailDataModule:TrackDataReport_Bag_BagLimitIntercept({
    intercept_type = "1",
    tab_id = MotiveBagID,
    resource_change_info = "2",
    item_id = 0
  })
end

function s_CSM_GUI_GachaUI:CheckDebt()
  local DebtSubModule = self:GetOtherSubModule("Debt")
  if not DebtSubModule then
    _SP.Logger.LogError("[GachaUI] s_CSM_GUI_GachaUI:CheckDebt Debt module is nil")
    return false
  end
  return DebtSubModule:CheckDebt()
end

return s_CSM_GUI_GachaUI
