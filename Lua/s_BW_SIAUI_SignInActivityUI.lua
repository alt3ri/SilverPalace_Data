local s_BW_SIAUI_SignInActivityUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MAX_ITEM_HANDLE_ATTEMPTS = 3
local ITEM_HANDLE_RETRY_TICKS = 3

function s_BW_SIAUI_SignInActivityUI:OnConstruct()
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SignInActivityUI,
    AudioID = 0
  })
  self.SignInActivityModule = self:GetOtherSubModule("SignInActivity")
  self.SignInActivitySystem = self.SignInActivityModule:GetSignInActivitySystem()
  self.C_SignInActivityTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SignInActivityTable)
  self.bHasRedPoint = false
  self.CurrentSignInActivityUIData = nil
  self.WidgetName = nil
  self.ActivityID = 0
  self.SwitcherHandle = nil
  self.FirstIn = false
  self.ActivityNum = 0
  self.OnUpdateCountdownDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUpdateRedPointDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSignInActivityDataUpdateUIDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnClaimSignInActivityRewardUIDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnItemWidgetsLoadedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnItemWidgetReadyDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnItemPageReadyDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnItemQueueResetDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActivityPageChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ItemControllerIDTable = {}
  self.UILoadHandleTable = {}
  self.ItemWidgetCreatingTable = {}
  self.ItemRetiringStates = {}
  self.ItemHandleRetryStateTable = {}
  self.ItemCreatedTickTable = {}
  self.ItemWidgetLoadedCount = 0
  self.bItemWidgetsLoaded = false
  self.ItemQueueKey = nil
  self.ItemQueueGeneration = 0
  self.ItemPriorityPage = 0
  self.ItemPendingIndices = {}
  self.ItemTickSerial = 0
  self.ItemLastCreatedTick = nil
  self.ItemCreateFastTickHandle = nil
  self.bItemDisplayActive = false
  self.BindIDSignInActivityDataUpdate = self.SignInActivityModule:RegisterSignInActivityDataUpdateDelegate(self, self.OnSignInActivityDataUpdate)
  self.BindIDClaimSignInActivityReward = self.SignInActivityModule:RegisterClaimSignInActivityRewardDelegate(self, self.OnClaimSignInActivityReward)
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule and PopupModule.RegisterOnCurrencyListRuleBtnClicked then
    self.BindIDOnCurrencyListRuleBtnClicked = PopupModule:RegisterOnCurrencyListRuleBtnClicked(self, self.OnCurrencyListRuleBtnClicked)
  end
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisConnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetDisconnected)
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetEstablish)
end

function s_BW_SIAUI_SignInActivityUI:OnInitialize()
end

function s_BW_SIAUI_SignInActivityUI:OnUnInitialize()
  self:ClearItemWidgets()
  if self.OnUpdateCountdownDelegate ~= nil then
    self.OnUpdateCountdownDelegate:RemoveAll()
  end
  if nil ~= self.OnUpdateRedPointDelegate then
    self.OnUpdateRedPointDelegate:RemoveAll()
  end
  if nil ~= self.OnSignInActivityDataUpdateUIDelegate then
    self.OnSignInActivityDataUpdateUIDelegate:RemoveAll()
  end
  if nil ~= self.OnClaimSignInActivityRewardUIDelegate then
    self.OnClaimSignInActivityRewardUIDelegate:RemoveAll()
  end
  if nil ~= self.OnItemWidgetsLoadedDelegate then
    self.OnItemWidgetsLoadedDelegate:RemoveAll()
  end
  self.OnItemWidgetReadyDelegate:RemoveAll()
  self.OnItemPageReadyDelegate:RemoveAll()
  self.OnItemQueueResetDelegate:RemoveAll()
  if nil ~= self.OnActivityPageChangedDelegate then
    self.OnActivityPageChangedDelegate:RemoveAll()
  end
  local SignInActivityModule = self:GetOtherSubModule("SignInActivity")
  if SignInActivityModule then
    if self.BindIDSignInActivityDataUpdate then
      SignInActivityModule:UnRegisterSignInActivityDataUpdateDelegate(self.BindIDSignInActivityDataUpdate)
      self.BindIDSignInActivityDataUpdate = nil
    end
    if self.BindIDClaimSignInActivityReward then
      SignInActivityModule:UnRegisterClaimSignInActivityRewardDelegate(self.BindIDClaimSignInActivityReward)
      self.BindIDClaimSignInActivityReward = nil
    end
  end
  if self.BindIDOnCurrencyListRuleBtnClicked then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule and PopupModule.UnRegisterOnCurrencyListRuleBtnClicked then
      PopupModule:UnRegisterOnCurrencyListRuleBtnClicked(self.BindIDOnCurrencyListRuleBtnClicked)
    end
    self.BindIDOnCurrencyListRuleBtnClicked = nil
  end
  if nil ~= self.NetDisConnectedHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedHandle)
    self.NetDisConnectedHandle = nil
  end
  if nil ~= self.NetOnEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
    self.NetOnEstablishHandle = nil
  end
end

function s_BW_SIAUI_SignInActivityUI:OnCoreTick(DeltaTime)
  self.OnUpdateCountdownDelegate:Broadcast(DeltaTime)
end

function s_BW_SIAUI_SignInActivityUI:OnSystemFunctionLoad(Params, WaitingList)
end

function s_BW_SIAUI_SignInActivityUI:OnSystemFunctionActive(Params)
  local SwitcherParams = Params.SwitcherParams
  if not SwitcherParams then
    return
  end
  if Params.ActiveParams.SignInActivityUI then
    self.FirstIn = Params.ActiveParams.SignInActivityUI.bPop
  end
  self.SwitcherHandle = Params.SwitcherHandle
  self:SetActivityID(SwitcherParams.ActivityID or 0, true, SwitcherParams.PreparedActivityData)
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  if ActivitySubModule then
  end
  self:UpdateCurrentSignActivityUIData()
  local PreviousWidgetName = self.WidgetName
  local TargetWidgetName = self:ResolveSignInWidgetName(SwitcherParams)
  if nil ~= PreviousWidgetName and PreviousWidgetName ~= TargetWidgetName and self.ViewModel then
    self.ViewModel:CloseWidget(PreviousWidgetName)
  end
  self.WidgetName = TargetWidgetName
  self:LoadItemWidgets()
  if self.ViewModel then
    if not _SP.SPUtil.IsNullOrEmpty(self.WidgetName) then
      self.ViewModel:OpenWidget(self.WidgetName)
    end
  else
    _SP.Logger.LogWarn("s_BW_SIAUI_SignInActivityUI:OnSystemFunctionActive ViewModel is nil")
  end
end

function s_BW_SIAUI_SignInActivityUI:OnSystemFunctionUpdate(Params, Reason)
  local SwitcherParams = Params.SwitcherParams
  if not SwitcherParams then
    return
  end
  self.SwitcherHandle = Params.SwitcherHandle
  local PreviousWidgetName = self.WidgetName
  self:SetActivityID(SwitcherParams.ActivityID or 0, true, SwitcherParams.PreparedActivityData)
  self:UpdateCurrentSignActivityUIData()
  local TargetWidgetName = self:ResolveSignInWidgetName(SwitcherParams)
  self:LoadItemWidgets()
  if PreviousWidgetName ~= TargetWidgetName then
    if self.ViewModel and not _SP.SPUtil.IsNullOrEmpty(PreviousWidgetName) then
      self.ViewModel:CloseWidget(PreviousWidgetName)
    end
    self.WidgetName = TargetWidgetName
    if self.ViewModel and not _SP.SPUtil.IsNullOrEmpty(self.WidgetName) then
      self.ViewModel:OpenWidget(self.WidgetName)
    end
  else
    self.WidgetName = TargetWidgetName
  end
  self.OnSignInActivityDataUpdateUIDelegate:Broadcast()
end

function s_BW_SIAUI_SignInActivityUI:OnSystemFunctionDeActive(Params)
  self:SetItemDisplayActive(false)
  self.ActivityID = 0
  if self.SignInActivityModule ~= nil then
    self.SignInActivityModule:SetActivityID(self.ActivityID)
  end
  if self.ViewModel then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function s_BW_SIAUI_SignInActivityUI:RegisterUpdateCountdownDelegate(LuaObject, Callback, ...)
  self.OnUpdateCountdownDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIAUI_SignInActivityUI:UnRegisterUpdateCountdownDelegate(BindID)
  self.OnUpdateCountdownDelegate:UnRegister(BindID)
end

function s_BW_SIAUI_SignInActivityUI:RegisterUpdateRedPointDelegate(LuaObject, Callback, ...)
  self.OnUpdateRedPointDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIAUI_SignInActivityUI:UnRegisterUpdateRedPointDelegate(BindID)
  self.OnUpdateRedPointDelegate:UnRegister(BindID)
end

function s_BW_SIAUI_SignInActivityUI:RegisterSignInActivityDataUpdateUIDelegate(LuaObject, Callback, ...)
  return self.OnSignInActivityDataUpdateUIDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIAUI_SignInActivityUI:UnRegisterSignInActivityDataUpdateUIDelegate(BindID)
  self.OnSignInActivityDataUpdateUIDelegate:UnRegister(BindID)
end

function s_BW_SIAUI_SignInActivityUI:RegisterClaimSignInActivityRewardUIDelegate(LuaObject, Callback, ...)
  return self.OnClaimSignInActivityRewardUIDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIAUI_SignInActivityUI:UnRegisterClaimSignInActivityRewardUIDelegate(BindID)
  self.OnClaimSignInActivityRewardUIDelegate:UnRegister(BindID)
end

function s_BW_SIAUI_SignInActivityUI:RegisterActivityPageChangedDelegate(LuaObject, Callback, ...)
  return self.OnActivityPageChangedDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIAUI_SignInActivityUI:UnRegisterActivityPageChangedDelegate(BindID)
  self.OnActivityPageChangedDelegate:UnRegister(BindID)
end

function s_BW_SIAUI_SignInActivityUI:NotifyActivityPageChanged(bToStart)
  self.OnActivityPageChangedDelegate:Broadcast(bToStart)
end

function s_BW_SIAUI_SignInActivityUI:OnNetDisconnected()
  _SP.Logger.Log("s_BW_SIAUI_SignInActivityUI:OnNetDisconnected")
end

function s_BW_SIAUI_SignInActivityUI:OnNetEstablish()
  _SP.Logger.Log("s_BW_SIAUI_SignInActivityUI:OnNetEstablish")
  if self.SignInActivityModule and self.ActivityID and self.ActivityID > 0 then
    self.SignInActivityModule:RequestSignInActivityData(self.ActivityID, false)
  end
end

function s_BW_SIAUI_SignInActivityUI:OnSignInActivityDataUpdate()
  self:UpdateCurrentSignActivityUIData()
  self.OnUpdateRedPointDelegate:Broadcast()
  self.OnSignInActivityDataUpdateUIDelegate:Broadcast()
end

function s_BW_SIAUI_SignInActivityUI:OnClaimSignInActivityReward(ActivityID, RewardItemList)
  self:UpdateCurrentSignActivityUIData()
  self.OnUpdateRedPointDelegate:Broadcast()
  self.OnClaimSignInActivityRewardUIDelegate:Broadcast()
end

function s_BW_SIAUI_SignInActivityUI:DisplayClaimedSignInActivityRewards(ActivityID, RewardItemList)
  if ActivityID ~= self.ActivityID then
    _SP.Logger.LogWarn("s_BW_SIAUI_SignInActivityUI:DisplayClaimedSignInActivityRewards ActivityID:%d ~= self.ActivityID:%d", ActivityID, self.ActivityID)
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_BW_SIAUI_SignInActivityUI:DisplayClaimedSignInActivityRewards PlayerDetailDataModule is nil")
    return
  end
  self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReader then
    _SP.Logger.LogWarn("s_BW_SIAUI_SignInActivityUI:DisplayClaimedSignInActivityRewards ItemTableReader is nil")
    return
  end
  local DisplayRewardItems = {}
  for _, reward_item in ipairs(RewardItemList) do
    local RewardInfo = self.ItemTableReader:GetItemInfoById(reward_item.item_id)
    if RewardInfo and RewardInfo.ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard and RewardInfo.ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
      DisplayRewardItems[#DisplayRewardItems + 1] = {
        id = reward_item.item_id,
        num = reward_item.count,
        Rare = RewardInfo.Rare
      }
    end
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController and #DisplayRewardItems > 0 then
    SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", DisplayRewardItems, "ObtainItemsUI")
  end
end

function s_BW_SIAUI_SignInActivityUI:GetCurrentSignInActivityUIData()
  if self.CurrentSignInActivityUIData == nil then
    return nil
  end
  return _SP.SPUtil.MakeDeepConst(self.CurrentSignInActivityUIData)
end

function s_BW_SIAUI_SignInActivityUI:GetRewardData(Day)
  if self.CurrentSignInActivityUIData == nil then
    return nil
  end
  local RewardInfoList = self.CurrentSignInActivityUIData.RewardInfoList
  local DayReward = RewardInfoList[Day]
  return DayReward
end

function s_BW_SIAUI_SignInActivityUI:UpdateCurrentSignActivityUIData()
  local SignInActivityModule = self:GetOtherSubModule("SignInActivity")
  if SignInActivityModule then
    local CurrentSignInActivityData = SignInActivityModule:GetCurrentSignInActivityData()
    if CurrentSignInActivityData and CurrentSignInActivityData.bValid then
      self.CurrentSignInActivityUIData = self:ConvertToSignInActivityUIData(CurrentSignInActivityData)
    else
      _SP.Logger.LogWarn("UpdateCurrentSignActivityUIData CurrentSignInActivityData is nil or not valid")
    end
  end
end

function s_BW_SIAUI_SignInActivityUI:ConvertToSignInActivityUIData(CurrentSignInActivityData)
  if not CurrentSignInActivityData or not CurrentSignInActivityData.bValid then
    return {}
  end
  self.bHasRedPoint = false
  local SignInActivityUIData = _SP.DeepCopyTable(CurrentSignInActivityData, {})
  local SignInActivityConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SignInActivityTable, CurrentSignInActivityData.ActivityID)
  SignInActivityUIData.FirstPageDesc = _SP.DeepCopyTable(SignInActivityConfig and SignInActivityConfig.FirstPageDesc, {})
  SignInActivityUIData.SecondPageDesc = _SP.DeepCopyTable(SignInActivityConfig and SignInActivityConfig.SecondPageDesc, {})
  local RewardInfoList = SignInActivityUIData.RewardInfoList
  self.ActivityNum = _SP.CountOfTableValue(RewardInfoList)
  for Day = 1, #SignInActivityUIData.RewardInfoList do
    local RewardInfo = RewardInfoList[Day]
    local PreviousDayInfo = RewardInfoList[Day - 1]
    local TomorrowAvailable = PreviousDayInfo and PreviousDayInfo.HasLogin and not RewardInfo.HasLogin or false
    if RewardInfo.HasLogin then
      RewardInfo.StateText = RewardInfo.HasClaimed and 1030000208 or 1030000207
    else
      RewardInfo.StateText = 1030000206
    end
    RewardInfo.TomorrowAvailable = TomorrowAvailable
    RewardInfo.TomorrowAvailableText = 1030000205
    if RewardInfo.CanClaim then
      self.bHasRedPoint = true
    end
  end
  if self.RedDotUIModule and CurrentSignInActivityData.ActivityID and CurrentSignInActivityData.ActivityID > 0 then
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    local ActivityID = CurrentSignInActivityData.ActivityID
    for Day = 1, #SignInActivityUIData.RewardInfoList do
      self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
        {
          RedDotConfigType = RedDotClientConfigType.ActivityCenter_Tab_Normal_Client,
          DynamicId = ActivityID
        },
        {
          RedDotConfigType = RedDotClientConfigType.ActivitySignIn_Reward_Claimable,
          DynamicId = Day
        }
      })
      local RewardInfo = SignInActivityUIData.RewardInfoList[Day]
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.ActivitySignIn_Reward_Claimable, Day, RewardInfo and RewardInfo.CanClaim or false, "SignIn_UpdateData")
    end
  end
  SignInActivityUIData.bHasRedPoint = self.bHasRedPoint
  return SignInActivityUIData
end

function s_BW_SIAUI_SignInActivityUI:FormatActivityTime(StartTime, EndTime)
  local bServerTimeValid = _SP.GameTimeClockSystem:IsServerTimeValid()
  if not bServerTimeValid then
    _SP.Logger.LogWarn("s_BW_SIAUI_SignInActivityUI:FormatActivityTime ServerTime is invalid ")
    return ""
  end
  local CurrentTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if StartTime > CurrentTime then
    return _SP.MultiLanguageManager:GetLanguageTransData(1030000301)
  elseif EndTime <= CurrentTime then
    return _SP.MultiLanguageManager:GetLanguageTransData(1030000302)
  end
  local TimeStamp = math.abs(os.difftime(EndTime, CurrentTime))
  local Days = math.floor(TimeStamp / 86400)
  local RemainingSeconds = TimeStamp % 86400
  local Hours = math.floor(RemainingSeconds / 3600)
  RemainingSeconds = RemainingSeconds % 3600
  local Minutes = math.floor(RemainingSeconds / 60)
  local Seconds = RemainingSeconds % 60
  local FormattedTimeStr = ""
  if Days > 0 then
    FormattedTimeStr = string.format("<Time d=%d h=%d></Time>", Days, Hours)
  elseif Hours > 0 then
    FormattedTimeStr = string.format("<Time h=%d m=%d></Time>", Hours, Minutes)
  elseif Minutes > 0 then
    FormattedTimeStr = string.format("<Time m=%d s=%d></Time>", Minutes, Seconds)
  elseif Seconds > 0 then
    FormattedTimeStr = _SP.MultiLanguageManager:GetLanguageTransData(1030000302)
  end
  FormattedTimeStr = _SP.RichTextUtil.TryRichTextConversation(FormattedTimeStr)
  return FormattedTimeStr
end

function s_BW_SIAUI_SignInActivityUI:SliceSequence(sequence, start, finish)
  local result = {}
  for i = start or 1, finish or #sequence do
    result[#result + 1] = sequence[i]
  end
  return result
end

function s_BW_SIAUI_SignInActivityUI:GetDisplayCharacterData(ActivityID)
  if not self.CurrentSignInActivityUIData or not self.CurrentSignInActivityUIData.bValid then
    return nil
  end
  ActivityID = tonumber(ActivityID) or 0
  if ActivityID <= 0 then
    return nil
  end
  local ClientSignActivityTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SignInActivityTable, self.ActivityID)
  if not ClientSignActivityTableRow then
    _SP.Logger.LogCfgError("C_SignInActivityTable", self.ActivityID, nil, "GetDisplayCharacterData cant find activity config ActivityID:%d in C_SignInActivityTable", ActivityID)
    return nil
  end
  local CharacterID = ClientSignActivityTableRow.DisplayCharacterID or 0
  local P_CharacterTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharacterID)
  if not P_CharacterTableRow then
    if CharacterID > 0 then
      _SP.Logger.LogCfgError("P_CharacterTable", CharacterID, nil, "GetDisplayCharacterData cant find character config ActivityID:%d, CharacterID:%d in P_CharacterTable", ActivityID, CharacterID)
    end
    return nil
  end
  local C_CharacterClientTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
  if not C_CharacterClientTable then
    if CharacterID > 0 then
      _SP.Logger.LogCfgError("C_CharacterClientTable", CharacterID, nil, "GetDisplayCharacterData cant find character config ActivityID:%d, CharacterID:%d in C_CharacterClientTable", ActivityID, CharacterID)
    end
    return nil
  end
  local CharacterDisplayData = {}
  CharacterDisplayData.Identity_Type = P_CharacterTableRow.Identity_Type
  CharacterDisplayData.Element_Type = P_CharacterTableRow.Element_Type
  CharacterDisplayData.Name = C_CharacterClientTable.Name
  CharacterDisplayData.Title = C_CharacterClientTable.Title
  CharacterDisplayData.DisplayCharacterID = CharacterID
  CharacterDisplayData.IdentityWhiteIconPath = ""
  local C_IdentityRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, CharacterDisplayData.Identity_Type)
  if not C_IdentityRow then
    _SP.Logger.LogWarn("GetDisplayCharacterData cant find identity config ActivityID:%d, CharacterID:%d, IdentityType:%d in C_IdentityTable", ActivityID, CharacterID, CharacterDisplayData.Identity_Type)
  else
    CharacterDisplayData.IdentityWhiteIconPath = C_IdentityRow.WhiteIconPath
  end
  return CharacterDisplayData
end

function s_BW_SIAUI_SignInActivityUI:HasRedPoint()
  return self.bHasRedPoint
end

function s_BW_SIAUI_SignInActivityUI:SetActivityID(ActivityID, bSkipWidgetUpdate, PreparedActivityData)
  local LastActivityID = self.ActivityID or 0
  self.ActivityID = ActivityID or 0
  local SignInActivityModule = self:GetOtherSubModule("SignInActivity")
  if SignInActivityModule then
    SignInActivityModule:SetActivityID(self.ActivityID, PreparedActivityData and PreparedActivityData.SignInActivity)
    if not PreparedActivityData and LastActivityID ~= self.ActivityID and self.ActivityID > 0 then
      SignInActivityModule:RequestSignInActivityData(self.ActivityID)
    end
  end
  if LastActivityID ~= self.ActivityID and not bSkipWidgetUpdate and not _SP.SPUtil.IsNullOrEmpty(self.WidgetName) then
    local SwitcherHandle = self.SwitcherHandle
    local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SignInActivityUI
    local SwitcherParams = SwitcherHandle and SwitcherHandle.SwitcherParams and SwitcherHandle.SwitcherParams[SystemFunctionType]
    if SwitcherHandle and SwitcherHandle.IsActive and SwitcherHandle:IsActive() and SwitcherParams then
      self:UpdateCurrentSignActivityUIData()
      self:RefreshSignInActivityWidget(SwitcherParams)
      self.OnSignInActivityDataUpdateUIDelegate:Broadcast()
    end
  end
end

function s_BW_SIAUI_SignInActivityUI:GetActivityID()
  return self.ActivityID or 0
end

function s_BW_SIAUI_SignInActivityUI:GetCurrentWidgetName()
  return self.WidgetName or ""
end

function s_BW_SIAUI_SignInActivityUI:GetActivityNum()
  return self.ActivityNum or 0
end

function s_BW_SIAUI_SignInActivityUI:TryExitSystem()
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_BW_SIAUI_SignInActivityUI:GetSignWidgetInfo()
  local WidgetInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SignInActivityTable, self.ActivityID)
  if nil == WidgetInfo then
    _SP.Logger.LogCfgError("C_SignInActivityTable", self.ActivityID, nil, "s_BW_SIAUI_SignInActivityUI GetSignWidgetInfo in C_SignInActivityTable ActivityID:%d is nil", self.ActivityID)
    return nil
  end
  return WidgetInfo
end

function s_BW_SIAUI_SignInActivityUI:ResolveSignInWidgetName(SwitcherParams)
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  local DefaultWidgetName = SubModuleConfig.DefaultSignInWidgetName or ""
  local RequestedWidgetName = SwitcherParams and SwitcherParams.WidgetName
  if not _SP.SPUtil.IsNullOrEmpty(RequestedWidgetName) and RequestedWidgetName ~= DefaultWidgetName then
    return RequestedWidgetName
  end
  local WidgetInfo = self:GetSignWidgetInfo()
  local WidgetNameByTemplateType = SubModuleConfig.SignInWidgetNameByTemplateType or {}
  local TemplateWidgetName = WidgetInfo and WidgetNameByTemplateType[WidgetInfo.TemplateType]
  return TemplateWidgetName or DefaultWidgetName
end

function s_BW_SIAUI_SignInActivityUI:RefreshSignInActivityWidget(SwitcherParams)
  local PreviousWidgetName = self.WidgetName
  local TargetWidgetName = self:ResolveSignInWidgetName(SwitcherParams)
  self:LoadItemWidgets()
  if PreviousWidgetName ~= TargetWidgetName then
    if self.ViewModel and not _SP.SPUtil.IsNullOrEmpty(PreviousWidgetName) then
      self.ViewModel:CloseWidget(PreviousWidgetName)
    end
    self.WidgetName = TargetWidgetName
    if self.ViewModel and not _SP.SPUtil.IsNullOrEmpty(self.WidgetName) then
      self.ViewModel:OpenWidget(self.WidgetName)
    end
  else
    self.WidgetName = TargetWidgetName
  end
end

function s_BW_SIAUI_SignInActivityUI:GetInitialItemPage()
  if self.ActivityNum <= 7 then
    return 0
  end
  local RewardInfoList = self.CurrentSignInActivityUIData and self.CurrentSignInActivityUIData.RewardInfoList
  if not RewardInfoList then
    return 0
  end
  for Day = 1, 7 do
    if not RewardInfoList[Day] or RewardInfoList[Day].HasClaimed ~= true then
      return 0
    end
  end
  return 1
end

function s_BW_SIAUI_SignInActivityUI:CancelItemWidgetState(State)
  if self.UILoadHandleTable[State.WidgetName] == State.Handle then
    self.UILoadHandleTable[State.WidgetName] = nil
  end
  State.Cancelled = true
  if State.Creating then
    self.ItemRetiringStates[State.WidgetName] = State
  else
    State.Handle:ReleaseAll()
  end
end

function s_BW_SIAUI_SignInActivityUI:SetItemDisplayActive(bActive)
  self.bItemDisplayActive = true == bActive
  if self.bItemDisplayActive then
    self:StartItemCreateFastTick()
    return
  end
  self:StopItemCreateFastTick()
  if next(self.ItemWidgetCreatingTable) then
    self.ItemQueueGeneration = self.ItemQueueGeneration + 1
    local PendingStates = self.ItemWidgetCreatingTable
    self.ItemWidgetCreatingTable = {}
    for _, State in pairs(PendingStates) do
      self:CancelItemWidgetState(State)
    end
    self:PrioritizeItemPage(self.ItemPriorityPage)
  end
end

function s_BW_SIAUI_SignInActivityUI:PrioritizeItemPage(Page)
  local PriorityPage = 1 == Page and 1 or 0
  if self.ItemPriorityPage ~= PriorityPage then
    for Index, State in pairs(self.ItemWidgetCreatingTable) do
      if not State.Creating and math.floor((Index - 1) / 7) ~= PriorityPage then
        self.ItemWidgetCreatingTable[Index] = nil
        self:CancelItemWidgetState(State)
      end
    end
  end
  self.ItemPriorityPage = PriorityPage
  local PendingIndices = {}
  for Offset = 0, 1 do
    local PageIndex = (self.ItemPriorityPage + Offset) % 2
    local First = PageIndex * 7 + 1
    for Index = First, math.min(First + 6, self.ActivityNum) do
      local State = self.ItemWidgetCreatingTable[Index]
      if not self.ItemControllerIDTable[Index] and (not State or not State.Creating) then
        PendingIndices[#PendingIndices + 1] = Index
      end
    end
  end
  self.ItemPendingIndices = PendingIndices
  self:StartItemCreateFastTick()
end

function s_BW_SIAUI_SignInActivityUI:LoadItemWidgets()
  local WidgetInfo = self:GetSignWidgetInfo()
  if nil == WidgetInfo then
    return
  end
  local SignInUIType = _SP.DataManager.DataEnumTypeConfig.SignInUIType
  if WidgetInfo.TemplateType == SignInUIType.CommonList then
    if self.ItemQueueKey then
      self:ClearItemWidgets()
    end
    return
  end
  local EntryWidgetName = WidgetInfo.EntryWidgetName
  if _SP.SPUtil.IsNullOrEmpty(EntryWidgetName) then
    local ActivityID = self.ActivityID or 0
    _SP.Logger.LogCfgError("C_SignInActivityTable", ActivityID, nil, "s_BW_SIAUI_SignInActivityUI:LoadItemWidgets EntryWidgetName is nil or empty, ActivityID:%d", ActivityID)
    return
  end
  local ActivityNum = self:GetActivityNum()
  if ActivityNum <= 0 then
    return
  end
  local QueueKey = tostring(self.ActivityID) .. ":" .. tostring(WidgetInfo.TemplateType) .. ":" .. EntryWidgetName .. ":" .. tostring(ActivityNum)
  if self.ItemQueueKey ~= QueueKey then
    self:ClearItemWidgets()
    self.ItemQueueKey = QueueKey
    self.ItemPriorityPage = self:GetInitialItemPage()
  end
  self.ItemWidgetLoadedCount = _SP.CountOfTableValue(self.ItemControllerIDTable)
  self.bItemWidgetsLoaded = ActivityNum <= self.ItemWidgetLoadedCount
  self:PrioritizeItemPage(self.ItemPriorityPage)
  self:PrefetchItemWidgets()
end

function s_BW_SIAUI_SignInActivityUI:StartItemCreateFastTick()
  if not (not self.ItemCreateFastTickHandle and self.bItemDisplayActive) or not self.ItemQueueKey then
    return
  end
  if not self.ItemPendingIndices[1] and not next(self.ItemWidgetCreatingTable) and (not self.ItemLastCreatedTick or self.ItemTickSerial >= self.ItemLastCreatedTick + 2) then
    return
  end
  self.ItemCreateFastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnItemCreateFastTick)
end

function s_BW_SIAUI_SignInActivityUI:StopItemCreateFastTick()
  if not self.ItemCreateFastTickHandle then
    return
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.ItemCreateFastTickHandle)
  self.ItemCreateFastTickHandle = nil
end

function s_BW_SIAUI_SignInActivityUI:OnItemCreateFastTick(DeltaTime)
  if not self.bItemDisplayActive or not self.ItemQueueKey then
    self:StopItemCreateFastTick()
    return
  end
  self.ItemTickSerial = self.ItemTickSerial + 1
  self:PumpItemWidgetQueue()
  if not self.ItemPendingIndices[1] and not next(self.ItemWidgetCreatingTable) and (not self.ItemLastCreatedTick or self.ItemTickSerial >= self.ItemLastCreatedTick + 2) then
    self:StopItemCreateFastTick()
  end
end

function s_BW_SIAUI_SignInActivityUI:PumpItemWidgetQueue()
  if not self.bItemDisplayActive or not self.ItemQueueKey then
    return
  end
  self:PrefetchItemWidgets()
  local FirstIndex = self.ItemPendingIndices[1]
  if not FirstIndex then
    return
  end
  local PriorityPage = math.floor((FirstIndex - 1) / 7)
  for Position = 1, #self.ItemPendingIndices do
    local Index = self.ItemPendingIndices[Position]
    if math.floor((Index - 1) / 7) ~= PriorityPage then
      break
    end
    local State = self.ItemWidgetCreatingTable[Index]
    if State and State.Loaded and not State.Creating then
      table.remove(self.ItemPendingIndices, Position)
      State.Creating = true
      State.Handle:CreateWidget()
      return
    end
  end
  if not self.ItemWidgetCreatingTable[FirstIndex] then
    local WidgetInfo = self:GetSignWidgetInfo()
    local WidgetName = WidgetInfo and WidgetInfo.EntryWidgetName
    if WidgetName and self.ItemRetiringStates[WidgetName .. FirstIndex] then
      return
    end
    local RetryState = self.ItemHandleRetryStateTable[FirstIndex]
    if RetryState and RetryState.Attempts < MAX_ITEM_HANDLE_ATTEMPTS then
      return
    end
    table.remove(self.ItemPendingIndices, 1)
    self.ItemHandleRetryStateTable[FirstIndex] = nil
    _SP.Logger.LogWarn("SignIn Item load handle failed ActivityID:%s Index:%s Attempts:%s", tostring(self.ActivityID), tostring(FirstIndex), tostring(RetryState and RetryState.Attempts or 0))
  end
end

function s_BW_SIAUI_SignInActivityUI:PrefetchItemWidgets()
  if not self.ItemQueueKey then
    return
  end
  local WidgetInfo = self:GetSignWidgetInfo()
  local WidgetName = WidgetInfo and WidgetInfo.EntryWidgetName
  if _SP.SPUtil.IsNullOrEmpty(WidgetName) then
    return
  end
  local OriginalString = self.ParentSubModule.SubModuleConfig.ItemWidgetPath
  if _SP.SPUtil.IsNullOrEmpty(OriginalString) then
    return
  end
  local DynamicWidgetPath = string.gsub(OriginalString, "{0}", WidgetName)
  local Window = self.ParentSubModule.SubModuleConfig.ItemWidgetPrefetchWindow or 4
  local PrefetchedCount = 0
  for Position = 1, #self.ItemPendingIndices do
    local Index = self.ItemPendingIndices[Position]
    local ItemWidgetName = WidgetName .. Index
    if not self.ItemRetiringStates[ItemWidgetName] then
      PrefetchedCount = PrefetchedCount + 1
    end
    if Window < PrefetchedCount then
      break
    end
    local RetryState = self.ItemHandleRetryStateTable[Index]
    if not self.ItemWidgetCreatingTable[Index] and not self.ItemRetiringStates[ItemWidgetName] and (not RetryState or RetryState.Attempts < MAX_ITEM_HANDLE_ATTEMPTS and self.ItemTickSerial >= RetryState.NextTick) then
      local WidgetList = {
        {
          WidgetName = ItemWidgetName,
          WindowLayer = 0,
          WidgetPath = DynamicWidgetPath,
          ZOrder = 0,
          LuaFile = "Module/MainModule_BigWorld/SM_BW_SignInActivityUI/Controller/c_UMG_7DaySign_Item"
        }
      }
      local UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, ItemWidgetName)
      if UILoadHandle then
        self.ItemHandleRetryStateTable[Index] = nil
        self.UILoadHandleTable[ItemWidgetName] = UILoadHandle
        local Generation = self.ItemQueueGeneration
        local State = {
          Handle = UILoadHandle,
          WidgetName = ItemWidgetName,
          Loaded = false
        }
        self.ItemWidgetCreatingTable[Index] = State
        UILoadHandle:BindWidgetLoadedEvent(self, self.OnItemWidgetLoaded, Index, Generation, State)
        UILoadHandle:BindWidgetCreatedEvent(self, self.OnItemWidgetCreated, Index, Generation, State)
        UILoadHandle:LoadWidget()
      else
        self.ItemHandleRetryStateTable[Index] = {
          Attempts = RetryState and RetryState.Attempts + 1 or 1,
          NextTick = self.ItemTickSerial + ITEM_HANDLE_RETRY_TICKS
        }
      end
    end
  end
end

function s_BW_SIAUI_SignInActivityUI:OnItemWidgetLoaded(Index, Generation, State)
  if Generation ~= self.ItemQueueGeneration then
    return
  end
  if self.ItemWidgetCreatingTable[Index] == State then
    State.Loaded = true
  end
end

function s_BW_SIAUI_SignInActivityUI:OnItemWidgetCreated(ControllerIDList, Index, Generation, State)
  if State.Cancelled or Generation ~= self.ItemQueueGeneration or self.ItemWidgetCreatingTable[Index] ~= State or not State.Creating then
    State.Handle:ReleaseAll()
    if self.ItemRetiringStates[State.WidgetName] == State then
      self.ItemRetiringStates[State.WidgetName] = nil
    end
    return
  end
  self.ItemWidgetCreatingTable[Index] = nil
  local bHadControllerID = nil ~= self.ItemControllerIDTable[Index]
  for _, v in pairs(ControllerIDList or {}) do
    self.ItemControllerIDTable[Index] = v
    self.ItemCreatedTickTable[Index] = self.ItemTickSerial
    self.ItemLastCreatedTick = self.ItemTickSerial
    if not bHadControllerID then
      self.ItemWidgetLoadedCount = self.ItemWidgetLoadedCount + 1
      bHadControllerID = true
    end
    break
  end
  if not bHadControllerID then
    _SP.Logger.LogWarn("SignIn Item create failed ActivityID:%s Index:%s", tostring(self.ActivityID), tostring(Index))
    State.Handle:ReleaseAll()
    if self.UILoadHandleTable[State.WidgetName] == State.Handle then
      self.UILoadHandleTable[State.WidgetName] = nil
    end
    return
  end
  self.OnItemWidgetReadyDelegate:Broadcast(Index, self.ItemQueueGeneration)
  local Page = math.floor((Index - 1) / 7)
  if self:IsItemPageReady(Page) then
    self.OnItemPageReadyDelegate:Broadcast(Page, self.ItemQueueGeneration)
  end
  if self.ItemWidgetLoadedCount >= self.ActivityNum then
    self.bItemWidgetsLoaded = true
    self.OnItemWidgetsLoadedDelegate:Broadcast()
  end
end

function s_BW_SIAUI_SignInActivityUI:IsItemReadyForAttach(Index)
  local CreatedTick = self.ItemCreatedTickTable[Index]
  return nil ~= CreatedTick and self.ItemTickSerial >= CreatedTick + 2
end

function s_BW_SIAUI_SignInActivityUI:IsItemPageReady(Page)
  local First = (1 == Page and 7 or 0) + 1
  for Index = First, math.min(First + 6, self.ActivityNum) do
    if not self.ItemControllerIDTable[Index] then
      return false
    end
  end
  return true
end

function s_BW_SIAUI_SignInActivityUI:GetItemQueueGeneration()
  return self.ItemQueueGeneration
end

function s_BW_SIAUI_SignInActivityUI:RegisterItemWidgetReadyDelegate(LuaObject, Callback, ...)
  return self.OnItemWidgetReadyDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIAUI_SignInActivityUI:UnRegisterItemWidgetReadyDelegate(BindID)
  self.OnItemWidgetReadyDelegate:UnRegister(BindID)
end

function s_BW_SIAUI_SignInActivityUI:RegisterItemPageReadyDelegate(LuaObject, Callback, ...)
  return self.OnItemPageReadyDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIAUI_SignInActivityUI:UnRegisterItemPageReadyDelegate(BindID)
  self.OnItemPageReadyDelegate:UnRegister(BindID)
end

function s_BW_SIAUI_SignInActivityUI:RegisterItemQueueResetDelegate(LuaObject, Callback, ...)
  return self.OnItemQueueResetDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIAUI_SignInActivityUI:UnRegisterItemQueueResetDelegate(BindID)
  self.OnItemQueueResetDelegate:UnRegister(BindID)
end

function s_BW_SIAUI_SignInActivityUI:GetItemControllerID(Index)
  return self.ItemControllerIDTable[Index]
end

function s_BW_SIAUI_SignInActivityUI:IsItemWidgetsLoaded()
  return self.bItemWidgetsLoaded
end

function s_BW_SIAUI_SignInActivityUI:RegisterItemWidgetsLoadedDelegate(LuaObject, Callback, ...)
  return self.OnItemWidgetsLoadedDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_SIAUI_SignInActivityUI:UnRegisterItemWidgetsLoadedDelegate(BindID)
  self.OnItemWidgetsLoadedDelegate:UnRegister(BindID)
end

function s_BW_SIAUI_SignInActivityUI:ClearItemWidgets()
  self:StopItemCreateFastTick()
  self.ItemQueueGeneration = self.ItemQueueGeneration + 1
  self.OnItemQueueResetDelegate:Broadcast()
  local PendingStates = self.ItemWidgetCreatingTable
  self.ItemWidgetCreatingTable = {}
  for _, State in pairs(PendingStates) do
    self:CancelItemWidgetState(State)
  end
  for _, value in pairs(self.UILoadHandleTable) do
    value:ReleaseAll()
  end
  self.UILoadHandleTable = {}
  self.ItemHandleRetryStateTable = {}
  self.ItemCreatedTickTable = {}
  self.ItemLastCreatedTick = nil
  self.ItemPendingIndices = {}
  self.ItemQueueKey = nil
  self.ItemControllerIDTable = {}
  self.ItemWidgetLoadedCount = 0
  self.bItemWidgetsLoaded = false
end

function s_BW_SIAUI_SignInActivityUI:GetTrackStatusByRewardInfo(RewardInfo)
  local SMC = self.ParentSubModule.SubModuleConfig
  if nil == RewardInfo then
    return SMC.TrackStatus.WaitSign
  end
  if RewardInfo.HasClaimed then
    return SMC.TrackStatus.Claimed
  end
  if RewardInfo.CanClaim then
    return SMC.TrackStatus.CanClaim
  end
  if RewardInfo.TomorrowAvailable then
    return SMC.TrackStatus.TomorrowClaim
  end
  if RewardInfo.HasLogin then
    return SMC.TrackStatus.Sign
  end
  return SMC.TrackStatus.WaitSign
end

function s_BW_SIAUI_SignInActivityUI:GetRewardRowIDByDay(ActivityID, Day)
  ActivityID = tonumber(ActivityID) or 0
  Day = tonumber(Day) or 0
  if ActivityID <= 0 or Day <= 0 then
    return 0
  end
  local RewardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SignInActivityRewardTable)
  if not RewardTable then
    return 0
  end
  for _, RowData in pairs(RewardTable) do
    if RowData.ActivityID == ActivityID and RowData.Day == Day then
      return RowData.ID or 0
    end
  end
  return 0
end

function s_BW_SIAUI_SignInActivityUI:ReportTrackDayRewardClick(Day)
  if not self.ActivityID or self.ActivityID <= 0 then
    return
  end
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  local ActivityType = 0
  local IsUnlock = false
  if ActivitySubModule then
    local ActivityCenter = ActivitySubModule:GetSubModuleSystem("Activity_Center")
    if ActivityCenter then
      local ActivityData = ActivityCenter:GetActivityDataRef(self.ActivityID)
      if ActivityData then
        ActivityType = ActivityData.ActivityType or 0
        IsUnlock = ActivityData.bValid == true
      end
    end
  end
  local RewardInfo = self:GetRewardData(Day)
  local SMC = self.ParentSubModule.SubModuleConfig
  self:TrackDataReport_SignInActivity_ActivityClickSign({
    button_name = SMC.TrackButtonName.DayReward,
    activity_sign_id = self:GetRewardRowIDByDay(self.ActivityID, Day),
    status = self:GetTrackStatusByRewardInfo(RewardInfo),
    activity_id = self.ActivityID,
    activity_type = ActivityType,
    is_unlock = SMC.TrackBoolFlag[IsUnlock],
    red_dot = SMC.TrackBoolFlag[true == self.bHasRedPoint]
  })
end

function s_BW_SIAUI_SignInActivityUI:ReportTrackRewardPreviewClick(Day)
  if not self.ActivityID or self.ActivityID <= 0 then
    return
  end
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  local ActivityType = 0
  local IsUnlock = false
  if ActivitySubModule then
    local ActivityCenter = ActivitySubModule:GetSubModuleSystem("Activity_Center")
    if ActivityCenter then
      local ActivityData = ActivityCenter:GetActivityDataRef(self.ActivityID)
      if ActivityData then
        ActivityType = ActivityData.ActivityType or 0
        IsUnlock = ActivityData.bValid == true
      end
    end
  end
  local SMC = self.ParentSubModule.SubModuleConfig
  self:TrackDataReport_SignInActivity_ActivityClickSign({
    button_name = SMC.TrackButtonName.RewardPreview,
    activity_sign_id = self:GetRewardRowIDByDay(self.ActivityID, Day),
    activity_id = self.ActivityID,
    activity_type = ActivityType,
    is_unlock = SMC.TrackBoolFlag[IsUnlock],
    red_dot = SMC.TrackBoolFlag[true == self.bHasRedPoint]
  })
end

function s_BW_SIAUI_SignInActivityUI:OnCurrencyListRuleBtnClicked(FeatureKey)
  if _SP.SPUtil.IsNullOrEmpty(FeatureKey) then
    return
  end
  if not self.ActivityID or self.ActivityID <= 0 then
    return
  end
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  if not ActivitySubModule then
    return
  end
  local ActivityCenter = ActivitySubModule:GetSubModuleSystem("Activity_Center")
  if not ActivityCenter then
    return
  end
  local ActivityData = ActivityCenter:GetActivityDataRef(self.ActivityID)
  if not ActivityData or ActivityData.FeatureKey ~= FeatureKey then
    return
  end
  local Config = self.ParentSubModule.SubModuleConfig
  self:TrackDataReport_SignInActivity_ActivityClickSign({
    button_name = Config.TrackButtonName.Rule,
    activity_id = self.ActivityID,
    activity_type = ActivityData.ActivityType,
    is_unlock = Config.TrackBoolFlag[ActivityData.bValid == true],
    red_dot = Config.TrackBoolFlag[true == self.bHasRedPoint]
  })
end

function s_BW_SIAUI_SignInActivityUI:TrackDataReport_SignInActivity_ActivityClickSign(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  local SMC = self.ParentSubModule.SubModuleConfig
  event_data.action_id = tostring(_SP.TrackSystem:UpdateActionID(SMC.TrackActionName))
  event_data.button_name = tostring(Params.button_name or "")
  event_data.activity_sign_id = tostring(Params.activity_sign_id or "")
  event_data.status = tostring(Params.status or "")
  event_data.activity_id = tostring(Params.activity_id or "")
  event_data.activity_type = tostring(Params.activity_type or "")
  event_data.is_unlock = tostring(Params.is_unlock or "")
  event_data.red_dot = tostring(Params.red_dot or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Activity, config.CategoryType.Activity, config.SubCategoryType.Activity_Click_Sign, event_data)
end

function s_BW_SIAUI_SignInActivityUI:RequestClaimSignInActivityReward(Day)
  if self._ActivityMainUISystem and self._ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  self.SignInActivityModule:RequestClaimSignInActivityReward(self.ActivityID, Day)
end

return s_BW_SIAUI_SignInActivityUI
