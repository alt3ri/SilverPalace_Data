local s_CSM_RE_RealEstateUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RE_RealEstateUISystem:OnConstruct(waitingList)
end

function s_CSM_RE_RealEstateUISystem:OnInitialize(waitingList)
  self.C_House = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTable)
  self.C_HouseList = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseListTable)
  self.P_MapData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  self.HouseModule = self:GetOtherSubModule("House")
  self.HouseData = {}
  self.HouseListData = {}
  self.HouseEventDataList = {}
  self.PrevSelectedLandmark = {}
  self.CurrSelectedLandmark = {}
  self.PrevSelectedRealEstateItemIndex = -1
  self.CurrSelectedRealEstateItemIndex = -1
  self.CoreHouseID = 0
  self.MaxEventAmount = 0
  self.CoinType = 0
  self.CoinIconPath = ""
  self.CoinNameID = 0
  self.LandmarkIndex2WidgetName = {}
  self.CanLevelUpIDList = {}
  self.CanBuyIDList = {}
  self.CanOpeningIDList = {}
  self.ClaimIncomeHouseList = {}
  self.ClaimIncome = 0
  self.EstimateIncome = 0
  self.OpenJumpHouseID = nil
  self:BuildBaseConfig()
  self:BuildHouseData()
  self:BuildHouseListData()
  self:BuildHouseEstimateIncome()
  self:RegisterHouseEvent()
end

function s_CSM_RE_RealEstateUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_RE_RealEstateUISystem:OnActive()
end

function s_CSM_RE_RealEstateUISystem:OnClear(waitingList)
end

function s_CSM_RE_RealEstateUISystem:OnUnInitialize()
  self:UnRegisterHouseEvent()
end

function s_CSM_RE_RealEstateUISystem:OnHouseV2EventCanLevelUp(HouseIDList)
  self.CanLevelUpIDList = HouseIDList
  self:RefreshHouseEventTabList()
end

function s_CSM_RE_RealEstateUISystem:OnHouseV2EventCanOpening(HouseID)
  self.CanOpeningIDList = {}
  local HouseIDList = {}
  if HouseID then
    if type(HouseID) == "table" then
      HouseIDList = HouseID
    else
      for _, p_house in pairs(self.HouseModule.AdvSys.HouseData) do
        if p_house.State == UE.ESPHouseItemState.ToBeOpened then
          HouseIDList[#HouseIDList + 1] = p_house.HouseID
        end
      end
    end
    for _, hID in pairs(HouseIDList) do
      local P_HouseData = self:GetHouseServerData(hID)
      if P_HouseData:IsCentralHouse() and P_HouseData.State == UE.ESPHouseItemState.ToBeOpened then
        self.CanOpeningIDList[#self.CanOpeningIDList + 1] = hID
      end
    end
  end
end

function s_CSM_RE_RealEstateUISystem:OnHouseV2EventCanBuy(HouseIDList)
  self.CanBuyIDList = HouseIDList
  self:RefreshHouseEventTabList()
end

function s_CSM_RE_RealEstateUISystem:OnHouseV2LevelUp(HouseID, HouseLevel)
  _SP.Logger.LogFormat("s_CSM_RE_RealEstateUISystem>>>OnHouseV2LevelUp>>>HouseID:%d>>>HouseLevel:%d", HouseID, HouseLevel)
  self:BuildHouseEstimateIncome()
  self:RefreshMainUIByLevelUp()
  self:ReCheckHouseEventList()
  self:RefreshHouseEventTabList()
end

function s_CSM_RE_RealEstateUISystem:OnHouseV2ClaimIncome(HouseList)
  self.ClaimIncomeHouseList = HouseList
  self:BuildHouseClaimIncome(HouseList)
  self:BuildHouseEstimateIncome()
  self:RefreshMainUIByClaimIncome()
end

function s_CSM_RE_RealEstateUISystem:OnHouseV2ChangeState(HouseID, HouseState)
  self:BuildHouseEstimateIncome()
  self:RefreshMainUIByChangeState()
end

function s_CSM_RE_RealEstateUISystem:OnHouseV2CoinChanged()
  local UIController = self:GetRealStateUIController()
  UIController:PlayHouseCoinAddedAnim()
end

function s_CSM_RE_RealEstateUISystem:RefreshHouseEventTabList()
  local UIController = self:GetRealStateUIController()
  UIController:RefreshHouseEventTabList()
end

function s_CSM_RE_RealEstateUISystem:RefreshMainUIByChangeState()
  local UIController = self:GetRealStateUIController()
  UIController:RefreshUIBaseInfo()
  UIController:RefreshIncomePanel(true)
  UIController:RefreshLandmarkLevel()
  UIController:RefreshHouseEventTabList()
end

function s_CSM_RE_RealEstateUISystem:RefreshMainUIByLevelUp()
  local UIController = self:GetRealStateUIController()
  UIController:RefreshUIBaseInfo()
  _SP.Logger.LogFormat("s_CSM_RE_RealEstateUISystem>>>RefreshMainUIByLevelUp")
  UIController:RefreshUpgradePanel(true)
  UIController:RefreshIncomePanel(true)
  UIController:RefreshHouseEventTabList()
end

function s_CSM_RE_RealEstateUISystem:RefreshMainUIByClaimIncome()
  local UIController = self:GetRealStateUIController()
  UIController:RefreshUIBaseInfo()
  UIController:RefreshIncomePanel(true)
  UIController:RefreshHouseEventTabList()
end

function s_CSM_RE_RealEstateUISystem:BuildHouseEventInfo()
end

function s_CSM_RE_RealEstateUISystem:ReCheckHouseEventList()
  local P_HouseData = self:GetHouseServerData(self.CoreHouseID)
  if P_HouseData:IsAtMaxLevel() then
    self.CanLevelUpIDList = {}
  end
end

function s_CSM_RE_RealEstateUISystem:BuildBaseConfig()
  self.CoreHouseID = self.SubModuleConfig.CoreHouseID
  self.MaxEventAmount = self.SubModuleConfig.Max_Event_Amount
  self.LandmarkIndex2WidgetName = self.SubModuleConfig.Landmark_Index_To_Widget
  self.CoinType = _SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins
  local MoneyTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MoneyTable)
  if MoneyTable and MoneyTable[self.CoinType] then
    self.CoinIconPath = MoneyTable[self.CoinType].IconPath
    self.CoinNameID = MoneyTable[self.CoinType].NameID
  end
end

function s_CSM_RE_RealEstateUISystem:BuildHouseData()
  self.HouseData = {}
  for _, C_HouseData in pairs(self.C_House) do
    local HouseID = C_HouseData.ID
    local HouseInfo = {}
    HouseInfo = {
      HouseID = HouseID,
      SequenceID = C_HouseData.SequenceID,
      ShopAddressNum = C_HouseData.ShopAddressNum,
      MapID = C_HouseData.MapID,
      ShopAddress = self:GetLocalShopAddressFromIDs(C_HouseData.ShopAddress),
      ShopAddressSub = self:GetLocalShopAddressFromIDs(C_HouseData.ShopAddressSub),
      ShopAddressNote = self:GetLocalShopAddressFromIDs(C_HouseData.ShopAddressNote),
      RealEstateName = self:GetShopAddressFromIDs(C_HouseData.RealEstateName),
      OwnerName = self:GetShopAddressFromIDs(C_HouseData.OwnerName),
      BusinessName = self:GetShopAddressFromIDs(C_HouseData.BusinessName),
      WorldID = self:GetHouseWorldID(C_HouseData.MapID),
      ImagePath = C_HouseData.ImagePath
    }
    HouseInfo.FullShopAddress = self:GetLocalShopFullAddress(C_HouseData)
    HouseInfo.FullShopAddressSub = self:GetLocalShopFullAddress(C_HouseData, true)
    self.HouseData[HouseID] = HouseInfo
  end
end

function s_CSM_RE_RealEstateUISystem:BuildHouseListData()
  if _SP.SPUtil.CountTableNum(self.HouseData) > 0 then
    self.HouseListData[self.SubModuleConfig.CoreHouseID] = {}
    for _, C_HouseListData in pairs(self.C_HouseList) do
      local SubHouseListID, SurroundIDList = C_HouseListData.ID, C_HouseListData.SurroundID
      local SurroundDataList = {}
      for _, SurroundID in pairs(SurroundIDList) do
        SurroundDataList[#SurroundDataList + 1] = self:GetHouseData(SurroundID)
      end
      self.HouseListData[self.SubModuleConfig.CoreHouseID][SubHouseListID] = SurroundDataList
    end
  end
end

function s_CSM_RE_RealEstateUISystem:BuildHouseClaimIncome(HouseIDList)
  self.ClaimIncome = 0
  for _, C_HouseData in pairs(self.C_House) do
    local P_HouseData = self:GetHouseServerData(C_HouseData.ID)
    self.ClaimIncome = self.ClaimIncome + P_HouseData.InCome
  end
end

function s_CSM_RE_RealEstateUISystem:BuildHouseEstimateIncome()
  self.EstimateIncome = 0
  for _, C_HouseData in pairs(self.C_House) do
    local P_HouseData = self:GetHouseServerData(C_HouseData.ID)
    if _SP.SPUtil.CountTableNum(P_HouseData) > 0 and P_HouseData:IsOpening() then
      self.EstimateIncome = self.EstimateIncome + P_HouseData.EstimateIncome
    end
  end
end

function s_CSM_RE_RealEstateUISystem:ParseActiveParams(Params)
  if Params.ActiveParams.Normal and _SP.SPUtil.CountTableNum(Params.ActiveParams.Normal) > 0 then
    local ParamTable = Params.ActiveParams.Normal
    self.OpenJumpHouseID = ParamTable.OpenJumpHouseID
  end
end

function s_CSM_RE_RealEstateUISystem:HasHouseBought(HouseID)
  local HouseState = self:GetHouseServerState(HouseID)
  local P_HouseData = self:GetHouseServerData(HouseID)
  if _SP.SPUtil.CountTableNum(P_HouseData) > 0 then
    if P_HouseData:IsCentralHouse() then
      return HouseState == UE.ESPHouseItemState.ToBeOpened or HouseState == UE.ESPHouseItemState.Opening
    else
      return HouseState == UE.ESPHouseItemState.Opening
    end
  else
    return false
  end
end

function s_CSM_RE_RealEstateUISystem:RegisterHouseEvent()
  local HouseEvent = self.HouseModule.SubModuleConfig.HouseEvent
  self.OnHouseV2EventCanLevelUpHandle = self.HouseModule:RegisterHouseV2EventNTF(HouseEvent.CanLevelUp, self, self.OnHouseV2EventCanLevelUp)
  self.OnHouseV2EventCanOpeningHandle = self.HouseModule:RegisterHouseV2EventNTF(HouseEvent.CanOpening, self, self.OnHouseV2EventCanOpening)
  self.OnHouseV2EventCanBuyHandle = self.HouseModule:RegisterHouseV2EventNTF(HouseEvent.CanBuy, self, self.OnHouseV2EventCanBuy)
  self.OnHouseV2LevelUpHandle = self.HouseModule:RegisterHouseV2LevelUpDelegate(self, self.OnHouseV2LevelUp)
  self.OnHouseV2ChangeStateHandle = self.HouseModule:RegisterHouseV2ChangeStateDelegate(self, self.OnHouseV2ChangeState)
  self.OnHouseV2ClaimIncomeHandle = self.HouseModule:RegisterHouseV2ClaimIncomeDelegate(self, self.OnHouseV2ClaimIncome)
  self.OnHouseV2CoinChangedHandle = self.HouseModule:RegisterHouseV2CoinChangedDelegate(self, self.OnHouseV2CoinChanged)
end

function s_CSM_RE_RealEstateUISystem:UnRegisterHouseEvent()
  local HouseEvent = self.HouseModule.SubModuleConfig.HouseEvent
  if self.OnHouseV2EventCanBuyHandle ~= nil and 0 ~= self.OnHouseV2EventCanBuyHandle then
    self.HouseModule:UnRegisterHouseV2EventNTF(HouseEvent.CanBuy, self.OnHouseV2EventCanBuyHandle)
    self.OnHouseV2EventCanBuyHandle = nil
  end
  if nil ~= self.OnHouseV2EventCanOpeningHandle and 0 ~= self.OnHouseV2EventCanOpeningHandle then
    self.HouseModule:UnRegisterHouseV2EventNTF(HouseEvent.CanOpening, self.OnHouseV2EventCanOpeningHandle)
    self.OnHouseV2EventCanOpeningHandle = nil
  end
  if nil ~= self.OnHouseV2EventCanLevelUpHandle and 0 ~= self.OnHouseV2EventCanLevelUpHandle then
    self.HouseModule:UnRegisterHouseV2EventNTF(HouseEvent.CanLevelUp, self.OnHouseV2EventCanLevelUpHandle)
    self.OnHouseV2EventCanLevelUpHandle = nil
  end
  if nil ~= self.OnHouseV2LevelUpHandle then
    self.HouseModule:UnRegisterHouseV2LevelUpDelegate(self.OnHouseV2LevelUpHandle)
    self.OnHouseV2LevelUpHandle = nil
  end
  if nil ~= self.OnHouseV2ChangeStateHandle then
    self.HouseModule:UnRegisterHouseV2ChangeStateDelegate(self.OnHouseV2ChangeStateHandle)
    self.OnHouseV2ChangeStateHandle = nil
  end
  if nil ~= self.OnHouseV2ClaimIncomeHandle then
    self.HouseModule:UnRegisterHouseV2ClaimIncomeDelegate(self.OnHouseV2ClaimIncomeHandle)
    self.OnHouseV2ClaimIncomeHandle = nil
  end
  if nil ~= self.OnHouseV2CoinChangedHandle then
    self.HouseModule:UnRegisterHouseV2CoinChangedDelegate(self.OnHouseV2CoinChangedHandle)
    self.OnHouseV2CoinChangedHandle = nil
  end
end

function s_CSM_RE_RealEstateUISystem:GetBaseConfig()
  return self.CoreHouseID, self.MaxEventAmount, self.LandmarkIndex2WidgetName, self.CoinType, self.CoinIconPath, self.CoinNameID
end

function s_CSM_RE_RealEstateUISystem:GetOpenJumpHouseID()
  local LandmarkName
  if self.OpenJumpHouseID then
    local HouseData = self:GetHouseServerData(self.OpenJumpHouseID)
    if _SP.SPUtil.CountTableNum(HouseData) > 0 then
      if HouseData:IsCentralHouse() then
        LandmarkName = "CoreLandmark"
      else
        local SurroundHouseListID = self:GetSurroundHouseListIDByHouseID(self.OpenJumpHouseID)
        if SurroundHouseListID then
          LandmarkName = string.format("Landmark%d", SurroundHouseListID)
        end
      end
    end
  end
  return self.OpenJumpHouseID, LandmarkName
end

function s_CSM_RE_RealEstateUISystem:GetRealStateUIController()
  return self.ViewModel:GetWidgetLuaObject("UMG_RealEstate_Main")
end

function s_CSM_RE_RealEstateUISystem:GetHouseEventDataList()
  return {
    self.CanLevelUpIDList,
    self.CanOpeningIDList,
    self.CanBuyIDList
  }
end

function s_CSM_RE_RealEstateUISystem:GetHouseEventIndex2OrderMap()
  local HouseEventDataList, Index2OrderMap = self:GetHouseEventDataList(), {}
  for Index, HouseEventData in ipairs(HouseEventDataList) do
    if _SP.SPUtil.CountTableNum(HouseEventData) > 0 then
      Index2OrderMap[#Index2OrderMap + 1] = Index
    end
  end
  return Index2OrderMap
end

function s_CSM_RE_RealEstateUISystem:GetHouseClaimIncome()
  return self.ClaimIncomeHouseList, self.ClaimIncome
end

function s_CSM_RE_RealEstateUISystem:GetHouseEstimateIncome()
  return self.EstimateIncome
end

function s_CSM_RE_RealEstateUISystem:GetHouseEventEnum()
  return self.HouseModule.SubModuleConfig.HouseEvent
end

function s_CSM_RE_RealEstateUISystem:GetCoreHouseID()
  return self.CoreHouseID
end

function s_CSM_RE_RealEstateUISystem:GetMaxEventAmount()
  return self.MaxEventAmount
end

function s_CSM_RE_RealEstateUISystem:GetLandmark2WidgetMap()
  return self.LandmarkIndex2WidgetName
end

function s_CSM_RE_RealEstateUISystem:GetHouseCoinInfo()
  return self.CoinType, self.CoinIconPath, self.CoinNameID
end

function s_CSM_RE_RealEstateUISystem:GetHouseData(HouseID)
  if nil ~= HouseID then
    return self.HouseData[HouseID]
  end
  return self.HouseData
end

function s_CSM_RE_RealEstateUISystem:GetHouseServerData(HouseID, Full)
  return self.HouseModule:GetHouseV2Data(HouseID) or {}
end

function s_CSM_RE_RealEstateUISystem:GetHouseServerState(HouseID)
  return self.HouseModule:GetHouseV2State(HouseID)
end

function s_CSM_RE_RealEstateUISystem:GetHouseCoin()
  return self.HouseModule:GetHouseV2Money()
end

function s_CSM_RE_RealEstateUISystem:GetHouseListData(CoreHouseID, SubHouseListID)
  local HouseListData = self.HouseListData[CoreHouseID] or {}
  if nil ~= SubHouseListID then
    return self:GetSortedHouseListData(HouseListData[SubHouseListID]) or {}
  end
  return HouseListData
end

function s_CSM_RE_RealEstateUISystem:GetHouseListTitle(CoreHouseID, SubHouseListID)
  local TitleID = 0
  for _, C_HouseListData in pairs(self.C_HouseList) do
    if C_HouseListData.CentralID == CoreHouseID and C_HouseListData.ID == SubHouseListID then
      TitleID = C_HouseListData.Title
      break
    end
  end
  return TitleID
end

function s_CSM_RE_RealEstateUISystem:GetPurchasedSurroundHouseAmount(CoreHouseID, SubHouseListID)
  local HouseListData = self:GetHouseListData(CoreHouseID, SubHouseListID)
  local PurchasedAmount = 0
  for _, HouseData in pairs(HouseListData) do
    local HouseState = self:GetHouseServerState(HouseData.HouseID)
    if HouseState == UE.ESPHouseItemState.Opening then
      PurchasedAmount = PurchasedAmount + 1
    end
  end
  return PurchasedAmount
end

function s_CSM_RE_RealEstateUISystem:GetCurrHouseListData(CoreHouseID)
  local SubHouseListID = 0
  for k, v in pairs(self.CurrSelectedLandmark) do
    if true == v then
      for i, j in pairs(self.LandmarkIndex2WidgetName) do
        if j == k then
          SubHouseListID = i
        end
      end
    end
  end
  return self:GetHouseListData(CoreHouseID, SubHouseListID)
end

function s_CSM_RE_RealEstateUISystem:GetSurroundHouseListIDByHouseID(HouseID)
  local P_HouseData = self:GetHouseServerData(HouseID)
  if not P_HouseData:IsCentralHouse() then
    for _, C_HouseListData in pairs(self.C_HouseList) do
      local SurroundIDList = C_HouseListData.SurroundID
      if _SP.SPUtil.TableContains(SurroundIDList, HouseID) then
        return C_HouseListData.ID
      end
    end
  end
  return nil
end

function s_CSM_RE_RealEstateUISystem:GetShopAddressFromIDs(TextID)
  local ShopAddress = ""
  if nil ~= TextID then
    if type(TextID) ~= "table" then
      ShopAddress = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(TextID))
    else
      local ShopAddressList = {}
      for index = 1, #TextID do
        ShopAddressList[#ShopAddressList + 1] = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(TextID[index]))
      end
      ShopAddress = table.concat(ShopAddressList)
    end
  end
  return ShopAddress
end

function s_CSM_RE_RealEstateUISystem:GetLocalShopAddressFromIDs(TextID)
  local ShopAddress = ""
  if nil ~= TextID then
    if type(TextID) ~= "table" then
      ShopAddress = _SP.RichTextUtil.TryRichTextConversation(string.format("<Address %s></Address>", TextID))
    else
      ShopAddress = _SP.RichTextUtil.TryRichTextConversation(string.format("<Address %s></Address>", table.concat(TextID, "|")))
    end
  end
  return ShopAddress
end

function s_CSM_RE_RealEstateUISystem:GetLocalShopFullAddress(HouseInfo, bIsSub)
  local ShopAddressList, ShopFullAddress = {}, ""
  local ShopAddress = bIsSub and HouseInfo.ShopAddressSub or HouseInfo.ShopAddress
  if ShopAddress then
    if type(ShopAddress) == "table" then
      ShopAddressList = _SP.SPUtil.clone(ShopAddress)
    else
      ShopAddressList[#ShopAddressList + 1] = ShopAddress
    end
    local ShopAddressSuffixList = {}
    local ShopAddressNum, ShopAddressNote = HouseInfo.ShopAddressNum, HouseInfo.ShopAddressNote
    if ShopAddressNum then
      table.insert(ShopAddressSuffixList, "{" .. ShopAddressNum .. "}")
    end
    if ShopAddressNote then
      table.insert(ShopAddressSuffixList, ShopAddressNote)
    end
    table.insert(ShopAddressList, table.concat(ShopAddressSuffixList))
    local ShopAddressListText = string.format("<Address %s></Address>", table.concat(ShopAddressList, "|"))
    ShopFullAddress = _SP.RichTextUtil.TryRichTextConversation(ShopAddressListText)
    _SP.Logger.LogFormat("s_CSM_RE_RealEstateUISystem>>>GetLocalShopFullAddress>>>ShopAddressSuffixList:%s>>>ShopFullAddress:%s>>>bIsSub:%s", ShopAddressSuffixList, ShopFullAddress, bIsSub)
  end
  return ShopFullAddress
end

function s_CSM_RE_RealEstateUISystem:GetHouseWorldID(MapID)
  local WorldID = 100
  if self.P_MapData ~= nil then
    local MapData = self.P_MapData[MapID]
    WorldID = MapData and MapData.WorldID
  end
  return WorldID
end

function s_CSM_RE_RealEstateUISystem:GetFormattedPrice(value)
  local left, mid, right = tostring(value):match("^([^%d]*)(%d+)(.-)$")
  if not mid then
    return tostring(value)
  end
  mid = mid:reverse():gsub("(%d%d%d)", "%1,"):reverse()
  mid = mid:gsub("^,", "")
  return left .. mid .. right
end

function s_CSM_RE_RealEstateUISystem:GetNextRefreshCountdown()
  local NextRefreshCountdown = ""
  if _SP.GameTimeClockSystem:IsServerTimeValid() then
    local CurrentTime = math.floor(_SP.GameTimeClockSystem:GetGameServerTimeInSeconds())
    local NextDayRefreshTime = _SP.GameTimeClockSystem:GetDayRefreshTimestamp()
    local CountdownSeconds = NextDayRefreshTime - CurrentTime
    NextRefreshCountdown = self:CalFormattedTime(CountdownSeconds)
  end
  return NextRefreshCountdown
end

function s_CSM_RE_RealEstateUISystem:CalFormattedTime(TimeStamp)
  local Days = math.floor(TimeStamp / 86400)
  local RemainingSeconds = TimeStamp % 86400
  local Hours = math.floor(RemainingSeconds / 3600)
  RemainingSeconds = RemainingSeconds % 3600
  local Minutes = math.floor(RemainingSeconds / 60)
  local Seconds = RemainingSeconds % 60
  local TimeUnit = {
    string.format("%02d", Days),
    "\229\164\169",
    string.format("%02d", Hours),
    "\229\176\143\230\151\182",
    string.format("%02d", Minutes),
    "\229\136\134",
    string.format("%02d", Seconds),
    "\231\167\146"
  }
  TimeUnit[2] = _SP.MultiLanguageManager:GetLanguageTransData(1000100016)
  TimeUnit[4] = _SP.MultiLanguageManager:GetLanguageTransData(1000100017)
  TimeUnit[6] = _SP.MultiLanguageManager:GetLanguageTransData(1000100018)
  TimeUnit[8] = _SP.MultiLanguageManager:GetLanguageTransData(1000100019)
  local FormattedTimeStr = ""
  if Days > 0 then
    FormattedTimeStr = table.concat(self:SliceSequence(TimeUnit, 1, 4))
  elseif Hours > 0 then
    FormattedTimeStr = table.concat(self:SliceSequence(TimeUnit, 3, 6))
  elseif Minutes > 0 then
    FormattedTimeStr = table.concat(self:SliceSequence(TimeUnit, 5, 8))
  elseif Seconds > 0 then
    FormattedTimeStr = table.concat(self:SliceSequence(TimeUnit, 7, 8))
  end
  return FormattedTimeStr
end

function s_CSM_RE_RealEstateUISystem:SliceSequence(sequence, start, finish)
  local result = {}
  for i = start or 1, finish or #sequence do
    result[#result + 1] = sequence[i]
  end
  return result
end

function s_CSM_RE_RealEstateUISystem:GetSortedHouseListData(HouseList)
  HouseList = HouseList or {}
  table.sort(HouseList, function(HouseData_1, HouseData_2)
    local P_HouseData_1 = self:GetHouseServerData(HouseData_1.HouseID)
    local P_HouseData_2 = self:GetHouseServerData(HouseData_2.HouseID)
    local Priority_1 = self:GetHouseSortPriority(P_HouseData_1)
    local Priority_2 = self:GetHouseSortPriority(P_HouseData_2)
    if Priority_1 ~= Priority_2 then
      return Priority_1 < Priority_2
    else
      return HouseData_1.HouseID < HouseData_2.HouseID
    end
  end)
  return HouseList
end

function s_CSM_RE_RealEstateUISystem:GetHouseSortPriority(P_HouseData)
  if P_HouseData.State == UE.ESPHouseItemState.ToBePurchased then
    if self.HouseModule:IsSatisfyHouseBuyPrice(P_HouseData.HouseID) then
      return 1
    else
      return 3
    end
  end
  if P_HouseData.State == UE.ESPHouseItemState.ToBeOpened or P_HouseData.State == UE.ESPHouseItemState.Opening then
    return 2
  end
  return 3
end

function s_CSM_RE_RealEstateUISystem:SetLandmarkSelectedState(MarkName, State)
  self.PrevSelectedLandmark = self.CurrSelectedLandmark
  self.CurrSelectedLandmark = {
    [MarkName] = State
  }
end

function s_CSM_RE_RealEstateUISystem:GetLandmarkSelectedState()
  return self.PrevSelectedLandmark, self.CurrSelectedLandmark
end

function s_CSM_RE_RealEstateUISystem:ClearLandmarkSelectedState()
  self.CurrSelectedLandmark = {}
end

function s_CSM_RE_RealEstateUISystem:SetRealEstateItemSelectedState(PrevIndex, CurrIndex)
  self.PrevSelectedRealEstateItemIndex = PrevIndex
  self.CurrSelectedRealEstateItemIndex = CurrIndex
end

function s_CSM_RE_RealEstateUISystem:GetRealEstateItemSelectedState()
  return self.PrevSelectedRealEstateItemIndex, self.CurrSelectedRealEstateItemIndex
end

function s_CSM_RE_RealEstateUISystem:ClearRealEstateItemSelectedState()
  self.PrevSelectedRealEstateItemIndex = -1
  self.CurrSelectedRealEstateItemIndex = -1
end

return s_CSM_RE_RealEstateUISystem
