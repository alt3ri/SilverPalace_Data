local s_CSM_AUI_AffinityMainUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AUI_AffinityMainUI:OnConstruct()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.AffinityMainUI,
    WidgetName = "UMG_AffinityUI_MainUI"
  })
  self.WaitingListKey = "AffinityMainUI_ReqAllAffinityInfo"
  self.WaitingListHandle = nil
  self.CharacterDataList = {}
  self.TargetCharacterUID = 0
  self.CurrentCharacterUID = 0
  self._PendingCharacterUID = 0
  self._IsCharacterSwitchActive = false
  self.CurrentAvatarIndex = 0
  self.PrevAvatarIndex = 0
  self.CurrentAffinityCharacterDetailData = nil
  self.CharacterUniqueID2IndexMap = {}
  self.ECharacterSortType = {
    Affinity = 1,
    Rare = 2,
    Level = 3
  }
  self.ECharacterSortOrder = {Ascending = 1, Descending = 2}
  self.PrevPageIndex = -1
  self.CurrPageIndex = -1
  self.PrevTabIndex = -1
  self.CurrTabIndex = -1
  self.PrevIntelligenceIndex = -1
  self.CurrIntelligenceIndex = -1
  self.PrevPlayIndex = -1
  self.CurrPlayIndex = -1
  self.CurrPlayingID = -1
  self.CharacterSortType = self.ECharacterSortType.Affinity
  self.CharacterSortOrder = self.ECharacterSortOrder.Descending
  self.OnSwitchCharacterShow = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCharacterSelectionChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSwitchPage = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSelectIntelligenceItem = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSelectPlayItem = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnOpenCharacterList = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSelectedPlayItemEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCharacterIndexChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_AUI_AffinityMainUI:OnInitialize()
  self.P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  self.C_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityLevel)
  self.C_AffinityCharacterBaseInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  self.C_AffinityCharacterIntel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterIntel)
  self.C_AffinityCharacterVoice = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterVoice)
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self.AffinityUIModule = self.ParentSubModule
  self.AffinityDisplayController = self.AffinityUIModule and self.AffinityUIModule:GetAffinityDisplayController()
  if not self.AffinityDisplayController then
    _SP.Logger.LogWarn("s_CSM_AUI_AffinityMainUI:OnInitialize AffinityDisplayController is nil")
  end
  self.BindIDOnAllAffinityChanged = self.AffinityModule:RegisterOnAllAffinityChanged(self, self.OnAllAffinityChanged)
  self.BindIDOnAffinityChanged = self.AffinityModule:RegisterOnAffinityChanged(self, self.OnAffinityChanged)
  self.BindIDRecvSendGiftResult = self.AffinityModule:RegisterOnRecvSendGiftResult(self, self.OnRecvSendGiftResult)
  self.BindIDRecvClaimRewardResult = self.AffinityModule:RegisterOnRecvClaimRewardResult(self, self.OnRecvClaimRewardResult)
  self.BindIDRecvAllAssistants = self.AffinityModule:RegisterOnRecvAllAssistants(self, self.OnRecvAllAssistants)
  self.BindIDRecvAssignAssistantResult = self.AffinityModule:RegisterOnRecvAssignAssistantResult(self, self.OnRecvAssignAssistantResult)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_AUI_AffinityMainUI:OnInitialize PlayerDetailDataModule is nil")
  end
  self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReader then
    _SP.Logger.LogWarn("s_CSM_AUI_AffinityMainUI:OnInitialize ItemTableReader is nil")
  end
  self.AudioConversionMap = self:ParseAudioConversion()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisConnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetDisconnected)
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetEstablish)
end

function s_CSM_AUI_AffinityMainUI:OnUnInitialize()
  self:SetCharacterSwitchActive(false)
  if self.WaitingListHandle then
    _SP.Logger.Log("s_CSM_AUI_AffinityMainUI:OnUnInitialize WaitingList OnWaitingOver, Key:" .. self.WaitingListKey)
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self._pending_waiting_list = nil
  if self.AffinityModule then
    if self.BindIDOnAllAffinityChanged then
      self.AffinityModule:UnRegisterOnAllAffinityChanged(self.BindIDOnAllAffinityChanged)
      self.BindIDOnAllAffinityChanged = nil
    end
    if self.BindIDOnAffinityChanged then
      self.AffinityModule:UnRegisterOnAffinityChanged(self.BindIDOnAffinityChanged)
      self.BindIDOnAffinityChanged = nil
    end
    if self.BindIDRecvSendGiftResult then
      self.AffinityModule:UnRegisterOnRecvSendGiftResult(self.BindIDRecvSendGiftResult)
      self.BindIDRecvSendGiftResult = nil
    end
    if self.BindIDRecvClaimRewardResult then
      self.AffinityModule:UnRegisterOnRecvClaimRewardResult(self.BindIDRecvClaimRewardResult)
      self.BindIDRecvClaimRewardResult = nil
    end
    if self.BindIDRecvAllAssistants then
      self.AffinityModule:UnRegisterOnRecvAllAssistants(self.BindIDRecvAllAssistants)
      self.BindIDRecvAllAssistants = nil
    end
    if self.BindIDRecvAssignAssistantResult then
      self.AffinityModule:UnRegisterOnRecvAssignAssistantResult(self.BindIDRecvAssignAssistantResult)
      self.BindIDRecvAssignAssistantResult = nil
    end
  end
  if self.NetDisConnectedHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedHandle)
    self.NetDisConnectedHandle = nil
  end
  if self.NetOnEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
    self.NetOnEstablishHandle = nil
  end
  if self.OnSwitchCharacterShow then
    self.OnSwitchCharacterShow:RemoveAll()
    self.OnSwitchCharacterShow = nil
  end
  if self.OnCharacterSelectionChanged then
    self.OnCharacterSelectionChanged:RemoveAll()
    self.OnCharacterSelectionChanged = nil
  end
  if self.OnSwitchPage then
    self.OnSwitchPage:RemoveAll()
    self.OnSwitchPage = nil
  end
  if self.OnSelectIntelligenceItem then
    self.OnSelectIntelligenceItem:RemoveAll()
    self.OnSelectIntelligenceItem = nil
  end
  if self.OnSelectPlayItem then
    self.OnSelectPlayItem:RemoveAll()
    self.OnSelectPlayItem = nil
  end
  if self.OnOpenCharacterList then
    self.OnOpenCharacterList:RemoveAll()
    self.OnOpenCharacterList = nil
  end
  if self.OnSelectedPlayItemEnd then
    self.OnSelectedPlayItemEnd:RemoveAll()
    self.OnSelectedPlayItemEnd = nil
  end
  if self.OnCharacterIndexChanged then
    self.OnCharacterIndexChanged:RemoveAll()
    self.OnCharacterIndexChanged = nil
  end
end

function s_CSM_AUI_AffinityMainUI:_ResolveTargetCharacterUID(EntryParams)
  if type(EntryParams) ~= "table" then
    return 0
  end
  local CharacterParams = EntryParams.CharacterParams
  local CharacterUIDParam, CharacterIDParam
  if type(CharacterParams) == "table" then
    CharacterUIDParam = CharacterParams.CharacterUID
    CharacterIDParam = CharacterParams.CharacterID
  end
  local CharacterUID = tonumber(CharacterUIDParam)
  if nil ~= CharacterUIDParam and nil == CharacterUID then
    _SP.Logger.LogWarn("s_CSM_AUI_AffinityMainUI:_ResolveTargetCharacterUID invalid CharacterParams.CharacterUID, Value:%s, Type:%s", tostring(CharacterUIDParam), type(CharacterUIDParam))
  end
  local CharacterID = tonumber(CharacterIDParam)
  if nil ~= CharacterIDParam and nil == CharacterID then
    _SP.Logger.LogWarn("s_CSM_AUI_AffinityMainUI:_ResolveTargetCharacterUID invalid CharacterParams.CharacterID, Value:%s, Type:%s", tostring(CharacterIDParam), type(CharacterIDParam))
  end
  CharacterUID = CharacterUID or 0
  CharacterID = CharacterID or 0
  if CharacterUID > 0 then
    return CharacterUID
  end
  if CharacterID <= 0 then
    local SystemJump = EntryParams.SystemJump
    local IntArgs = type(SystemJump) == "table" and SystemJump.IntArgs or nil
    CharacterID = type(IntArgs) == "table" and tonumber(IntArgs[1]) or 0
  end
  if CharacterID <= 0 or not self.PlayerDetailDataModule then
    return 0
  end
  CharacterUID = self.PlayerDetailDataModule:GetInstIDByCharacterID(CharacterID, nil, true) or 0
  return CharacterUID > 0 and CharacterUID or 0
end

function s_CSM_AUI_AffinityMainUI:OnSystemFunctionLoad(Params, WaitingList)
  self:SetCharacterSwitchActive(false)
  if self.AffinityDisplayController ~= nil then
    self.AffinityDisplayController:BeginSession()
  end
  _SP.Logger.Log("s_CSM_AUI_AffinityMainUI:OnSystemFunctionLoad WaitingList RegisterWaitingList Key:" .. self.WaitingListKey)
  local LoadParams = Params and Params.LoadParams
  self.TargetCharacterUID = self:_ResolveTargetCharacterUID(LoadParams)
  self.bIsSetAssistant = false
  if LoadParams and LoadParams.SetAssistant then
    self.bIsSetAssistant = true
  end
  self.AffinityModule:ReqAllAffinityInfo()
  self._pending_waiting_list = nil
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList(self.WaitingListKey)
    self._pending_waiting_list = WaitingList
  end
end

function s_CSM_AUI_AffinityMainUI:OnSystemFunctionActive(Params)
  self.AssistantCharacterID = -1
  self.AffinityModule:SetTrackSource(_SP.SystemFunctionController:GetAnotherSwitchingGroup("AffinityMainUI"))
  self.AffinityModule:UpdateTrackActionID()
  local ActiveParams = Params and Params.ActiveParams
  if ActiveParams then
    if ActiveParams.CharacterParams or ActiveParams.SystemJump then
      self.TargetCharacterUID = self:_ResolveTargetCharacterUID(ActiveParams)
    end
    if ActiveParams.SetAssistant then
      self.bIsSetAssistant = true
      self.AssistantCharacterID = tonumber(ActiveParams.SetAssistant.CharacterID) or 0
    end
  end
  if not self.bIsSetAssistant then
    self._IsCharacterSwitchActive = true
    if ActiveParams and ActiveParams.CharacterParams and ActiveParams.CharacterParams.TabIndex then
      self:SetCurrentPageIndex(ActiveParams.CharacterParams.TabIndex)
    end
    self.ViewModel:OpenWidget("UMG_AffinityUI_MainUI")
    self.AffinityDisplayController:AllowPlay(true)
  else
    self.ViewModel:OpenWidget("UMG_AffinityUI_SetUp")
  end
end

function s_CSM_AUI_AffinityMainUI:OnSystemFunctionUpdate(Params, Reason)
end

function s_CSM_AUI_AffinityMainUI:OnSystemFunctionDeActive(Params, SystemType)
  self:SetCharacterSwitchActive(false)
  self:ResetCharacterFilter()
  self.Super.Super.OnSystemFunctionDeActive(self, Params, SystemType)
end

function s_CSM_AUI_AffinityMainUI:OnSystemFunctionUnLoad(Params, SystemFunctionType)
  self:SetCharacterSwitchActive(false)
  if self.AffinityDisplayController then
    self.AffinityDisplayController:PrepareExit()
  end
end

function s_CSM_AUI_AffinityMainUI:ResetCharacterFilter()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    PlayerDetailDataModule:ResetCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Affinity)
  end
end

function s_CSM_AUI_AffinityMainUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_AUI_AffinityMainUI:TryExitSystemToCriticalGroup()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystemToCriticalGroup()
  end
end

function s_CSM_AUI_AffinityMainUI:OnNetDisconnected()
  _SP.Logger.Log("s_CSM_AUI_AffinityMainUI:OnNetDisconnected")
end

function s_CSM_AUI_AffinityMainUI:OnNetEstablish()
  _SP.Logger.Log("s_CSM_AUI_AffinityMainUI:OnNetEstablish")
  if self.AffinityModule then
    self.AffinityModule:ReqAllAffinityInfo()
  end
end

function s_CSM_AUI_AffinityMainUI:OnAllAffinityChanged()
  _SP.Logger.Log("s_CSM_AUI_AffinityUI:OnAllAffinityChanged")
  self:OnInitCharacterList()
  if not self.bIsSetAssistant then
    local PrevCharacterUID = self.CurrentCharacterUID
    self:AutoSelectTargetCharacter()
    if self.CurrentAffinityCharacterDetailData then
      if self.CurrentCharacterUID ~= PrevCharacterUID or self._pending_waiting_list ~= nil then
        self.AffinityDisplayController:InitCharacter(self.CurrentAffinityCharacterDetailData.CharacterID)
      end
    else
      _SP.Logger.LogWarn("s_CSM_AUI_AffinityMainUI:OnAllAffinityChanged CurrentAffinityCharacterDetailData is nil")
    end
    if self._pending_waiting_list then
      self.AffinityDisplayController:LoadAll(self._pending_waiting_list)
    else
      _SP.Logger.LogWarn("s_CSM_AUI_AffinityMainUI:OnAllAffinityChanged _pending_waiting_list is nil")
    end
  else
    _SP.Logger.Log("s_CSM_AUI_AffinityMainUI:OnAllAffinityChanged skip InitCharacter/LoadAll (SetAssistant mode)")
  end
  if self.CurrentAffinityCharacterDetailData then
    local AffinityData = self.AffinityModule:GetAffinityData(self.CurrentCharacterUID)
    if AffinityData then
      self:UpdateDetailDataUnlockStatus(self.CurrentAffinityCharacterDetailData, AffinityData)
    end
  end
  self._pending_waiting_list = nil
  if self.WaitingListHandle then
    _SP.Logger.Log("s_CSM_AUI_AffinityUI:OnAllAffinityChanged WaitingList OnWaitingOver Key:" .. self.WaitingListKey)
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_AUI_AffinityMainUI:OnAffinityChanged(UniqueID, CharacterID, UpdateType)
  local AffinityData = self.AffinityModule:GetAffinityData(UniqueID)
  if not AffinityData then
    _SP.Logger.LogWarn(" s_CSM_AUI_AffinityMainUI:OnAffinityChanged cant find AffinityData , UniqueID:%d", UniqueID)
    return
  end
  for _, OneCharacterListData in ipairs(self.CharacterDataList) do
    if OneCharacterListData.UniqueID == UniqueID then
      local LastAffinityLevel = OneCharacterListData.AffinityLevel
      local LastAffinityExp = OneCharacterListData.AffinityExp
      OneCharacterListData.AffinityLevel = AffinityData.Level
      OneCharacterListData.AffinityExp = AffinityData.Exp
      OneCharacterListData.bMaxLevel = AffinityData.bMaxLevel
      OneCharacterListData.AssistantPos = AffinityData.AssistantPos
      if LastAffinityLevel ~= AffinityData.Level then
      end
    end
  end
  local bIsAscending = self.CharacterSortOrder == self.ECharacterSortOrder.Ascending
  table.sort(self.CharacterDataList, function(A, B)
    return s_CSM_AUI_AffinityMainUI.SortAffinityCharacterList(A, B, bIsAscending, self.CharacterSortType)
  end)
  if UniqueID == self.CurrentCharacterUID and self.CurrentAffinityCharacterDetailData then
    self:UpdateDetailDataUnlockStatus(self.CurrentAffinityCharacterDetailData, AffinityData)
  end
  self:BuildCharacterUniqueID2IndexMap()
end

function s_CSM_AUI_AffinityMainUI:OnRecvSendGiftResult(UniqueID, GiftItemList)
end

function s_CSM_AUI_AffinityMainUI:OnRecvClaimRewardResult(UniqueID, RewardItemList)
  if UniqueID ~= self.CurrentCharacterUID then
    return
  end
end

function s_CSM_AUI_AffinityMainUI:OnRecvAllAssistants(AssistantNPCUIDMap)
end

function s_CSM_AUI_AffinityMainUI:OnRecvAssignAssistantResult(UniqueID, CharacterID, PositionID)
end

function s_CSM_AUI_AffinityMainUI.SortAffinityCharacterList(A, B, is_ascending, priority)
  local AffinityExpA = A.bMaxLevel and 0 or A.AffinityExp
  local AffinityExpB = B.bMaxLevel and 0 or B.AffinityExp
  if 1 == priority then
    if A.AffinityLevel ~= B.AffinityLevel then
      if is_ascending then
        return A.AffinityLevel < B.AffinityLevel
      else
        return A.AffinityLevel > B.AffinityLevel
      end
    elseif AffinityExpA ~= AffinityExpB then
      if is_ascending then
        return AffinityExpA < AffinityExpB
      else
        return AffinityExpA > AffinityExpB
      end
    elseif A.CharacterLevel ~= B.CharacterLevel then
      if is_ascending then
        return A.CharacterLevel < B.CharacterLevel
      else
        return A.CharacterLevel > B.CharacterLevel
      end
    elseif A.RareType ~= B.RareType then
      if is_ascending then
        return A.RareType < B.RareType
      else
        return A.RareType > B.RareType
      end
    else
      return A.CharacterID < B.CharacterID
    end
  elseif 2 == priority then
    if A.RareType ~= B.RareType then
      if is_ascending then
        return A.RareType < B.RareType
      else
        return A.RareType > B.RareType
      end
    elseif A.AffinityLevel ~= B.AffinityLevel then
      if is_ascending then
        return A.AffinityLevel < B.AffinityLevel
      else
        return A.AffinityLevel > B.AffinityLevel
      end
    elseif AffinityExpA ~= AffinityExpB then
      if is_ascending then
        return AffinityExpA < AffinityExpB
      else
        return AffinityExpA > AffinityExpB
      end
    elseif A.CharacterLevel ~= B.CharacterLevel then
      if is_ascending then
        return A.CharacterLevel < B.CharacterLevel
      else
        return A.CharacterLevel > B.CharacterLevel
      end
    else
      return A.CharacterID < B.CharacterID
    end
  elseif 3 == priority then
    if A.CharacterLevel ~= B.CharacterLevel then
      if is_ascending then
        return A.CharacterLevel < B.CharacterLevel
      else
        return A.CharacterLevel > B.CharacterLevel
      end
    elseif A.AffinityLevel ~= B.AffinityLevel then
      if is_ascending then
        return A.AffinityLevel < B.AffinityLevel
      else
        return A.AffinityLevel > B.AffinityLevel
      end
    elseif AffinityExpA ~= AffinityExpB then
      if is_ascending then
        return AffinityExpA < AffinityExpB
      else
        return AffinityExpA > AffinityExpB
      end
    elseif A.RareType ~= B.RareType then
      if is_ascending then
        return A.RareType < B.RareType
      else
        return A.RareType > B.RareType
      end
    else
      return A.CharacterID < B.CharacterID
    end
  end
end

function s_CSM_AUI_AffinityMainUI:ParseAffinityRewards(DetailData, ConfigRow)
  if not DetailData then
    _SP.Logger.LogWarn("ParseAffinityRewards DetailData is nil")
    return
  end
  if not ConfigRow then
    _SP.Logger.LogWarn("ParseAffinityRewards ConfigRow is nil")
    return
  end
  local Level = ConfigRow.Level
  local LevelMaxExp = ConfigRow.Exp
  local IsUnlocked = Level <= DetailData.AffinityLevel
  local IsMaxStageLevel
  local AffinityRewardData = {
    ID = ConfigRow.ID or 0,
    IsClaimed = Level <= DetailData.ClaimedRewardLevel,
    IsUnlocked = IsUnlocked,
    CanClaim = IsUnlocked and Level > DetailData.ClaimedRewardLevel,
    Level = Level,
    Stage = ConfigRow.Stage or 0,
    BreakTaskID = ConfigRow.BreakTaskId or 0,
    RewardItems = {},
    UnlockFunctions = {}
  }
  if ConfigRow.Reward then
    for _, RewardStr in ipairs(ConfigRow.Reward) do
      local StrRewardArray = _SP.SPUtil.split(RewardStr, "=")
      if StrRewardArray then
        local RewardItemID = tonumber(StrRewardArray[1]) or 0
        if RewardItemID > 0 then
          local RewardItemCount = tonumber(StrRewardArray[2]) or 0
          local RewardItem = {ItemID = RewardItemID, ItemCount = RewardItemCount}
          AffinityRewardData.RewardItems[#AffinityRewardData.RewardItems + 1] = RewardItem
        end
      end
    end
  end
  local ClientConfigRow = self.C_AffinityLevel and self.C_AffinityLevel[ConfigRow.ID]
  if ClientConfigRow and (ClientConfigRow.CharacterID ~= ConfigRow.CharacterID or ClientConfigRow.Level ~= ConfigRow.Level) then
    _SP.Logger.LogCfgError("C_AffinityLevel", ConfigRow.ID, nil, "ParseAffinityRewards C/P row mismatch, CharacterID:%d, Level:%d", ConfigRow.CharacterID, ConfigRow.Level)
    ClientConfigRow = nil
  end
  if ClientConfigRow and ClientConfigRow.UnlockFunctions then
    for _, FunctionID in ipairs(ClientConfigRow.UnlockFunctions) do
      AffinityRewardData.UnlockFunctions[#AffinityRewardData.UnlockFunctions + 1] = FunctionID
    end
  end
  if Level == DetailData.AffinityLevel then
    DetailData.AffinityLevelMaxExp = LevelMaxExp
  end
  DetailData.Rewards[#DetailData.Rewards + 1] = AffinityRewardData
end

function s_CSM_AUI_AffinityMainUI:ParseAffinityIntelligence(DetailData, ConfigRow)
  if not DetailData then
    _SP.Logger.LogWarn("ParseAffinityIntelligence DetailData is nil")
    return
  end
  if not ConfigRow then
    _SP.Logger.LogWarn("ParseAffinityIntelligence ConfigRow is nil")
    return
  end
  if ConfigRow.UnlockIntel then
    for _, IntelligenceID in ipairs(ConfigRow.UnlockIntel) do
      local IntelligenceConfig = self.C_AffinityCharacterIntel[IntelligenceID]
      if not IntelligenceConfig then
        _SP.Logger.LogWarn("ParseAffinityIntelligence cant find config in C_AffinityCharacterIntel IntelligenceID:%d", IntelligenceID)
      else
        local IntelType = IntelligenceConfig.IntelType or 1
        local IconPath = ""
        if 2 == IntelType then
          IconPath = IntelligenceConfig.IconPath or ""
        end
        local IntelligenceData = {
          IsUnlocked = ConfigRow.Level <= DetailData.AffinityLevel,
          Level = ConfigRow.Level,
          ID = IntelligenceID,
          Title = IntelligenceConfig.Title,
          Content = IntelligenceConfig.Content,
          IntelType = IntelType,
          IconPath = IconPath
        }
        DetailData.Intelligence[#DetailData.Intelligence + 1] = IntelligenceData
      end
    end
  end
end

function s_CSM_AUI_AffinityMainUI:_BuildRecommendGiftList(CharacterID)
  if not CharacterID or CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityMainUI] _BuildRecommendGiftList invalid CharacterID")
    return {}
  end
  local AffinityGiftTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityGift)
  if not AffinityGiftTable then
    _SP.Logger.LogCfgError("P_AffinityGift", nil, nil, "[AffinityMainUI] _BuildRecommendGiftList P_AffinityGift table is nil, CharacterID:%d", CharacterID)
    return {}
  end
  if not self.ItemTableReader then
    _SP.Logger.LogWarn("[AffinityMainUI] _BuildRecommendGiftList ItemTableReader is nil, CharacterID:%d", CharacterID)
    return {}
  end
  local TempList = {}
  for _, GiftRow in pairs(AffinityGiftTable) do
    local ItemID = GiftRow and GiftRow.ID
    if ItemID and GiftRow.PreferCharacters then
      local bPrefer = false
      for _, CharID in ipairs(GiftRow.PreferCharacters) do
        if CharID == CharacterID then
          bPrefer = true
          break
        end
      end
      if bPrefer then
        local Rare = 0
        local ItemInfo = self.ItemTableReader:GetItemInfoById(ItemID)
        if ItemInfo and ItemInfo.Rare then
          Rare = ItemInfo.Rare
        else
          _SP.Logger.LogWarn("[AffinityMainUI] _BuildRecommendGiftList cant resolve Rare for ItemID:%d, fallback to 0", ItemID)
        end
        TempList[#TempList + 1] = {ItemID = ItemID, Rare = Rare}
      end
    end
  end
  table.sort(TempList, function(a, b)
    if a.Rare ~= b.Rare then
      return a.Rare > b.Rare
    else
      return a.ItemID < b.ItemID
    end
  end)
  local Result = {}
  for _, Entry in ipairs(TempList) do
    Result[#Result + 1] = Entry.ItemID
  end
  return Result
end

function s_CSM_AUI_AffinityMainUI:ParseAffinityVoices(DetailData, ConfigRow)
  if not DetailData then
    _SP.Logger.LogWarn("ParseAffinityVoices DetailData is nil")
    return
  end
  if not ConfigRow then
    _SP.Logger.LogWarn("ParseAffinityVoices ConfigRow is nil")
    return
  end
  if ConfigRow.UnlockVoices then
    for _, VoiceConfigID in ipairs(ConfigRow.UnlockVoices) do
      local AffinityVoiceConfig = self.C_AffinityCharacterVoice[VoiceConfigID]
      if not AffinityVoiceConfig then
        _SP.Logger.LogWarn("ParseAffinityVoices cant find config in C_AffinityCharacterVoice VoiceConfigID:%d", VoiceConfigID)
      else
        local VoiceData = {
          IsUnlocked = ConfigRow.Level <= DetailData.AffinityLevel,
          Level = ConfigRow.Level,
          ID = VoiceConfigID,
          Title = AffinityVoiceConfig.Title,
          Content = AffinityVoiceConfig.Content,
          VoiceID = AffinityVoiceConfig.VoiceID,
          PlayAudioID = self:GetCharacterPlayAudioID(AffinityVoiceConfig.VoiceID, DetailData.CharacterID)
        }
        DetailData.Voices[#DetailData.Voices + 1] = VoiceData
      end
    end
  end
end

function s_CSM_AUI_AffinityMainUI:UpdateDetailDataUnlockStatus(DetailData, AffinityData)
  if not DetailData then
    _SP.Logger.LogWarn("UpdateDetailDataUnlockStatus DetailData is nil")
    return
  end
  if not AffinityData then
    _SP.Logger.LogWarn("UpdateDetailDataUnlockStatus AffinityData is nil")
    return
  end
  if DetailData.UniqueID ~= AffinityData.UniqueID then
    _SP.Logger.LogWarn("UpdateDetailDataUnlockStatus DetailData.UniqueID:%d ~= AffinityData.UniqueID:%d", DetailData.UniqueID, AffinityData.UniqueID)
    return
  end
  DetailData.AffinityLevel = AffinityData.Level
  DetailData.ClaimedRewardLevel = AffinityData.ClaimedRewardLevel
  DetailData.AssistantPos = AffinityData.AssistantPos
  DetailData.bMaxLevel = AffinityData.bMaxLevel
  DetailData.bAffinityUnlocked = AffinityData.bAffinityUnlocked
  for _, AffinityRewardData in ipairs(DetailData.Rewards) do
    AffinityRewardData.IsUnlocked = AffinityRewardData.Level <= DetailData.AffinityLevel
    AffinityRewardData.IsClaimed = AffinityRewardData.Level <= DetailData.ClaimedRewardLevel
    AffinityRewardData.CanClaim = AffinityRewardData.IsUnlocked and not AffinityRewardData.IsClaimed
  end
  for _, IntelligenceData in ipairs(DetailData.Intelligence) do
    IntelligenceData.IsUnlocked = IntelligenceData.Level <= DetailData.AffinityLevel
  end
  for _, VoiceData in ipairs(DetailData.Voices) do
    VoiceData.IsUnlocked = VoiceData.Level <= DetailData.AffinityLevel
  end
end

function s_CSM_AUI_AffinityMainUI:OnInitCharacterList()
  if not self.AffinityModule then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:OnInitCharacterList AffinityModule is nil")
    return
  end
  local AllAffinityDatas = self.AffinityModule:GetAllAffinityDataMap()
  if not AllAffinityDatas then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:OnInitCharacterList GetAllAffinityDataMap is nil")
    return
  end
  self.CharacterDataList = {}
  for _, AffinityData in pairs(AllAffinityDatas) do
    local SimpleCharacterData = {
      UniqueID = AffinityData.UniqueID,
      CharacterID = AffinityData.CharacterID,
      CharacterLevel = self:GetCharacterLevel(AffinityData.UniqueID),
      AffinityLevel = AffinityData.Level,
      AffinityExp = AffinityData.Exp,
      bMaxLevel = AffinityData.bMaxLevel,
      RareType = AffinityData.RareType,
      AssistantPos = AffinityData.AssistantPos,
      AvatarIconPath = self:GetCharacterAvatarIconPath(AffinityData.CharacterID),
      CharacterName = self:GetCharacterName(AffinityData.CharacterID),
      CharacterNameRevealed = AffinityData.CharacterNameRevealed or 0
    }
    self.CharacterDataList[#self.CharacterDataList + 1] = SimpleCharacterData
  end
  local bIsAscending = self.CharacterSortOrder == self.ECharacterSortOrder.Ascending
  table.sort(self.CharacterDataList, function(A, B)
    return s_CSM_AUI_AffinityMainUI.SortAffinityCharacterList(A, B, bIsAscending, self.CharacterSortType)
  end)
  self:BuildCharacterUniqueID2IndexMap()
  _SP.Logger.LogFormat("s_CSM_AUI_AffinityMainUI:OnInitCharacterList CharacterDataList:%d ", #self.CharacterDataList)
end

function s_CSM_AUI_AffinityMainUI:UpdateCharacterDetailDataByConfig(DetailData)
  if not DetailData then
    _SP.Logger.LogWarn("UpdateCharacterDetailDataByConfig DetailData is nil")
    return
  end
  local CharacterID = DetailData.CharacterID
  local ConfigRow = self.C_AffinityCharacterBaseInfo[CharacterID]
  if ConfigRow then
    DetailData.Identity = ConfigRow.Identity or 0
    DetailData.Birthday = ConfigRow.Birthday or 0
    DetailData.BloodType = ConfigRow.BloodType or 0
    DetailData.Interests = ConfigRow.Interests or 0
    DetailData.Skills = ConfigRow.Skills or 0
    DetailData.Preference = ConfigRow.Preference or 0
    DetailData.Description = ConfigRow.Description or 0
    DetailData.PreferGiftTypes = _SP.CopyTable(ConfigRow.PreferGiftTypes or {})
    if ConfigRow.Impressions and ConfigRow.Impressions[DetailData.Stage] then
      DetailData.Impression = ConfigRow.Impressions[DetailData.Stage]
    end
  else
    _SP.Logger.LogWarn("UpdateCharacterDetailDataByConfig C_AffinityCharacterBaseInfo config is nil, CharacterID:%d ", CharacterID)
  end
  DetailData.Rewards = {}
  DetailData.Intelligence = {}
  DetailData.Voices = {}
  for _, ConfigRow in pairs(self.P_AffinityLevel) do
    if ConfigRow.CharacterID == DetailData.CharacterID then
      self:ParseAffinityRewards(DetailData, ConfigRow)
      self:ParseAffinityIntelligence(DetailData, ConfigRow)
      self:ParseAffinityVoices(DetailData, ConfigRow)
    end
  end
  table.sort(DetailData.Rewards, function(a, b)
    return a.Level < b.Level
  end)
  table.sort(DetailData.Intelligence, function(a, b)
    local AType = a.IntelType or 1
    local BType = b.IntelType or 1
    if AType ~= BType then
      return AType < BType
    else
      return a.ID < b.ID
    end
  end)
  table.sort(DetailData.Voices, function(a, b)
    if a.Level ~= b.Level then
      return a.Level < b.Level
    else
      return a.ID < b.ID
    end
  end)
end

function s_CSM_AUI_AffinityMainUI:UpdateCurrentCharacterDetailData()
  if not self.CurrentCharacterUID then
    _SP.Logger.LogWarn("UpdateCurrentCharacterDetailData CurrentCharacterUID is nil")
    return
  end
  self.CurrentAffinityCharacterDetailData = self:GetAffinityCharacterDetailData(self.CurrentCharacterUID)
end

function s_CSM_AUI_AffinityMainUI:AutoSelectTargetCharacter()
  if not self.CharacterDataList or 0 == #self.CharacterDataList then
    _SP.Logger.LogWarn("s_CSM_AUI_AffinityMainUI:AutoSelectTargetCharacter CharacterDataList is nil or empty")
    return
  end
  local SelectedCharacterUID = 0
  local TargetCharacterUID = self.TargetCharacterUID
  if 0 == TargetCharacterUID and self._PendingCharacterUID > 0 then
    if self.CharacterUniqueID2IndexMap[self._PendingCharacterUID] ~= nil then
      return
    end
    self:CancelCharacterSwitch()
  end
  if TargetCharacterUID > 0 then
    for _, OneCharacterListData in ipairs(self.CharacterDataList) do
      if OneCharacterListData.UniqueID == TargetCharacterUID then
        SelectedCharacterUID = OneCharacterListData.UniqueID
        break
      end
    end
  end
  self.TargetCharacterUID = 0
  if 0 == SelectedCharacterUID and self.CurrentCharacterUID and self.CurrentCharacterUID > 0 then
    for _, OneCharacterListData in ipairs(self.CharacterDataList) do
      if OneCharacterListData.UniqueID == self.CurrentCharacterUID then
        SelectedCharacterUID = self.CurrentCharacterUID
        break
      end
    end
  end
  if 0 == SelectedCharacterUID then
    SelectedCharacterUID = self.CharacterDataList[1].UniqueID
  end
  self:SetCurrentCharacterUID(SelectedCharacterUID)
  _SP.Logger.LogFormat("s_CSM_AUI_AffinityMainUI:AutoSelectTargetCharacter TargetCharacterUID:%d SelectedCharacterUID:%d, CurrentCharacterUID:%d", TargetCharacterUID, SelectedCharacterUID, self.CurrentCharacterUID)
end

function s_CSM_AUI_AffinityMainUI:GetAffinityCharacterDetailData(UniqueID)
  UniqueID = UniqueID or 0
  if not self.AffinityModule then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:GetAffinityCharacterDetailData AffinityModule is nil")
    return nil
  end
  local AffinityData = self.AffinityModule:GetAffinityData(UniqueID)
  if not AffinityData then
    _SP.Logger.LogWarn("GetAffinityCharacterDetailData cant find AffinityData, UniqueID:%d ", UniqueID)
    return nil
  end
  local DetailData = {
    UniqueID = AffinityData.UniqueID,
    CharacterID = AffinityData.CharacterID,
    RevealID = AffinityData.RevealID,
    bAffinityUnlocked = AffinityData.bAffinityUnlocked,
    AffinityLevel = AffinityData.Level,
    RareType = AffinityData.RareType,
    ClaimedRewardLevel = AffinityData.ClaimedRewardLevel,
    AssistantPos = AffinityData.AssistantPos,
    Identity = 0,
    Birthday = 0,
    BloodType = 0,
    Interests = 0,
    Skills = 0,
    Preference = 0,
    Description = 0,
    Stage = AffinityData.Stage,
    PreferGiftTypes = {},
    Impression = 0,
    Rewards = {},
    Intelligence = {},
    Voices = {},
    RecommendGiftList = {},
    AvatarIconPath = self:GetCharacterAvatarIconPath(AffinityData.CharacterID),
    CharacterName = self:GetCharacterName(AffinityData.CharacterID),
    CharacterNameRevealed = AffinityData.CharacterNameRevealed or 0,
    bMaxLevel = AffinityData.bMaxLevel,
    AffinityLevelMaxExp = 0,
    AffinityExp = AffinityData.Exp
  }
  self:UpdateCharacterDetailDataByConfig(DetailData)
  DetailData.RecommendGiftList = self:_BuildRecommendGiftList(AffinityData.CharacterID)
  return DetailData
end

function s_CSM_AUI_AffinityMainUI:TryClaimAffinityReward(UniqueID)
  UniqueID = UniqueID or 0
  if not self.AffinityModule then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:TryClaimAffinityReward AffinityModule is nil")
    return
  end
  self.AffinityModule:ReqClaimAffinityReward(UniqueID)
end

function s_CSM_AUI_AffinityMainUI:TryAssignAssistant(UniqueID, PositionID)
  UniqueID = UniqueID or 0
  if not self.AffinityModule then
    _SP.Logger.LogWarn("s_CSM_A_Affinity:TryAssignAssistant AffinityModule is nil")
    return
  end
  self.AffinityModule:ReqAssignAssistant(UniqueID, PositionID)
end

function s_CSM_AUI_AffinityMainUI:SetCurrentCharacterUID(UniqueID)
  UniqueID = UniqueID or 0
  if UniqueID == self:GetTargetCharacterUID() then
    return
  end
  local AffinityData = self.AffinityModule and self.AffinityModule:GetAffinityData(UniqueID)
  if nil == AffinityData or nil == self.CharacterUniqueID2IndexMap[UniqueID] then
    _SP.Logger.LogWarn("s_CSM_AUI_AffinityMainUI:SetCurrentCharacterUID: Invalid target UID=%s", tostring(UniqueID))
    return
  end
  if self._IsCharacterSwitchActive and not self.bIsSetAssistant and self.CurrentCharacterUID > 0 then
    self._PendingCharacterUID = UniqueID
    self.OnCharacterSelectionChanged:Broadcast()
    if not self.AffinityDisplayController:PrepareSwitch(AffinityData.CharacterID) then
      self:CancelCharacterSwitch()
    end
    return
  end
  self.CurrentCharacterUID = UniqueID
  self:UpdateCurrentCharacterDetailData()
  self.PrevAvatarIndex = self.CurrentAvatarIndex
  self.CurrentAvatarIndex = self.CharacterUniqueID2IndexMap[self.CurrentCharacterUID]
  self.AffinityDisplayController:InitCharacter(self.CurrentAffinityCharacterDetailData.CharacterID)
end

function s_CSM_AUI_AffinityMainUI:GetTargetCharacterUID()
  return self._PendingCharacterUID > 0 and self._PendingCharacterUID or self.CurrentCharacterUID
end

function s_CSM_AUI_AffinityMainUI:GetTargetAvatarIndex()
  return self.CharacterUniqueID2IndexMap[self:GetTargetCharacterUID()]
end

function s_CSM_AUI_AffinityMainUI:SetCharacterSwitchActive(bActive)
  self._IsCharacterSwitchActive = bActive
  if not bActive then
    self:CancelCharacterSwitch()
  end
end

function s_CSM_AUI_AffinityMainUI:CancelCharacterSwitch()
  local bHadPending = self._PendingCharacterUID > 0
  self._PendingCharacterUID = 0
  if self.AffinityDisplayController ~= nil then
    self.AffinityDisplayController:DiscardSwitch()
  end
  if bHadPending and nil ~= self.OnCharacterSelectionChanged then
    self.OnCharacterSelectionChanged:Broadcast()
  end
end

function s_CSM_AUI_AffinityMainUI:OnCharacterSequenceSwitchReady(CharacterID)
  if not self._IsCharacterSwitchActive or self._PendingCharacterUID <= 0 then
    return
  end
  local UniqueID = self._PendingCharacterUID
  local DetailData = self:GetAffinityCharacterDetailData(UniqueID)
  if nil == DetailData or DetailData.CharacterID ~= CharacterID or nil == self.CharacterUniqueID2IndexMap[UniqueID] then
    self:CancelCharacterSwitch()
    return
  end
  if not self.AffinityDisplayController:ApplySwitch(CharacterID) then
    self:CancelCharacterSwitch()
    return
  end
  self._PendingCharacterUID = 0
  if UniqueID ~= self.CurrentCharacterUID then
    self.CurrentCharacterUID = UniqueID
    self.CurrentAffinityCharacterDetailData = DetailData
    self.PrevAvatarIndex = self.CurrentAvatarIndex
    self.CurrentAvatarIndex = self.CharacterUniqueID2IndexMap[UniqueID]
    self:SwitchCharacterShow()
  end
  self.AffinityDisplayController:RefreshWindow()
end

function s_CSM_AUI_AffinityMainUI:GetCurrentCharacterUID()
  return self.CurrentCharacterUID
end

function s_CSM_AUI_AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  return self.CurrentAffinityCharacterDetailData
end

function s_CSM_AUI_AffinityMainUI:ReportMainClick(ButtonName, ExtraParams)
  local CurrDetailData = self.CurrentAffinityCharacterDetailData
  CurrDetailData = "6" == ButtonName and self._PendingCharacterUID > 0 and self:GetAffinityCharacterDetailData(self._PendingCharacterUID) or CurrDetailData
  local Params = ExtraParams or {}
  Params.button_name = ButtonName
  if Params.preview_content == nil then
    Params.preview_content = tostring(self.CurrPageIndex > 0 and self.CurrPageIndex or 1)
  end
  Params.fav_character_id = Params.fav_character_id or CurrDetailData and CurrDetailData.CharacterID or 0
  Params.favorability_level = CurrDetailData and CurrDetailData.AffinityLevel or 0
  Params.favorability_num = CurrDetailData and CurrDetailData.AffinityExp or 0
  Params.favorability_num_ceiling = CurrDetailData and CurrDetailData.AffinityLevelMaxExp or 0
  self.AffinityModule:TrackDataReport_Affinity_Main(Params)
end

function s_CSM_AUI_AffinityMainUI:GetCharacterDataList()
  return self.CharacterDataList
end

function s_CSM_AUI_AffinityMainUI:SetCurrentAvatarIndex(Index)
  self.CurrentAvatarIndex = Index
end

function s_CSM_AUI_AffinityMainUI:GetCurrentAvatarIndex()
  return self.CurrentAvatarIndex
end

function s_CSM_AUI_AffinityMainUI:GetPrevAvatarIndex()
  return self.PrevAvatarIndex
end

function s_CSM_AUI_AffinityMainUI:SetCurrentPageIndex(Index)
  self.PrevPageIndex = self.CurrPageIndex
  self.CurrPageIndex = Index
end

function s_CSM_AUI_AffinityMainUI:SetCurrentTabIndex(Index)
  self.PrevTabIndex = self.CurrTabIndex
  self.CurrTabIndex = Index
end

function s_CSM_AUI_AffinityMainUI:GetCurrentPageIndex()
  return self.PrevPageIndex, self.CurrPageIndex
end

function s_CSM_AUI_AffinityMainUI:GetCurrentTabIndex()
  return self.PrevTabIndex, self.CurrTabIndex
end

function s_CSM_AUI_AffinityMainUI:GetCharacterDataByIndex(Index)
  return self.CharacterDataList[Index]
end

function s_CSM_AUI_AffinityMainUI:GetCurrentCharacterData()
  return self.CharacterDataList[self.CurrentAvatarIndex]
end

function s_CSM_AUI_AffinityMainUI:SwitchCharacterShow()
  if self._PendingCharacterUID > 0 then
    return
  end
  self.OnSwitchCharacterShow:Broadcast()
end

function s_CSM_AUI_AffinityMainUI:RegisterOnSwitchCharacterShow(LuaObject, Callback)
  return self.OnSwitchCharacterShow:Register(LuaObject, Callback)
end

function s_CSM_AUI_AffinityMainUI:UnRegisterOnSwitchCharacterShow(BindID)
  if self.OnSwitchCharacterShow then
    self.OnSwitchCharacterShow:UnRegister(BindID)
  end
end

function s_CSM_AUI_AffinityMainUI:RegisterOnCharacterSelectionChanged(LuaObject, Callback)
  return self.OnCharacterSelectionChanged:Register(LuaObject, Callback)
end

function s_CSM_AUI_AffinityMainUI:UnRegisterOnCharacterSelectionChanged(BindID)
  if self.OnCharacterSelectionChanged then
    self.OnCharacterSelectionChanged:UnRegister(BindID)
  end
end

function s_CSM_AUI_AffinityMainUI:SwitchPageShow()
  self.OnSwitchPage:Broadcast()
end

function s_CSM_AUI_AffinityMainUI:RegisterOnSwitchPageShow(LuaObject, Callback)
  return self.OnSwitchPage:Register(LuaObject, Callback)
end

function s_CSM_AUI_AffinityMainUI:UnRegisterOnSwitchPageShow(BindID)
  if self.OnSwitchPage then
    self.OnSwitchPage:UnRegister(BindID)
  end
end

function s_CSM_AUI_AffinityMainUI:GetCharacterAvatarIconPath(CharacterID)
  local AvatarIconName = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(CharacterID)
  return AvatarIconName
end

function s_CSM_AUI_AffinityMainUI:GetCharacterName(CharacterID)
  local CharacterClientTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID) or {}
  return CharacterClientTable.Name
end

function s_CSM_AUI_AffinityMainUI:GetCharacterLevel(UniqueID)
  if self.PlayerDetailDataModule then
    return self.PlayerDetailDataModule:GetCharacterLevel(UniqueID)
  end
end

function s_CSM_AUI_AffinityMainUI:CloseSetAssistant()
  self.ViewModel:CloseWidget("UMG_AffinityUI_SetUp")
  if self.bIsSetAssistant then
    self:TryExitSystem()
  else
    self.ViewModel:OpenWidget("UMG_AffinityUI_MainUI")
  end
end

function s_CSM_AUI_AffinityMainUI:GetAssistantCharacterID()
  return self.AssistantCharacterID
end

function s_CSM_AUI_AffinityMainUI:SetAssistantCharacterID(CharacterID)
  self.AssistantCharacterID = CharacterID
end

function s_CSM_AUI_AffinityMainUI:SetSelectedIntelligenceItemIndex(Index)
  self.PrevIntelligenceIndex = self.CurrIntelligenceIndex
  self.CurrIntelligenceIndex = Index
  if -1 ~= Index then
    self.ViewModel:OpenWidget("UMG_AffinityUI_Intelligence_Popup")
  else
    self.ViewModel:CloseWidget("UMG_AffinityUI_Intelligence_Popup")
  end
  self.OnSelectIntelligenceItem:Broadcast(Index)
end

function s_CSM_AUI_AffinityMainUI:GetSelectedIntelligenceItemIndex()
  return self.PrevIntelligenceIndex, self.CurrIntelligenceIndex
end

function s_CSM_AUI_AffinityMainUI:RegisterOnSelectIntelligenceItem(LuaObject, Callback, ...)
  return self.OnSelectIntelligenceItem:Register(LuaObject, Callback, ...)
end

function s_CSM_AUI_AffinityMainUI:UnRegisterOnSelectIntelligenceItem(BindID)
  self.OnSelectIntelligenceItem:UnRegister(BindID)
end

function s_CSM_AUI_AffinityMainUI:SetSelectedPlayItemIndex(Index)
  self.PrevPlayIndex = self.CurrPlayIndex
  self.CurrPlayIndex = Index
  self.OnSelectPlayItem:Broadcast()
end

function s_CSM_AUI_AffinityMainUI:GetSelectedPlayItemIndex()
  return self.PrevPlayIndex, self.CurrPlayIndex
end

function s_CSM_AUI_AffinityMainUI:SetCurrPlayingID(PlayingID)
  self.CurrPlayingID = PlayingID
end

function s_CSM_AUI_AffinityMainUI:GetCurrPlayingID()
  return self.CurrPlayingID
end

function s_CSM_AUI_AffinityMainUI:RegisterOnSelectPlayItem(LuaObject, Callback, ...)
  return self.OnSelectPlayItem:Register(LuaObject, Callback, ...)
end

function s_CSM_AUI_AffinityMainUI:UnRegisterOnSelectPlayItem(BindID)
  if self.OnSelectPlayItem then
    self.OnSelectPlayItem:UnRegister(BindID)
  end
end

function s_CSM_AUI_AffinityMainUI:RegisterOnSelectedPlayItemEnd(LuaObject, Callback, ...)
  return self.OnSelectedPlayItemEnd:Register(LuaObject, Callback, ...)
end

function s_CSM_AUI_AffinityMainUI:UnRegisterOnSelectedPlayItemEnd(BindID)
  if self.OnSelectedPlayItemEnd then
    self.OnSelectedPlayItemEnd:UnRegister(BindID)
  end
end

function s_CSM_AUI_AffinityMainUI:ParseAudioConversion()
  local C_AudioConversion = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AudioConversion) or {}
  local AudioConversionData = {}
  for _, ConfigRow in pairs(C_AudioConversion) do
    if not AudioConversionData[ConfigRow.ID] then
      AudioConversionData[ConfigRow.ID] = {}
    end
    local CharacterConversionData = ConfigRow.CharacterConversion
    if 0 == #CharacterConversionData % 2 then
      for i = 1, #CharacterConversionData, 2 do
        AudioConversionData[ConfigRow.ID][CharacterConversionData[i]] = CharacterConversionData[i + 1]
      end
    else
      _SP.Logger.LogWarn("C_AudioConversion \233\133\141\232\161\168\230\160\188\229\188\143\233\148\153\232\175\175 AudioID = %s", ConfigRow.ID)
    end
  end
  table.sort(AudioConversionData)
  _SP.Logger.LogFormat("s_CSM_AUI_AffinityMainUI ParseAudioConversion AudioConversionData\239\188\154%s", _SP.SPUtil.print_r_dump(AudioConversionData))
  return AudioConversionData
end

function s_CSM_AUI_AffinityMainUI:GetCharacterPlayAudioID(VoiceID, CharacterID)
  local PlayAudioID
  if self.AudioConversionMap then
    local CharacterConversionData = self.AudioConversionMap[VoiceID]
    if CharacterConversionData then
      PlayAudioID = CharacterConversionData[CharacterID]
    end
  end
  return PlayAudioID
end

function s_CSM_AUI_AffinityMainUI:BroadcastOpenCharacterList()
  self.OnOpenCharacterList:Broadcast()
end

function s_CSM_AUI_AffinityMainUI:RegisterOnOpenCharacterList(LuaObject, Callback, ...)
  return self.OnOpenCharacterList:Register(LuaObject, Callback, ...)
end

function s_CSM_AUI_AffinityMainUI:UnRegisterOnOpenCharacterList(BindID)
  self.OnOpenCharacterList:UnRegister(BindID)
end

function s_CSM_AUI_AffinityMainUI:GetFilterCharacterDataList()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local FilterCharacterList = {}
  if not PlayerDetailDataModule then
    _SP.Logger.LogFormat("s_CSM_AUI_AffinityMainUI PlayerDetailDataModule is nil")
  end
  local PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if PlayerDetailDataModule:HasCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Affinity) then
    local FilterFunc = PlayerDetailDataModule:MakeCharacterFilter_Affinity(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Affinity)
    local CharacterDataList = _SP.SPUtil.clone(self.CharacterDataList)
    for index, CharacterData in ipairs(CharacterDataList) do
      local CharacterBaseInfo = PlayerDetailSystem:GetCharacterBaseInfo(CharacterData.UniqueID)
      if FilterFunc and FilterFunc(CharacterBaseInfo) then
        FilterCharacterList[#FilterCharacterList + 1] = CharacterData
      end
    end
    return true, FilterCharacterList
  end
  return false, self.CharacterDataList
end

function s_CSM_AUI_AffinityMainUI:GetFilterAndSortedCharacterDataList()
  local UniqueID2IndexMap = {}
  local HasFilter, FilterCharacterDataList = self:GetFilterCharacterDataList()
  local FilterAndSortedCharacterDataList = _SP.SPUtil.clone(FilterCharacterDataList)
  local bIsAscending = self.CharacterSortOrder == self.ECharacterSortOrder.Ascending
  local CurrentCharacterData = self:GetCurrentCharacterData()
  local bExists = false
  if CurrentCharacterData then
    for _, data in ipairs(FilterAndSortedCharacterDataList) do
      if data.CharacterID == CurrentCharacterData.CharacterID then
        bExists = true
        break
      end
    end
    if not bExists then
      table.insert(FilterAndSortedCharacterDataList, CurrentCharacterData)
    end
  end
  table.sort(FilterAndSortedCharacterDataList, function(A, B)
    return s_CSM_AUI_AffinityMainUI.SortAffinityCharacterList(A, B, bIsAscending, self.CharacterSortType)
  end)
  for index, characterData in pairs(FilterAndSortedCharacterDataList) do
    UniqueID2IndexMap[characterData.UniqueID] = index
  end
  return HasFilter, FilterAndSortedCharacterDataList, UniqueID2IndexMap
end

function s_CSM_AUI_AffinityMainUI:BuildCharacterUniqueID2IndexMap()
  local CharacterUniqueID2IndexMap, bHasChanged = {}, false
  for index, characterData in pairs(self.CharacterDataList) do
    CharacterUniqueID2IndexMap[characterData.UniqueID] = index
  end
  if _SP.SPUtil.CountTableNum(self.CharacterUniqueID2IndexMap) > 0 and not _SP.SPUtil.TableIsSame(self.CharacterUniqueID2IndexMap, CharacterUniqueID2IndexMap) then
    bHasChanged = true
  end
  self.CharacterUniqueID2IndexMap = CharacterUniqueID2IndexMap
  self.CurrentAvatarIndex = CharacterUniqueID2IndexMap[self.CurrentCharacterUID] or 0
  if bHasChanged then
    self.OnCharacterIndexChanged:Broadcast()
    if self.AffinityDisplayController ~= nil then
      self.AffinityDisplayController:RefreshWindow()
    end
  end
end

function s_CSM_AUI_AffinityMainUI:GetCharacterUniqueID2IndexMap()
  return self.CharacterUniqueID2IndexMap
end

function s_CSM_AUI_AffinityMainUI:SetCharacterSortType(SortType)
  self.CharacterSortType = SortType
end

function s_CSM_AUI_AffinityMainUI:SetCharacterSortOrder(SortOrder)
  self.CharacterSortOrder = SortOrder
end

function s_CSM_AUI_AffinityMainUI:GetCharacterSortInfo()
  return self.CharacterSortType, self.CharacterSortOrder
end

function s_CSM_AUI_AffinityMainUI:RegisterOnCharacterIndexChanged(LuaObject, Callback, ...)
  return self.OnCharacterIndexChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_AUI_AffinityMainUI:UnRegisterOnCharacterIndexChanged(BindID)
  self.OnCharacterIndexChanged:UnRegister(BindID)
end

function s_CSM_AUI_AffinityMainUI:_CalcToBeClaimedRewardIndex()
  local ToBeClaimedRewardIndex = 0
  if self.CurrentAffinityCharacterDetailData then
    local Rewards = self.CurrentAffinityCharacterDetailData.Rewards or {}
    for Index, Reward in ipairs(Rewards) do
      if not Reward.CanClaim then
        ToBeClaimedRewardIndex = Index - 1
        break
      end
    end
  else
    _SP.Logger.LogWarn("s_CSM_AUI_AffinityMainUI _CalcToBeClaimedRewardIndex CurrentAffinityCharacterDetailData is nil")
  end
  return ToBeClaimedRewardIndex
end

function s_CSM_AUI_AffinityMainUI:GetLatestScrollRewardIndex()
  local LatestScrollRewardIndex = self:_CalcToBeClaimedRewardIndex()
  if LatestScrollRewardIndex <= 0 and self.CurrentAffinityCharacterDetailData then
    LatestScrollRewardIndex = self.CurrentAffinityCharacterDetailData.AffinityLevel
  end
  return LatestScrollRewardIndex
end

return s_CSM_AUI_AffinityMainUI
