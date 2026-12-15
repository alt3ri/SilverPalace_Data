local s_CSM_BMCUI_System = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LevelKeyConst = 10000

function s_CSM_BMCUI_System:OnConstruct(waitingList)
  self.bTrackSystemActiveing = false
  self.bTrackSystemBigMonthCardBuyActiveing = false
  self.BigMonthCardTrackTabIndex = 1
  self.bJumpToBuyPage = false
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetEstablishedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
end

function s_CSM_BMCUI_System:OnInitialize(waitingList)
  self.BigMonthCardModule = self.ParentSubModule:GetBigMonthCardModule()
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.SystemFunctionHandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BigMonthCardUI,
    WidgetName = "UMG_BigMonthCard"
  })
  if self.BigMonthCardModule then
    self.OnBigMonthCardPeriodChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardPeriodChangeDelegate(self, self.OnBigMonthCardPeriodChange)
    self.OnBigMonthCardOpenChargeUIBindID = self.BigMonthCardModule:RegisterBigMonthCardOpenChargeUIDelegate(self, self.OnBigMonthCardOpenChargeUI)
    self.OnBigMonthCardInfoChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardInfoChangeDelegate(self, self.OnBigMonthCardInfoChange)
    self.OnBigMonthCardEventExpAwardStatusChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardEventExpAwardStatusChangeDelegate(self, self.OnBigMonthCardEventExpAwardStatusChange)
    self.OnBigMonthCardGradeChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardGradeChangeDelegate(self, self.OnBigMonthCardGradeChange)
  end
  self.OnSwitchMotiveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCarouselClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCarouselMotiveFinishedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCarouselPointClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnMissionTabClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PreviewMotiveIDList = {}
  self.MotiveCarouselIconTable = {}
  self.FakeBigMonthCardInfo = {}
  self.FakeGrade = 0
  self.FakePeriod = 1
  self.FakeBigMonthCardLevelData = {}
  self.FakeBigMonthCardEventInfo = {}
  self.FakeBigMonthCardPeriodInfo = {}
  self.BuyLevelItemID = 0
  self.BuyLevelItemCount = 0
  self.TabIconList = {}
  self.MissionTabIconList = {}
  self.PrevMissionTabIndex = 0
  self.CurrMissionTabIndex = 1
  self.PrevTabIndex = 0
  self.CurrTabIndex = 1
  self.WeaponCheckPageSourceWidgetName = nil
  self.BigMonthCardBuyOriginal = 1
  self.ExpItemID = nil
  self.HighValueRewardIndexList = {}
  self:PreProcessTableData()
end

function s_CSM_BMCUI_System:OnInitializeNetworkData(waitingList)
end

function s_CSM_BMCUI_System:OnActive()
end

function s_CSM_BMCUI_System:OnClear(waitingList)
end

function s_CSM_BMCUI_System:OnUnInitialize()
  if self.NetEstablishedHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.NetEstablishedHandle)
    self.NetEstablishedHandle = nil
  end
  if self.BigMonthCardModule then
    if nil ~= self.OnBigMonthCardPeriodChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardPeriodChangeDelegate(self.OnBigMonthCardPeriodChangeBindID)
      self.OnBigMonthCardPeriodChangeBindID = nil
    end
    if nil ~= self.OnBigMonthCardOpenChargeUIBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardOpenChargeUIDelegate(self.OnBigMonthCardOpenChargeUIBindID)
      self.OnBigMonthCardOpenChargeUIBindID = nil
    end
    if nil ~= self.OnBigMonthCardInfoChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardInfoChangeDelegate(self.OnBigMonthCardInfoChangeBindID)
      self.OnBigMonthCardInfoChangeBindID = nil
    end
    if nil ~= self.OnBigMonthCardEventExpAwardStatusChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardEventExpAwardStatusChangeDelegate(self.OnBigMonthCardEventExpAwardStatusChangeBindID)
      self.OnBigMonthCardEventExpAwardStatusChangeBindID = nil
    end
    if nil ~= self.OnBigMonthCardGradeChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardGradeChangeDelegate(self.OnBigMonthCardGradeChangeBindID)
      self.OnBigMonthCardGradeChangeBindID = nil
    end
  end
  if self.OnSwitchMotiveDelegate then
    self.OnSwitchMotiveDelegate:RemoveAll()
    self.OnSwitchMotiveDelegate = nil
  end
  if self.OnCarouselClickedDelegate then
    self.OnCarouselClickedDelegate:RemoveAll()
    self.OnCarouselClickedDelegate = nil
  end
  if self.OnCarouselMotiveFinishedDelegate then
    self.OnCarouselMotiveFinishedDelegate:RemoveAll()
    self.OnCarouselMotiveFinishedDelegate = nil
  end
  if self.OnCarouselPointClickedDelegate then
    self.OnCarouselPointClickedDelegate:RemoveAll()
    self.OnCarouselPointClickedDelegate = nil
  end
  self:ClearMissionTabIndex()
  self.SystemFunctionHandleProxy = nil
end

function s_CSM_BMCUI_System:TryExitSystem()
  self:OnReqBigMonthCardHandle()
  if self.SystemFunctionHandleProxy then
    self:TrackDataReport_BigMonthCard_SystemLeave()
    local deActiveReason = ""
    local deActiveParams
    if self.SystemFunctionHandleProxy.SwitchHandle ~= nil and nil ~= self.SystemFunctionHandleProxy.SwitchHandle.Context then
      deActiveReason = self.SystemFunctionHandleProxy.SwitchHandle.Context.DeActiveReason
      deActiveParams = self.SystemFunctionHandleProxy.SwitchHandle.Context.DeActiveParams
    end
    self.SystemFunctionHandleProxy:TryExitSystem(deActiveReason, deActiveParams)
  end
  self:TrackSystemClearBigMonthCardActionID()
end

function s_CSM_BMCUI_System:OnEstablished()
  _SP.Logger.Log("s_CSM_BMCUI_System:OnEstablished")
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if self.BigMonthCardModule ~= nil then
    local actionID = self:TrackSystemGetBigMonthCardActionID() or 0
    self.BigMonthCardModule:ReqBigMonthCardInfo(nil, nil, actionID)
  end
end

function s_CSM_BMCUI_System:OnSystemFunctionLock(Params, SystemFunctionType)
  self:TryExitSystem()
end

function s_CSM_BMCUI_System:OnSystemFunctionUnLock(Params, SystemFunctionType)
end

function s_CSM_BMCUI_System:OnSystemFunctionEnable(Params, SystemFunctionType)
end

function s_CSM_BMCUI_System:OnSystemFunctionDisable(Params, SystemFunctionType)
  self:TryExitSystem()
end

function s_CSM_BMCUI_System:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  if self.BigMonthCardModule ~= nil then
    local actionID = self:TrackSystemGetBigMonthCardActionID() or 0
    local result = self.BigMonthCardModule:ReqBigMonthCardInfo(self, self.OnReqBigMonthCardHandle, actionID)
    if result then
      self.ReqBigMonthCardInfoWaitingHandle = WaitingList:RegisterWaitingList("ReqBigMonthCardInfo")
    end
  end
end

function s_CSM_BMCUI_System:OnSystemFunctionActive(Params, SystemFunctionType)
  local bPendingKill = _SP.SystemFunctionController:IsGroupPendingKill(SystemFunctionType)
  if bPendingKill then
    if self.SystemFunctionHandleProxy then
      self.SystemFunctionHandleProxy:OnSystemFunctionActiveFinish()
    end
    return
  end
  self.BigMonthCardSource = self:ResolveMainExposureSource(Params)
  self:ResolveJumpToBuyPage(Params)
  self.BigMonthCardTrackTabIndex = 1
  if not _SP.NetWork:IsNetMode() then
    self:GenFakeBigMonthCardInfo()
    self:GenFakeBigMonthCardLevelData()
    self:SetFakeBigMonthCardEventInfo()
    self:SetFakeBigMonthCardPeriodInfo()
  end
  self:TrackDataReport_BigMonthCard_SystemEnter()
  self:InitSubPageList(self.SystemFunctionHandleProxy.FunctionHandleParam.WidgetName)
  self:OpenInAnimVX()
  self.HighValueRewardIndexList = self:_CalcHighValueRewardIndexList()
end

function s_CSM_BMCUI_System:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
end

function s_CSM_BMCUI_System:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self:TrackSystemClearBigMonthCardActionID()
  for _, WidgetInfo in pairs(self.SubModuleConfig.WidgetPanelList) do
    if self.ViewModel then
      self.ViewModel:CloseWidget(WidgetInfo.WidgetName)
    end
  end
end

function s_CSM_BMCUI_System:ReqBuyBigMonthCard(grade)
  if not self.BigMonthCardModule then
    return
  end
  local bResult = self.BigMonthCardModule:CheckBuyBigMonthCard(grade)
  if bResult then
    self:TrackDataReport_BigMonthCard_PayClick(grade)
    self.BigMonthCardModule:ReqBuyBigMonthCard(grade)
  end
end

function s_CSM_BMCUI_System:OpenBigMonthCardBuyUI(original)
  self.BigMonthCardBuyOriginal = tonumber(original) or 1
  if not self:GetBigMonthCardBuyOpen() then
    return
  end
  if not self.ViewModel then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:OpenBigMonthCardBuyUI ViewModel is nil")
    return
  end
  self.ViewModel:OpenWidget("UMG_BigMonthCard_Buy")
end

function s_CSM_BMCUI_System:GetBigMonthCardBuyOriginal()
  return self.BigMonthCardBuyOriginal or 1
end

function s_CSM_BMCUI_System:ReqBigMonthCardDataBuyLevel(level, original)
  if not self.BigMonthCardModule then
    return false
  end
  local bResult = self.BigMonthCardModule:CheckBigMonthCardBuyLevel(level)
  if bResult then
    return self.BigMonthCardModule:ReqBigMonthCardBuyLevel(level, original)
  end
  return false
end

function s_CSM_BMCUI_System:ReqBigMonthCardReceiveAward(receiveLevel, bReceiveAll)
  if not self.BigMonthCardModule then
    return
  end
  local bResult = self.BigMonthCardModule:CheckBigMonthCardReceiveAward(receiveLevel, bReceiveAll)
  if bResult then
    self.BigMonthCardModule:ReqBigMonthCardReceiveAward(receiveLevel, bReceiveAll)
  end
end

function s_CSM_BMCUI_System:ReqBigMonthCardReceiveEventExp(receiveEventID, bReceiveAll)
  if not self.BigMonthCardModule then
    return
  end
  local bResult = self.BigMonthCardModule:CheckBigMonthCardReceiveEventExp(receiveEventID, bReceiveAll)
  if bResult then
    self.BigMonthCardModule:ReqBigMonthCardReceiveEventExp(receiveEventID, bReceiveAll)
  end
end

function s_CSM_BMCUI_System:OnReqBigMonthCardHandle()
  if self.ReqBigMonthCardInfoWaitingHandle ~= nil then
    self.ReqBigMonthCardInfoWaitingHandle:OnWaitingOver()
    self.ReqBigMonthCardInfoWaitingHandle = nil
  end
end

function s_CSM_BMCUI_System:OnBigMonthCardPeriodChange()
  if not self.BigMonthCardModule then
    return
  end
  local actionID = self:TrackSystemGetBigMonthCardActionID() or 0
  self.BigMonthCardModule:ReqBigMonthCardInfo(nil, nil, actionID)
end

function s_CSM_BMCUI_System:OnBigMonthCardInfoChange()
  self.HighValueRewardIndexList = self:_CalcHighValueRewardIndexList()
end

function s_CSM_BMCUI_System:OnBigMonthCardEventExpAwardStatusChange(getExpInfo)
  self:TrackDataReport_BigMonthCard_GetExp(getExpInfo)
end

function s_CSM_BMCUI_System:OnBigMonthCardGradeChange(oldGrade, newGrade)
  local gradeConfig = self.SubModuleConfig.EnmBigMonthCardGrade
  if nil == oldGrade or nil == newGrade or newGrade <= oldGrade then
    return
  end
  local battlepassType
  if oldGrade == gradeConfig.ENM_BIG_MONTH_CARD_GRADE_NONE and newGrade == gradeConfig.ENM_BIG_MONTH_CARD_GRADE_PAID then
    battlepassType = 1
  elseif oldGrade == gradeConfig.ENM_BIG_MONTH_CARD_GRADE_NONE and newGrade == gradeConfig.ENM_BIG_MONTH_CARD_GRADE_PRIME then
    battlepassType = 2
  elseif oldGrade == gradeConfig.ENM_BIG_MONTH_CARD_GRADE_PAID and newGrade == gradeConfig.ENM_BIG_MONTH_CARD_GRADE_PRIME then
    battlepassType = 3
  end
  if nil ~= battlepassType then
    self:TrackDataReport_BigMonthCard_PaySuccess(battlepassType)
  end
end

function s_CSM_BMCUI_System:OnBigMonthCardOpenChargeUI(AwardList)
  if self.ViewModel then
    local ObtainItemUI_LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_BigMonthCard_ObtainItemsUI")
    if ObtainItemUI_LuaObject then
      ObtainItemUI_LuaObject:InitAwards(AwardList)
      self.ViewModel:OpenWidget("UMG_BigMonthCard_ObtainItemsUI")
    end
  end
end

function s_CSM_BMCUI_System:RegisterSwitchMotiveDelegate(LuaObject, Callback, ...)
  return self.OnSwitchMotiveDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_BMCUI_System:UnRegisterSwitchMotiveDelegate(HandleID)
  if self.OnSwitchMotiveDelegate then
    self.OnSwitchMotiveDelegate:UnRegister(HandleID)
  end
end

function s_CSM_BMCUI_System:BroadcastSwitchMotiveEvent(MotiveID)
  if self.OnSwitchMotiveDelegate then
    self.OnSwitchMotiveDelegate:Broadcast(MotiveID)
  end
end

function s_CSM_BMCUI_System:RegisterCarouselClickedDelegate(LuaObject, Callback, ...)
  return self.OnCarouselClickedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_BMCUI_System:UnRegisterCarouselClickedDelegate(HandleID)
  if self.OnCarouselClickedDelegate then
    self.OnCarouselClickedDelegate:UnRegister(HandleID)
  end
end

function s_CSM_BMCUI_System:BroadcastCarouselClickedEvent()
  if self.OnCarouselClickedDelegate then
    self.OnCarouselClickedDelegate:Broadcast()
  end
end

function s_CSM_BMCUI_System:RegisterCarouselMotiveFinishedDelegate(LuaObject, Callback, ...)
  return self.OnCarouselMotiveFinishedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_BMCUI_System:UnRegisterCarouselMotiveFinishedDelegate(HandleID)
  if self.OnCarouselMotiveFinishedDelegate then
    self.OnCarouselMotiveFinishedDelegate:UnRegister(HandleID)
  end
end

function s_CSM_BMCUI_System:BroadcastCarouselMotiveFinishedEvent(...)
  if self.OnCarouselMotiveFinishedDelegate then
    self.OnCarouselMotiveFinishedDelegate:Broadcast(...)
  end
end

function s_CSM_BMCUI_System:RegisterCarouselPointClickedDelegate(LuaObject, Callback, ...)
  return self.OnCarouselPointClickedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_BMCUI_System:UnRegisterCarouselPointClickedDelegate(HandleID)
  if self.OnCarouselPointClickedDelegate then
    self.OnCarouselPointClickedDelegate:UnRegister(HandleID)
  end
end

function s_CSM_BMCUI_System:BroadcastCarouselPointClickedEvent(PointIndex)
  if self.OnCarouselPointClickedDelegate then
    self.OnCarouselPointClickedDelegate:Broadcast(PointIndex)
  end
end

function s_CSM_BMCUI_System:RegisterMissionTabClickedDelegate(LuaObject, Callback, ...)
  return self.OnMissionTabClickedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_BMCUI_System:UnRegisterMissionTabClickedDelegate(HandleID)
  if self.OnMissionTabClickedDelegate then
    self.OnMissionTabClickedDelegate:UnRegister(HandleID)
  end
end

function s_CSM_BMCUI_System:BroadcastMissionTabClickedEvent(TabIndex, bForceRefresh)
  if self.OnMissionTabClickedDelegate then
    self.OnMissionTabClickedDelegate:Broadcast(TabIndex, bForceRefresh)
  end
end

function s_CSM_BMCUI_System:InitSubPageList(MainWidgetName)
  local MainWidget_Lua = self.ViewModel:GetWidgetLuaObject(MainWidgetName or "")
  if not MainWidget_Lua then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System InitSubPageList c_UMG_BigMonthCard is nil")
    return
  end
  local SubPageInfoList = self.SubModuleConfig.SubPageInfoList
  for _, SubPageInfo in pairs(SubPageInfoList) do
    local Slot = MainWidget_Lua.WidgetBP[SubPageInfo.SlotName]
    local SubPage_Lua = self.ViewModel:GetWidgetLuaObject(SubPageInfo.WidgetName)
    if Slot and SubPage_Lua then
      _SP.UIUtil.AddChildToPanel(Slot, MainWidget_Lua.WidgetBP, MainWidget_Lua.ControllerID, SubPage_Lua.WidgetBP, SubPage_Lua.ControllerID)
    end
  end
end

function s_CSM_BMCUI_System:OpenInAnimVX()
  local bIsFirstIn = true
  if self.BigMonthCardModule then
    bIsFirstIn = self.BigMonthCardModule:GetPeriodFirstIn()
  else
    bIsFirstIn = 1 == math.random(1, 3)
  end
  local VXWidgetName = bIsFirstIn and "UMG_BigMonthCard_StartVX" or "UMG_BigMonthCard_SecondVX"
  self.ParentSubModule:OpenWidget(VXWidgetName)
end

function s_CSM_BMCUI_System:PreProcessTableData()
  local PreviewMotiveIDList, BuyLevelItemID, BuyLevelItemCount = {}, 0, 0
  local TabIconList, MissionTabIconList = {}, {}
  local TabIconKey_Prefix, MissionIconKey_Prefix = "IconPathTab", "IconPathEvent"
  local HighValueItemShowListStr = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_BigMonthCardConstConfig, "HighValueItemShowList") or nil
  local BuyLevelItemIDStr = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_BigMonthCardConstConfig, "BuyLevelItemID") or nil
  local BuyLevelItemCountStr = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_BigMonthCardConstConfig, "BuyLevelItemCount") or nil
  local ExpItemID = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BigMonthCardConstConfig, "ExpItemID") or nil
  if type(HighValueItemShowListStr) == "string" then
    local HighValueItemShowList = _SP.SPUtil.split(HighValueItemShowListStr, "#") or {}
    for Index, Value in pairs(HighValueItemShowList) do
      PreviewMotiveIDList[Index] = tonumber(Value)
    end
  end
  if type(BuyLevelItemIDStr) == "string" then
    BuyLevelItemID = tonumber(BuyLevelItemIDStr)
  end
  if type(BuyLevelItemCountStr) == "string" then
    BuyLevelItemCount = tonumber(BuyLevelItemCountStr)
  end
  for i = 1, 3 do
    local IconKey = string.format("%s%s", TabIconKey_Prefix, i)
    local IconPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BigMonthCardConstConfig, IconKey) or nil
    local MissionIconKey = string.format("%s%s", MissionIconKey_Prefix, i)
    local MissionIconPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BigMonthCardConstConfig, MissionIconKey) or nil
    table.insert(TabIconList, i, IconPath)
    table.insert(MissionTabIconList, i, MissionIconPath)
  end
  self.PreviewMotiveIDList = PreviewMotiveIDList
  self.BuyLevelItemID = BuyLevelItemID
  self.BuyLevelItemCount = BuyLevelItemCount
  self.TabIconList = TabIconList
  self.MissionTabIconList = MissionTabIconList
  self.ExpItemID = ExpItemID and tonumber(ExpItemID)
  self.MotiveCarouselIconTable = self:_GenMotiveCarouselIconTable()
end

function s_CSM_BMCUI_System:_GenMotiveCarouselIconTable()
  local MotiveCarouselIconTable = {}
  local ShowHighValueItemRootIconPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BigMonthCardConstConfig, "ShowHighValueItemRootIconPath") or nil
  local ShowHighValueItemPrefixIconPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BigMonthCardConstConfig, "ShowHighValueItemPrefixIconPath") or nil
  local ShowHighValueItemIconPaths = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BigMonthCardConstConfig, "ShowHighValueItemIconPaths") or nil
  ShowHighValueItemIconPaths = ShowHighValueItemIconPaths and _SP.SPUtil.split(ShowHighValueItemIconPaths, "#")
  if ShowHighValueItemRootIconPath and ShowHighValueItemPrefixIconPath then
    for i, MotiveID in pairs(self.PreviewMotiveIDList) do
      if ShowHighValueItemIconPaths then
        local MotiveCarouselIconPath = ShowHighValueItemIconPaths[i]
        MotiveCarouselIconTable[MotiveID] = MotiveCarouselIconPath
      end
    end
  end
  return MotiveCarouselIconTable
end

function s_CSM_BMCUI_System:GenFakeBigMonthCardInfo()
  local SMC = self.ParentSubModule.SubModuleConfig
  local BigMonthCardInfo, Period = {}, 2
  local MonthCardGrade, Level = 2, 50
  if SMC.IsFakeData then
    self.FakePeriod = Period
    self.FakeGrade = MonthCardGrade
    BigMonthCardInfo = {
      grade = MonthCardGrade,
      level = Level,
      exp = 300,
      total_daily_exp = 150,
      total_weekly_exp = 1500,
      rewards = self:_GenBigMonthCardReward(Level, Period),
      events = self:_GenBigMonthCardEvent(Period)
    }
  end
  self.FakeBigMonthCardInfo = BigMonthCardInfo
end

function s_CSM_BMCUI_System:GetFakeBigMonthCardInfo()
  return self.FakeBigMonthCardInfo
end

function s_CSM_BMCUI_System:_GenBigMonthCardReward(Level, Period)
  local Rewards = {}
  local PeriodTableName = string.format("P_BigMonthCardLevelTable_%s", Period)
  if self.ParentSubModule.SubModuleConfig.IsFakeData then
    local BigMonthCardLevelData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[PeriodTableName])
    if BigMonthCardLevelData then
      local claimedLevel = 8
      for _, levelReward in pairs(BigMonthCardLevelData) do
        local slots = {}
        local rewardLevel = levelReward.ID % 10000
        Rewards[rewardLevel] = {level = rewardLevel}
        for i = 1, 2 do
          slots[i] = {
            reward_grade = i - 1,
            unlocked = Level >= rewardLevel and i - 1 <= self.FakeGrade,
            claimed = claimedLevel >= rewardLevel
          }
        end
        Rewards[rewardLevel].slots = slots
      end
    end
  end
  return Rewards
end

function s_CSM_BMCUI_System:_GenBigMonthCardEvent(Period)
  local events = {}
  local EventTableName = string.format("P_BigMonthCardEventTable_%s", Period)
  local EventConfigData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[EventTableName])
  if EventConfigData then
    for id, eventData in pairs(EventConfigData) do
      local eventConfig = {
        id = id,
        event_period = eventData.EventPeriod,
        sub_type = eventData.SubType,
        need_count = eventData.NeedCount,
        args = eventData.Args,
        add_exp = eventData.AddExp,
        is_charge_show = eventData.IsChargeShow,
        pre_condition = eventData.PreCondition,
        trans_id = eventData.EventDesc,
        jump_id = eventData.JumpID,
        sort_weight = eventData.SortWeight
      }
      local event = {
        cfg = eventConfig,
        progress = 10,
        claimed = false
      }
      table.insert(events, event)
    end
  end
  return events
end

function s_CSM_BMCUI_System:GenFakeBigMonthCardLevelData()
  local LevelTableName = string.format("P_BigMonthCardLevelTable_%s", self.FakePeriod)
  local FakeBigMonthCardLevelData = {}
  local P_BigMonthCardLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[LevelTableName]) or {}
  _SP.Logger.LogFormat("s_CSM_BMCUI_System:GenFakeBigMonthCardLevelData FakePeriod:%s, LevelTableName:%s", self.FakePeriod, LevelTableName)
  for _, LevelData in pairs(P_BigMonthCardLevelTable) do
    local Level = LevelData.ID % LevelKeyConst
    _SP.Logger.LogFormat("s_CSM_BMCUI_System:GenFakeBigMonthCardLevelData LevelData.ID:%s, Level:%s", LevelData.ID, Level)
    FakeBigMonthCardLevelData[Level] = LevelData
  end
  self.FakeBigMonthCardLevelData = FakeBigMonthCardLevelData
end

function s_CSM_BMCUI_System:GetFakeBigMonthCardLevelData()
  return self.FakeBigMonthCardLevelData
end

function s_CSM_BMCUI_System:SetFakeBigMonthCardEventInfo()
  self.FakeBigMonthCardEventInfo = {}
  if not self.FakeBigMonthCardInfo.events then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System SetFakeBigMonthCardEventInfo self.FakeBigMonthCardInfo.events is nil")
    return
  end
  for k, eventInfo in pairs(self.FakeBigMonthCardInfo.events) do
    local eventPeriod = eventInfo.cfg.event_period
    if not self.FakeBigMonthCardEventInfo[eventPeriod] then
      self.FakeBigMonthCardEventInfo[eventPeriod] = {}
    end
    table.insert(self.FakeBigMonthCardEventInfo[eventPeriod], eventInfo)
  end
  for eventPeriod, eventInfo in pairs(self.FakeBigMonthCardEventInfo) do
    table.sort(eventInfo, function(eventA, eventB)
      if eventA.cfg.sort_weight ~= eventB.cfg.sort_weight then
        return eventA.cfg.sort_weight < eventB.cfg.sort_weight
      end
      return eventA.cfg.id < eventB.cfg.id
    end)
  end
end

function s_CSM_BMCUI_System:SetFakeBigMonthCardPeriodInfo()
  local PeriodInfo
  local P_BigMonthCardPeriod = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BigMonthCardPeriodTable, self.FakePeriod)
  if P_BigMonthCardPeriod then
    PeriodInfo = {
      period_id = self.FakePeriod,
      start_time = tonumber(_SP.GameTimeClockSystem:TimeStringToStamp(P_BigMonthCardPeriod.StartTime)),
      end_time = tonumber(_SP.GameTimeClockSystem:TimeStringToStamp(P_BigMonthCardPeriod.EndTime)),
      buy_end_time = tonumber(_SP.GameTimeClockSystem:TimeStringToStamp(P_BigMonthCardPeriod.BuyEndTime))
    }
  end
  self.FakeBigMonthCardPeriodInfo = PeriodInfo
end

function s_CSM_BMCUI_System:GetBigMonthCardEventInfo(eventPeriod)
  if self.SubModuleConfig.IsFakeData then
    return self.FakeBigMonthCardEventInfo[eventPeriod]
  elseif self.BigMonthCardModule then
    return self.BigMonthCardModule:GetBigMonthCardEventInfo(eventPeriod)
  end
end

function s_CSM_BMCUI_System:GetBigMonthCardEventByEventID(eventPeriod, eventID)
  local BigMonthCardEventInfo = self:GetBigMonthCardEventInfo(eventPeriod)
  if BigMonthCardEventInfo then
    for _, BigMonthCardEvent in pairs(BigMonthCardEventInfo) do
      if BigMonthCardEvent.cfg.id == eventID then
        return BigMonthCardEvent
      end
    end
  end
  return nil
end

function s_CSM_BMCUI_System:GetBigMonthCardInfo()
  local BigMonthCardInfo
  if self.ParentSubModule.SubModuleConfig.IsFakeData then
    BigMonthCardInfo = self.FakeBigMonthCardInfo
  elseif self.BigMonthCardModule then
    BigMonthCardInfo = self.BigMonthCardModule:GetBigMonthCardInfo()
  end
  return BigMonthCardInfo
end

function s_CSM_BMCUI_System:GetBigMonthCardLevelData()
  local BigMonthCardLevelData
  if self.ParentSubModule.SubModuleConfig.IsFakeData then
    BigMonthCardLevelData = self.FakeBigMonthCardLevelData
  elseif self.BigMonthCardModule then
    BigMonthCardLevelData = self.BigMonthCardModule:GetBigMonthCardLevelData()
  end
  return BigMonthCardLevelData
end

function s_CSM_BMCUI_System:GetMaxBigMonthCardLevel()
  local MaxLevel = 0
  local BigMonthCardLevelData = self:GetBigMonthCardLevelData() or {}
  for _, LevelData in pairs(BigMonthCardLevelData) do
    if MaxLevel < LevelData.ID then
      MaxLevel = LevelData.ID
    end
  end
  MaxLevel = MaxLevel % LevelKeyConst
  return MaxLevel
end

function s_CSM_BMCUI_System:GetLatestUnlockBigMonthCardLevel()
  local LatestUnlockBigMonthCardLevel = 0
  local BigMonthCardLevelData = self:GetBigMonthCardInfo()
  if BigMonthCardLevelData then
    local Rewards = BigMonthCardLevelData.rewards or {}
    for i, Reward in ipairs(Rewards) do
      for j, Slot in pairs(Reward.slots) do
        if Slot.unlocked then
          LatestUnlockBigMonthCardLevel = i
          if not Slot.claimed then
            return LatestUnlockBigMonthCardLevel
          end
        end
      end
    end
  end
  return LatestUnlockBigMonthCardLevel
end

function s_CSM_BMCUI_System:GetPreviewMotiveIDList()
  return self.PreviewMotiveIDList
end

function s_CSM_BMCUI_System:GetBuyLevelItemInfo()
  return self.BuyLevelItemID, self.BuyLevelItemCount
end

function s_CSM_BMCUI_System:GetTabIconList()
  return self.TabIconList, self.MissionTabIconList
end

function s_CSM_BMCUI_System:GetExpItemID()
  return self.ExpItemID
end

function s_CSM_BMCUI_System:GetMotiveIconPath(MotiveID)
  if not self.PlayerDetailDataModule then
    return nil
  end
  return self.PlayerDetailDataModule:GetMotiveIconPathByTableID(MotiveID)
end

function s_CSM_BMCUI_System:GetMotiveMaxLevelByTableID(MotiveID)
  if not self.PlayerDetailDataModule then
    return 1
  end
  return self.PlayerDetailDataModule:GetMotiveMaxLevelByTableID(MotiveID)
end

function s_CSM_BMCUI_System:GetMotiveMaxRefineByTableID(MotiveID)
  if not self.PlayerDetailDataModule then
    return 1
  end
  return self.PlayerDetailDataModule:GetMotiveMaxRefineByTableID(MotiveID)
end

function s_CSM_BMCUI_System:GetMotiveSurfacePath(MotiveID)
  if not self.PlayerDetailDataModule then
    return nil
  end
  return self.PlayerDetailDataModule:GetMotiveSurfacePathByTableID(MotiveID)
end

function s_CSM_BMCUI_System:GetMotiveArtworkPath(MotiveID)
  if not self.PlayerDetailDataModule then
    return nil
  end
  return self.PlayerDetailDataModule:GetMotiveArtworkPathByTableID(MotiveID)
end

function s_CSM_BMCUI_System:GetMotiveCarouselIconPath(MotiveID)
  return self.MotiveCarouselIconTable[MotiveID]
end

function s_CSM_BMCUI_System:GetIsPreviewMaxLevel()
  return self.bPreviewMaxLevel
end

function s_CSM_BMCUI_System:SetIsPreviewMaxLevel(bPreviewMaxLevel)
  self.bPreviewMaxLevel = bPreviewMaxLevel
end

function s_CSM_BMCUI_System:ResetIsPreviewMaxLevel()
  self.bPreviewMaxLevel = false
end

function s_CSM_BMCUI_System:SetCurrCheckMotiveID(MotiveID)
  self.CurrMotiveID = MotiveID
end

function s_CSM_BMCUI_System:GetCurrCheckMotiveID()
  return self.CurrMotiveID
end

function s_CSM_BMCUI_System:ClearCurrCheckMotiveID()
  self.CurrMotiveID = nil
end

function s_CSM_BMCUI_System:GetDefaultMotiveID()
  local DefaultMotiveIconIndex = math.max(self:_CalcMotiveIconIndex(self.CurrMotiveID), 1)
  return self.PreviewMotiveIDList[DefaultMotiveIconIndex]
end

function s_CSM_BMCUI_System:GetCheckMotiveIconIndex(MotiveID)
  return self:_CalcMotiveIconIndex(MotiveID)
end

function s_CSM_BMCUI_System:_CalcMotiveIconIndex(MotiveID)
  local MotiveIconIndex = 0
  for index, motiveID in pairs(self.PreviewMotiveIDList) do
    if motiveID == MotiveID then
      MotiveIconIndex = index
      break
    end
  end
  return MotiveIconIndex
end

function s_CSM_BMCUI_System:GetCurrFeatureKey()
  return "IntelligenceCenter"
end

function s_CSM_BMCUI_System:_SetCurrCarouselMotiveIndex(Index)
  self.CurrCarouselMotiveIndex = Index
  self:BroadcastCarouselMotiveFinishedEvent()
end

function s_CSM_BMCUI_System:SetCurrCarouselMotiveIndex(Index)
  self:_SetCurrCarouselMotiveIndex(Index)
end

function s_CSM_BMCUI_System:GetCurrCarouselMotiveIndex()
  return self.CurrCarouselMotiveIndex
end

function s_CSM_BMCUI_System:GetCurrCarouseMotiveID()
  return self.PreviewMotiveIDList[self.CurrCarouselMotiveIndex]
end

function s_CSM_BMCUI_System:ResetCurrCarouseMotiveIndex()
  self:_SetCurrCarouselMotiveIndex(1)
end

function s_CSM_BMCUI_System:SetDefaultPageIndex(Index)
  self.DefaultPageIndex = Index
end

function s_CSM_BMCUI_System:GetDefaultPageIndex()
  return self.DefaultPageIndex
end

function s_CSM_BMCUI_System:_CalcObtainReward()
end

function s_CSM_BMCUI_System:GetNormalValuePaidRewardInfoList()
  local NormalValuePaidRewards = {}
  local HighValueLevelKey = "HighValueLevel"
  local AwardListKey, AwardCountKey = "ChargeAwardList", "ChargeAwardCount"
  local BigMonthCardLevelData = self:GetBigMonthCardLevelData() or {}
  for _, LevelData in pairs(BigMonthCardLevelData) do
    local ChargeAwardList = LevelData[AwardListKey] or {}
    local ChargeAwardCounts = LevelData[AwardCountKey] or {}
    for i, AwardID in pairs(ChargeAwardList) do
      if not NormalValuePaidRewards[AwardID] then
        NormalValuePaidRewards[AwardID] = {}
      end
      local ItemInfo = self.ItemTableReader:GetItemInfoById(AwardID) or {}
      NormalValuePaidRewards[AwardID] = {
        item_id = AwardID,
        count = (NormalValuePaidRewards[AwardID].count or 0) + (ChargeAwardCounts[i] or 0),
        item_rare = ItemInfo.Rare,
        is_high_value = LevelData[HighValueLevelKey] and true or false
      }
    end
  end
  local RewardItemSortIDList = {}
  local CirclePeriod = self.FakePeriod or 1
  CirclePeriod = self.BigMonthCardModule and self.BigMonthCardModule:GetBigMonthCardCirclePeriod() or CirclePeriod
  local RewardItemSortKey = string.format("RewardItemSort%s", CirclePeriod)
  local RewardItemSortStr = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BigMonthCardConstConfig, RewardItemSortKey)
  if "string" == type(RewardItemSortStr) then
    local RewardItemSortStrs = _SP.SPUtil.split(RewardItemSortStr, "#") or {}
    for _, Value in ipairs(RewardItemSortStrs) do
      local ItemID = tonumber(Value)
      if ItemID then
        RewardItemSortIDList[#RewardItemSortIDList + 1] = ItemID
      end
    end
  end
  local NormalValuePaidRewardInfoList = {}
  for _, ItemID in ipairs(RewardItemSortIDList) do
    local RewardInfo = NormalValuePaidRewards[ItemID]
    if RewardInfo then
      NormalValuePaidRewardInfoList[#NormalValuePaidRewardInfoList + 1] = RewardInfo
      NormalValuePaidRewards[ItemID] = nil
    end
  end
  local RemainRewardInfoList = {}
  for _, RewardInfo in pairs(NormalValuePaidRewards) do
    if RewardInfo then
      RemainRewardInfoList[#RemainRewardInfoList + 1] = RewardInfo
    end
  end
  table.sort(RemainRewardInfoList, function(a, b)
    if a.item_rare ~= b.item_rare then
      return (a.item_rare or 0) > (b.item_rare or 0)
    end
    if a.is_high_value ~= b.is_high_value then
      return a.is_high_value and not b.is_high_value
    end
    return (a.item_id or 0) > (b.item_id or 0)
  end)
  for _, RewardInfo in ipairs(RemainRewardInfoList) do
    NormalValuePaidRewardInfoList[#NormalValuePaidRewardInfoList + 1] = RewardInfo
  end
  local NormalValuePaidRewardIDList = {}
  for _, RewardInfo in ipairs(NormalValuePaidRewardInfoList) do
    NormalValuePaidRewardIDList[#NormalValuePaidRewardIDList + 1] = RewardInfo.item_id
  end
  return NormalValuePaidRewardInfoList, NormalValuePaidRewardIDList
end

function s_CSM_BMCUI_System:GetHighValuePaidRewardInfoList()
  if self.BigMonthCardModule then
    local BigMonthCardPeriodHighChargeAward = self.BigMonthCardModule:GetBigMonthCardPeriodHighChargeAward() or {}
    local BigMonthCardPeriodHighChargeAwardIDList = {}
    for i, award in pairs(BigMonthCardPeriodHighChargeAward) do
      BigMonthCardPeriodHighChargeAwardIDList[i] = award.item_id
    end
    return BigMonthCardPeriodHighChargeAward, BigMonthCardPeriodHighChargeAwardIDList
  else
    local RawDatas = {}
    local BigMonthCardLevelData = self:GetBigMonthCardLevelData() or {}
    for _, LevelData in pairs(BigMonthCardLevelData) do
      if LevelData.HighValueLevel then
        for i, AwardID in pairs(LevelData.ChargeAwardList) do
          if not RawDatas[AwardID] then
            RawDatas[AwardID] = {}
          end
          local ItemInfo = self.ItemTableReader:GetItemInfoById(AwardID) or {}
          RawDatas[AwardID] = {
            item_id = AwardID,
            count = (RawDatas[AwardID].count or 0) + (LevelData.ChargeAwardCount[i] or 0),
            rare = ItemInfo.Rare
          }
        end
      end
    end
    local HighValuePaidRewardInfoList, HighValuePaidRewardIDList = {}, {}
    for _, RewardInfo in pairs(RawDatas) do
      table.insert(HighValuePaidRewardInfoList, RewardInfo)
    end
    table.sort(HighValuePaidRewardInfoList, function(a, b)
      if a.item_rare ~= b.item_rare then
        return (a.item_rare or 0) > (b.item_rare or 0)
      end
      return (a.item_id or 0) > (b.item_id or 0)
    end)
    for _, RewardInfo in ipairs(HighValuePaidRewardInfoList) do
      HighValuePaidRewardIDList[#HighValuePaidRewardIDList + 1] = RewardInfo.item_id
    end
    return HighValuePaidRewardInfoList, HighValuePaidRewardIDList
  end
end

function s_CSM_BMCUI_System:GetChargeRewardByLevel(Level)
  local BigMonthCardInfo = self:GetBigMonthCardInfo() or {}
  local BigMonthCardLevelData = self:GetBigMonthCardLevelData() or {}
  local ChargeRewards = {}
  local AwardListKey, AwardCountKey = "ChargeAwardList", "ChargeAwardCount"
  Level = Level or BigMonthCardInfo.level
  for i, LevelData in pairs(BigMonthCardLevelData) do
    if Level and i <= Level then
      local ChargeAwardList = LevelData[AwardListKey] or {}
      local ChargeAwardCounts = LevelData[AwardCountKey] or {}
      for j, AwardID in pairs(ChargeAwardList) do
        local ItemInfo = self.ItemTableReader:GetItemInfoById(AwardID) or {}
        if not ChargeRewards[AwardID] then
          ChargeRewards[AwardID] = {
            item_id = AwardID,
            item_rare = ItemInfo.Rare
          }
        end
        ChargeRewards[AwardID].count = (ChargeRewards[AwardID].count or 0) + (ChargeAwardCounts[j] or 0)
      end
    end
  end
  local ChargeRewardInfoList = {}
  for _, RewardInfo in pairs(ChargeRewards) do
    table.insert(ChargeRewardInfoList, RewardInfo)
  end
  ChargeRewardInfoList = self:GetSortedAndMergedObtainItemsReward(ChargeRewardInfoList)
  local ChargeRewardIDList = {}
  for Index, RewardInfo in ipairs(ChargeRewardInfoList) do
    ChargeRewardIDList[Index] = RewardInfo.item_id
  end
  return ChargeRewardInfoList, ChargeRewardIDList
end

function s_CSM_BMCUI_System:GetSortedAndMergedObtainItemsReward(AwardList)
  AwardList = AwardList or {}
  local MergedAwardList, MergedAwardRecord = {}, {}
  if _SP.SPUtil.CountTableNum(AwardList) <= 0 then
    return AwardList
  end
  for _, Award in pairs(AwardList) do
    MergedAwardRecord[Award.item_id] = (MergedAwardRecord[Award.item_id] or 0) + (Award.count or 0)
  end
  for ItemID, ItemCount in pairs(MergedAwardRecord) do
    local ItemInfo = self.ItemTableReader:GetItemInfoById(ItemID) or {}
    MergedAwardList[#MergedAwardList + 1] = {
      item_id = ItemID,
      count = ItemCount,
      item_rare = ItemInfo.Rare
    }
  end
  local CirclePeriod, RewardItemSortIDList = 1, {}
  CirclePeriod = self.BigMonthCardModule and self.BigMonthCardModule:GetBigMonthCardCirclePeriod() or CirclePeriod
  local RewardItemSortKey = string.format("RewardItemSort%s", CirclePeriod)
  local RewardItemSortStr = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BigMonthCardConstConfig, RewardItemSortKey)
  if "string" == type(RewardItemSortStr) then
    local RewardItemSortStrs = _SP.SPUtil.split(RewardItemSortStr, "#") or {}
    for _, Value in ipairs(RewardItemSortStrs) do
      local ItemID = tonumber(Value)
      if ItemID then
        RewardItemSortIDList[#RewardItemSortIDList + 1] = ItemID
      end
    end
  end
  local RewardItemSortIndexMap = {}
  for Index, ItemID in ipairs(RewardItemSortIDList) do
    RewardItemSortIndexMap[ItemID] = Index
  end
  table.sort(MergedAwardList, function(a, b)
    local aIndex, bIndex = RewardItemSortIndexMap[a.item_id], RewardItemSortIndexMap[b.item_id]
    if aIndex and bIndex then
      return aIndex < bIndex
    end
    if aIndex or bIndex then
      return nil ~= aIndex
    end
    if a.item_rare ~= b.item_rare then
      return a.item_rare > b.item_rare
    end
    return a.item_id > b.item_id
  end)
  return MergedAwardList
end

function s_CSM_BMCUI_System:SetCurrMissionTabIndex(Index)
  self.PrevMissionTabIndex = self.CurrMissionTabIndex
  self.CurrMissionTabIndex = Index
end

function s_CSM_BMCUI_System:GetCurrMissionTabIndex()
  return self.CurrMissionTabIndex
end

function s_CSM_BMCUI_System:GetPrevMissionTabIndex()
  return self.PrevMissionTabIndex
end

function s_CSM_BMCUI_System:ClearMissionTabIndex()
  self.PrevMissionTabIndex = -1
  self.CurrMissionTabIndex = -1
end

function s_CSM_BMCUI_System:ResetMissionTabIndex()
  self.PrevMissionTabIndex = 0
  self.CurrMissionTabIndex = 1
end

function s_CSM_BMCUI_System:SetCurrTabIndex(Index)
  self.PrevTabIndex = self.CurrTabIndex
  self.CurrTabIndex = Index
end

function s_CSM_BMCUI_System:GetCurrTabIndex()
  return self.PrevTabIndex, self.CurrTabIndex
end

function s_CSM_BMCUI_System:SetBigMonthCardTrackTabIndex(tabIndex)
  self.BigMonthCardTrackTabIndex = tabIndex
end

function s_CSM_BMCUI_System:ResetCurrTabIndex()
  self.PrevTabIndex = -1
  self.CurrTabIndex = 1
end

function s_CSM_BMCUI_System:SetWeaponCheckSourceWidgetName(WidgetName)
  self.WeaponCheckPageSourceWidgetName = WidgetName
end

function s_CSM_BMCUI_System:GetWeaponCheckSourceWidgetName()
  return self.WeaponCheckPageSourceWidgetName
end

function s_CSM_BMCUI_System:GetBigMonthCardPeriodInfo()
  local PeriodInfo
  if self.ParentSubModule.SubModuleConfig.IsFakeData then
    PeriodInfo = self.FakeBigMonthCardPeriodInfo
  elseif self.BigMonthCardModule then
    PeriodInfo = self.BigMonthCardModule:GetBigMonthCardPeriodInfo()
  end
  return PeriodInfo
end

function s_CSM_BMCUI_System:GetBigMonthCardBuyDisable()
  if not self.BigMonthCardModule then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:GetBigMonthCardBuyDisable BigMonthCardModule is nil")
    return false
  end
  return self.BigMonthCardModule:GetBigMonthCardBuyDisable()
end

function s_CSM_BMCUI_System:GetBigMonthCardBuyOpen()
  if not self.BigMonthCardModule then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:GetBigMonthCardBuyOpen BigMonthCardModule is nil")
    return false
  end
  return self.BigMonthCardModule:GetBigMonthCardBuyOpen()
end

function s_CSM_BMCUI_System:GetLevelUpRewardPreviewList(TargetLevel)
  local RewardPreviewList = {}
  local BigMonthCardInfo = self:GetBigMonthCardInfo()
  local BigMonthCardLevelData = self:GetBigMonthCardLevelData()
  BigMonthCardInfo = BigMonthCardInfo or {}
  BigMonthCardLevelData = BigMonthCardLevelData or {}
  local CurrLevel = BigMonthCardInfo.level
  if not CurrLevel then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:GetLevelUpRewardPreviewList \229\189\147\229\137\141\229\164\167\230\156\136\229\141\161\231\173\137\231\186\167\228\184\186\231\169\186")
    return {}
  end
  local Grade = BigMonthCardInfo.grade
  local AwardKeyList = 0 == Grade and {
    "FreeAwardList"
  } or {
    "FreeAwardList",
    "ChargeAwardList"
  }
  local AwardCountKeyList = 0 == Grade and {
    "FreeAwardCount"
  } or {
    "FreeAwardCount",
    "ChargeAwardCount"
  }
  for Level = CurrLevel + 1, TargetLevel do
    local LevelData = BigMonthCardLevelData[Level] or {}
    for i = 1, 2 do
      local AwardKey, AwardCountKey = AwardKeyList[i], AwardCountKeyList[i]
      local AwardList = LevelData[AwardKey or ""] or {}
      local AwardCountList = LevelData[AwardCountKey or ""] or {}
      for j, item_id in pairs(AwardList) do
        if not RewardPreviewList[item_id] then
          RewardPreviewList[item_id] = {}
        end
        local ItemInfo = self.ItemTableReader:GetItemInfoById(item_id) or {}
        RewardPreviewList[item_id] = {
          item_id = item_id,
          item_count = (AwardCountList[j] or 0) + (RewardPreviewList[item_id].item_count or 0),
          item_rare = ItemInfo.Rare
        }
      end
    end
  end
  local RewardPreviewListArray, RewardPreviewIDList = {}, {}
  for _, RewardInfo in pairs(RewardPreviewList) do
    table.insert(RewardPreviewListArray, RewardInfo)
  end
  table.sort(RewardPreviewListArray, function(a, b)
    if a.item_rare ~= b.item_rare then
      return (a.item_rare or 0) > (b.item_rare or 0)
    end
    return (a.item_id or 0) > (b.item_id or 0)
  end)
  for Index, RewardInfo in pairs(RewardPreviewListArray) do
    RewardPreviewIDList[Index] = RewardInfo.item_id
  end
  return RewardPreviewListArray, RewardPreviewIDList
end

function s_CSM_BMCUI_System:CheckClaimAllAvailable(PageType)
  local BigMonthCardInfo, bCanClaimAll = self:GetBigMonthCardInfo(), false
  if BigMonthCardInfo then
    local Rewards, Events = BigMonthCardInfo.rewards or {}, BigMonthCardInfo.events or {}
    if PageType == self.SubModuleConfig.EPageType.Reward then
      for i, Reward in pairs(Rewards) do
        for j, Slot in pairs(Reward.slots) do
          if Slot.unlocked and not Slot.claimed then
            bCanClaimAll = true
            break
          end
        end
      end
    elseif PageType == self.SubModuleConfig.EPageType.Mission then
      for i, Event in pairs(Events) do
        local Config, Progress = Event.cfg, Event.progress
        if Progress >= Config.need_count and not Event.claimed then
          bCanClaimAll = true
          break
        end
      end
    end
  end
  return bCanClaimAll
end

function s_CSM_BMCUI_System:CheckBuyBtnAvailable(PageType)
  local BigMonthCardInfo, bHasBought = self:GetBigMonthCardInfo(), false
  if BigMonthCardInfo then
    local Grade = BigMonthCardInfo.grade
    if Grade >= self.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PAID then
      bHasBought = true
    end
  end
  return bHasBought
end

function s_CSM_BMCUI_System:_CalcHighValueRewardIndexList()
  local HighValueRewardIndexList = {}
  local BigMonthCardLevelData = self:GetBigMonthCardLevelData()
  if BigMonthCardLevelData then
    for _, LevelData in pairs(BigMonthCardLevelData) do
      if LevelData.HighValueLevel then
        HighValueRewardIndexList[#HighValueRewardIndexList + 1] = LevelData.ID % LevelKeyConst
      end
    end
  end
  table.sort(HighValueRewardIndexList)
  return HighValueRewardIndexList
end

function s_CSM_BMCUI_System:GetHighValueRewardIndexList()
  return self.HighValueRewardIndexList
end

function s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_SystemEnter()
  local periodInfo = self:GetBigMonthCardPeriodInfo()
  local bigMonthCardInfo = self:GetBigMonthCardInfo()
  if not (periodInfo and periodInfo.period_id) or not bigMonthCardInfo then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_SystemEnter invalid big month card data")
    return
  end
  local config = _SP.TrackSystem.Config
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.action_id = self:TrackSystemGetBigMonthCardActionID()
  eventData.original = self.BigMonthCardSource or 1
  eventData.battlepass_id = periodInfo.period_id
  eventData.battlepass_level = bigMonthCardInfo.level
  eventData.battlepass_type = bigMonthCardInfo.grade
  eventData.battlepass_exp = bigMonthCardInfo.exp
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.BattlePass, config.SubCategoryType.BattlePass_System_Enter, eventData)
end

function s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_EventEnter()
  local periodInfo = self:GetBigMonthCardPeriodInfo()
  local bigMonthCardInfo = self:GetBigMonthCardInfo()
  if not (periodInfo and periodInfo.period_id) or not bigMonthCardInfo then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_EventEnter invalid big month card data")
    return
  end
  local config = _SP.TrackSystem.Config
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.action_id = self:TrackSystemGetBigMonthCardActionID()
  eventData.battlepass_id = periodInfo.period_id
  eventData.battlepass_level = bigMonthCardInfo.level
  eventData.battlepass_exp = bigMonthCardInfo.exp
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.BattlePass, config.SubCategoryType.BattlePass_Event_Enter, eventData)
end

function s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_ExtraReward()
  local config = _SP.TrackSystem.Config
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.action_id = self:TrackSystemGetBigMonthCardActionID()
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.BattlePass, config.SubCategoryType.BattlePass_Extra_Reward, eventData)
end

function s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_BuyLevel()
  local config = _SP.TrackSystem.Config
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.action_id = self:TrackSystemGetBigMonthCardActionID()
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.BattlePass, config.SubCategoryType.BattlePass_Buy_Level, eventData)
end

function s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_Recommend()
  local config = _SP.TrackSystem.Config
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.action_id = self:TrackSystemGetBigMonthCardActionID()
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.BattlePass, config.SubCategoryType.BattlePass_Recommend, eventData)
end

function s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_EnterBuyBattlePass()
  local bigMonthCardInfo = self:GetBigMonthCardInfo()
  if not bigMonthCardInfo then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_EnterBuyBattlePass invalid big month card data")
    return
  end
  local config = _SP.TrackSystem.Config
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.action_id = self:TrackSystemGetBigMonthCardActionID()
  eventData.unique_id = tostring(self:TrackSystemGetBigMonthCardBuyActionID())
  eventData.original = tostring(self:GetBigMonthCardBuyOriginal())
  eventData.battlepass_type = tonumber(bigMonthCardInfo.grade or 0)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.BattlePass, config.SubCategoryType.BattlePass_Enter_Buy_BattlePass, eventData)
end

function s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_SystemLeave()
  if not self.bTrackSystemActiveing then
    return
  end
  local periodInfo = self:GetBigMonthCardPeriodInfo()
  local bigMonthCardInfo = self:GetBigMonthCardInfo()
  if not (periodInfo and periodInfo.period_id) or not bigMonthCardInfo then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_SystemLeave invalid big month card data")
    self:TrackSystemClearBigMonthCardActionID()
    return
  end
  local config = _SP.TrackSystem.Config
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.action_id = self:TrackSystemGetBigMonthCardActionID()
  eventData.tab_id = tostring(self.BigMonthCardTrackTabIndex)
  eventData.battlepass_id = periodInfo.period_id
  eventData.battlepass_level = bigMonthCardInfo.level
  eventData.battlepass_exp = bigMonthCardInfo.exp
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.BattlePass, config.SubCategoryType.BattlePass_System_Leave, eventData)
  self:TrackSystemClearBigMonthCardActionID()
end

function s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_PayClick(grade)
  local bigMonthCardInfo = self:GetBigMonthCardInfo()
  if not bigMonthCardInfo then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_PayClick invalid big month card data")
    return
  end
  local buyGradeConfig = _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade
  local buttonName = ({
    [buyGradeConfig.Low] = "1",
    [buyGradeConfig.High] = "2",
    [buyGradeConfig.Upgrade] = "3"
  })[grade]
  if nil == buttonName then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_PayClick invalid buy grade: %s", tostring(grade))
    return
  end
  local config = _SP.TrackSystem.Config
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.action_id = self:TrackSystemGetBigMonthCardActionID()
  eventData.battlepass_type = tonumber(bigMonthCardInfo.grade or 0)
  eventData.unique_id = tostring(self:TrackSystemGetBigMonthCardBuyActionID())
  eventData.button_name = tostring(buttonName)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.BattlePass, config.SubCategoryType.BattlePass_Pay_Click, eventData)
end

function s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_PaySuccess(battlepassType)
  if nil == battlepassType then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_PaySuccess invalid battlepass type")
    return
  end
  local config = _SP.TrackSystem.Config
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.action_id = self:TrackSystemGetBigMonthCardActionID()
  eventData.battlepass_type = tonumber(battlepassType)
  eventData.unique_id = tostring(self:TrackSystemGetBigMonthCardBuyActionID())
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.BattlePass, config.SubCategoryType.BattlePass_Pay_Success, eventData)
end

function s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_GetExp(getExpInfo)
  if not getExpInfo or not getExpInfo.event_id then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_GetExp invalid get exp info")
    return
  end
  local periodInfo = self:GetBigMonthCardPeriodInfo()
  local bigMonthCardInfo = self:GetBigMonthCardInfo()
  if not (periodInfo and periodInfo.period_id) or not bigMonthCardInfo then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_GetExp invalid big month card data")
    return
  end
  local taskIDList = {}
  local taskExpList = {}
  for _, eventID in ipairs(getExpInfo.event_id) do
    taskIDList[#taskIDList + 1] = tostring(eventID)
    local taskExp = ""
    for _, eventInfo in ipairs(bigMonthCardInfo.events or {}) do
      if eventInfo.cfg and tostring(eventInfo.cfg.id) == tostring(eventID) then
        taskExp = tostring(eventInfo.cfg.add_exp or "")
        break
      end
    end
    taskExpList[#taskExpList + 1] = taskExp
  end
  if #taskIDList <= 0 then
    _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackDataReport_BigMonthCard_GetExp event id list is empty")
    return
  end
  local config = _SP.TrackSystem.Config
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.action_id = self:TrackSystemGetBigMonthCardActionID()
  eventData.battlepass_id = periodInfo.period_id
  eventData.battlepass_task_id = string.format("[%s]", table.concat(taskIDList, ","))
  eventData.obtain_type = getExpInfo.claim_auto and 2 or 1
  eventData.tab_id = self:GetCurrMissionTabIndex()
  eventData.battlepass_task_exp = string.format("[%s]", table.concat(taskExpList, ","))
  eventData.battlepass_level_before = getExpInfo.LevelBefore
  eventData.battlepass_exp_before = getExpInfo.ExpBefore
  eventData.battlepass_level = getExpInfo.new_level
  eventData.battlepass_exp = getExpInfo.new_exp
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.BattlePass, config.SubCategoryType.BattlePass_Get_Exp, eventData)
end

function s_CSM_BMCUI_System:TrackSystemGetBigMonthCardActionID()
  local actionID = -1
  if not self.bTrackSystemActiveing then
    actionID = _SP.TrackSystem:UpdateActionID("BigMonthCard")
  else
    actionID = _SP.TrackSystem:GetActionID("BigMonthCard") or -1
    if actionID <= 0 then
      _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackSystemGetBigMonthCardActionID GetActionID is Invalid actionID: %s", tostring(actionID))
      actionID = _SP.TrackSystem:UpdateActionID("BigMonthCard")
      _SP.Logger.LogFormat("s_CSM_BMCUI_System:TrackSystemGetBigMonthCardActionID UpdateActionID actionID: %s", tostring(actionID))
    end
  end
  self.bTrackSystemActiveing = true
  return actionID
end

function s_CSM_BMCUI_System:TrackSystemClearBigMonthCardActionID()
  self.bTrackSystemActiveing = false
end

function s_CSM_BMCUI_System:TrackSystemGetBigMonthCardBuyActionID()
  local actionID = -1
  if not self.bTrackSystemBigMonthCardBuyActiveing then
    actionID = _SP.TrackSystem:UpdateActionID("BigMonthCardBuy")
  else
    actionID = _SP.TrackSystem:GetActionID("BigMonthCardBuy") or -1
    if actionID <= 0 then
      _SP.Logger.LogWarn("s_CSM_BMCUI_System:TrackSystemGetBigMonthCardBuyActionID GetActionID is Invalid actionID: %s", tostring(actionID))
      actionID = _SP.TrackSystem:UpdateActionID("BigMonthCardBuy")
      _SP.Logger.LogFormat("s_CSM_BMCUI_System:TrackSystemGetBigMonthCardBuyActionID UpdateActionID actionID: %s", tostring(actionID))
    end
  end
  self.bTrackSystemBigMonthCardBuyActiveing = true
  return actionID
end

function s_CSM_BMCUI_System:TrackSystemClearBigMonthCardBuyActionID()
  self.bTrackSystemBigMonthCardBuyActiveing = false
end

function s_CSM_BMCUI_System:ResolveJumpToBuyPage(Params)
  self.bJumpToBuyPage = false
  local ActiveParams = Params and Params.ActiveParams or {}
  local ActiveReasonParams = ActiveParams.active_reason
  if type(ActiveReasonParams) == "table" and ActiveReasonParams.JumpToBuyPage == true then
    self.bJumpToBuyPage = true
  end
end

function s_CSM_BMCUI_System:ConsumeJumpToBuyPage()
  local bJump = self.bJumpToBuyPage == true
  self.bJumpToBuyPage = false
  return bJump
end

function s_CSM_BMCUI_System:ResolveMainExposureSource(Params)
  local TrackSource = self.SubModuleConfig.TrackSource
  local TrackSourceByPreviousGroup = self.SubModuleConfig.TrackSourceByPreviousGroup or {}
  local ExplicitSource = Params and Params.ActiveParams and (not Params.ActiveParams.SystemJump or not Params.ActiveParams.SystemJump.Source) and Params.ActiveParams.ActivityMainEntry and Params.ActiveParams.ActivityMainEntry.Source
  if ExplicitSource then
    return ExplicitSource
  end
  local PreviousGroup = _SP.SystemFunctionController:GetAnotherSwitchingGroup("BigMonthCardUI")
  _SP.Logger.LogFormat("s_CSM_BMCUI_System:ResolveMainExposureSource PreviousGroup = %s", tostring(PreviousGroup))
  if PreviousGroup and TrackSourceByPreviousGroup[PreviousGroup] then
    return TrackSourceByPreviousGroup[PreviousGroup]
  end
  return TrackSource.Unknown
end

return s_CSM_BMCUI_System
