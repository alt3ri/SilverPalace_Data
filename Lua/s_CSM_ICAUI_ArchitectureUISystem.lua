local s_CSM_ICAUI_ArchitectureUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_ICAUI_ArchitectureUISystem:OnConstruct(waitingList)
end

function s_CSM_ICAUI_ArchitectureUISystem:OnInitialize(waitingList)
  self.HouseModule = self:GetOtherSubModule("House")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.C_House = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTable)
  self.P_MapData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  self.HouseInfoList = {}
  self:BuildHouseInfoList()
  self.PrevTabIndex = -1
  self.CurrTabIndex = -1
  self.PrevHouseItemIndex = -1
  self.CurrHouseItemIndex = -1
  self.PrevHouseID = -1
  self.CurrHouseID = -1
  self.CurrDispatchCharIconIndex = -1
  self.IntelHouseInfoList = {}
  self.EIntelHouseState = self.SubModuleConfig.EIntelHouseState
  self.ETabType = self.SubModuleConfig.ETabType
  self.ReceivedIntelIncomeData = nil
  self.RightPanelWidgetList = self.SubModuleConfig.RightPanelWidgetList
  self.EntryList = {}
  self.OnHouseListClicked = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnReturnBtnClicked = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SwitcherParams = {}
  self.BackupSwitcherParams = {}
  self.OnIntelIncomeChangedDelegate = self.HouseModule:RegisterIntelIncomeChangedDelegate(self, self.OnIntelIncomeChanged)
  self.OnHouseV2ChangeStateDelegate = self.HouseModule:RegisterHouseV2ChangeStateDelegate(self, self.OnHouseV2ChangeState)
  self.OnDispatchChangedDelegate = self.HouseModule:RegisterOnDispatchChanged(self, self._OnDispatchChanged)
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
end

function s_CSM_ICAUI_ArchitectureUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_ICAUI_ArchitectureUISystem:OnActive()
end

function s_CSM_ICAUI_ArchitectureUISystem:OnClear(waitingList)
end

function s_CSM_ICAUI_ArchitectureUISystem:OnUnInitialize()
  self:UnRegisterDelegates()
end

function s_CSM_ICAUI_ArchitectureUISystem:OnIntelIncomeChanged(msg)
  self.ReceivedIntelIncomeData = msg
  if msg then
    self.ViewModel:OpenWidget("UMG_Intelligence_Center_Construction_Revenue")
  end
end

function s_CSM_ICAUI_ArchitectureUISystem:OnHouseV2ChangeState(HouseID, HouseState)
  local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
  if HouseV2Data and HouseV2Data:IsIntelHouse() then
    self:BuildIntelHouseList()
  end
end

function s_CSM_ICAUI_ArchitectureUISystem:InitSubPageList(MainWidgetName)
  local MainWidget_Lua = self.ViewModel:GetWidgetLuaObject(MainWidgetName or "")
  if not MainWidget_Lua then
    return
  end
  local LeftPanel = MainWidget_Lua.WidgetBP.Left_Panel
  local RightPanel = MainWidget_Lua.WidgetBP.Right_Panel
  local EPageLocType = self.SubModuleConfig.SubPageLocType
  local SubPageList = self.SubModuleConfig.SubPageList
  for _, PageInfo in pairs(SubPageList) do
    local PageWidget_Lua = self.ViewModel:GetWidgetLuaObject(PageInfo.WidgetName)
    if PageWidget_Lua then
      local TargetPanel = PageInfo.LocType == EPageLocType.Left and LeftPanel or RightPanel
      TargetPanel = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(TargetPanel)
      _SP.UIUtil.AddChildToPanel(TargetPanel.Parent, MainWidget_Lua.WidgetBP, MainWidget_Lua.ControllerID, PageWidget_Lua.WidgetBP, PageWidget_Lua.ControllerID, true)
    end
  end
end

function s_CSM_ICAUI_ArchitectureUISystem:UnRegisterDelegates()
  if self.OnHouseListClicked then
    self.OnHouseListClicked:RemoveAll()
    self.OnHouseListClicked = nil
  end
  if self.OnIntelIncomeChangedDelegate then
    self.HouseModule:UnRegisterIntelIncomeChangedDelegate(self.OnIntelIncomeChangedDelegate)
    self.OnIntelIncomeChangedDelegate = nil
  end
  if self.OnHouseV2ChangeStateDelegate then
    self.HouseModule:UnRegisterHouseV2ChangeStateDelegate(self.OnHouseV2ChangeStateDelegate)
    self.OnHouseV2ChangeStateDelegate = nil
  end
  if self.OnDispatchChangedDelegate then
    self.HouseModule:UnRegisterOnDispatchChanged(self.OnDispatchChangedDelegate)
    self.OnDispatchChangedDelegate = nil
  end
end

function s_CSM_ICAUI_ArchitectureUISystem:_OnDispatchChanged(InfoList)
  self:BuildIntelHouseList()
  local ListWidget = self.ViewModel:GetWidgetLuaObject("UMG_Intelligence_Center_Architecture_List")
  if ListWidget and ListWidget.bIsShow then
    ListWidget:RefreshIncome()
    ListWidget:RefreshHouseList()
  end
end

function s_CSM_ICAUI_ArchitectureUISystem:RegisterOnHouseItemClicked(LuaObject, Callback)
  if self.OnHouseListClicked then
    return self.OnHouseListClicked:Register(LuaObject, Callback)
  end
end

function s_CSM_ICAUI_ArchitectureUISystem:UnRegisterOnHouseItemClicked(BindID)
  if self.OnHouseListClicked then
    self.OnHouseListClicked:UnRegister(BindID)
  end
end

function s_CSM_ICAUI_ArchitectureUISystem:RegisterOnReturnBtnClicked(LuaObject, Callback)
  if self.OnReturnBtnClicked then
    return self.OnReturnBtnClicked:Register(LuaObject, Callback)
  end
end

function s_CSM_ICAUI_ArchitectureUISystem:UnRegisterOnReturnBtnClicked(BindID)
  if self.OnReturnBtnClicked then
    self.OnReturnBtnClicked:UnRegister(BindID)
  end
end

function s_CSM_ICAUI_ArchitectureUISystem:GetReceivedIntelIncomeData()
  return self.ReceivedIntelIncomeData
end

function s_CSM_ICAUI_ArchitectureUISystem:SwitchRightPanel()
  local PrevWidgetName, CurrWidgetName = self.RightPanelWidgetList[self.PrevTabIndex], self.RightPanelWidgetList[self.CurrTabIndex]
  local IntelHouseList = self:GetIntelHouseList()
  if CurrWidgetName and self.CurrTabIndex ~= self.EIntelHouseState.Obtained then
    local NotObtainedCount = _SP.SPUtil.CountTableNum(IntelHouseList[self.EIntelHouseState.NotObtained])
    if NotObtainedCount > 0 then
      self.ViewModel:OpenWidget(CurrWidgetName)
    end
  end
  if PrevWidgetName and PrevWidgetName ~= CurrWidgetName then
    self.ViewModel:CloseWidget(PrevWidgetName)
  end
end

function s_CSM_ICAUI_ArchitectureUISystem:SetCurrTabIndex(TabIndex)
  self.PrevTabIndex = self.CurrTabIndex
  self.CurrTabIndex = TabIndex
end

function s_CSM_ICAUI_ArchitectureUISystem:GetCurrTabIndex()
  return self.PrevTabIndex, self.CurrTabIndex
end

function s_CSM_ICAUI_ArchitectureUISystem:SetCurrHouseItemIndex(ItemIndex)
  self.PrevHouseItemIndex = self.CurrHouseItemIndex
  self.CurrHouseItemIndex = ItemIndex
  self:_CalcCurrHouseID(ItemIndex)
end

function s_CSM_ICAUI_ArchitectureUISystem:GetCurrHouseItemIndex()
  return self.PrevHouseItemIndex, self.CurrHouseItemIndex
end

function s_CSM_ICAUI_ArchitectureUISystem:GetHouseItemIndexByHouseID(HouseID)
  local HouseItemIndex
  local EntryList = self:_GetEntryList()
  for Index, _ in pairs(EntryList) do
    local HouseItemInfo = self:GetSpecifiedHouseItemInfo(Index)
    if HouseItemInfo and HouseItemInfo.HouseID == HouseID then
      HouseItemIndex = Index
      break
    end
  end
  return HouseItemIndex
end

function s_CSM_ICAUI_ArchitectureUISystem:SetCurrHouseID(HouseID)
  self.PrevHouseID = self.CurrHouseID
  self.CurrHouseID = HouseID
end

function s_CSM_ICAUI_ArchitectureUISystem:_CalcCurrHouseID(ItemIndex)
  self.PrevHouseID = self.CurrHouseID
  local EntryList = self:_GetEntryList()
  for Index, EntryNo in pairs(EntryList) do
    if Index == ItemIndex and 1 == EntryNo then
      local HouseItemInfo = self:GetSpecifiedHouseItemInfo(ItemIndex)
      if HouseItemInfo and HouseItemInfo.HouseID then
        self.CurrHouseID = HouseItemInfo.HouseID
        break
      end
    end
  end
end

function s_CSM_ICAUI_ArchitectureUISystem:GetCurrHouseID()
  return self.PrevHouseID, self.CurrHouseID
end

function s_CSM_ICAUI_ArchitectureUISystem:GetPrevHouseItemInfo()
  return self:GetSpecifiedHouseItemInfo(self.PrevHouseItemIndex)
end

function s_CSM_ICAUI_ArchitectureUISystem:GetCurrHouseItemInfo()
  return self:GetSpecifiedHouseItemInfo(self.CurrHouseItemIndex)
end

function s_CSM_ICAUI_ArchitectureUISystem:SetCurrDispatchCharIconIndex(IconIndex)
  self.CurrDispatchCharIconIndex = IconIndex
end

function s_CSM_ICAUI_ArchitectureUISystem:GetCurrDispatchCharIconIndex()
  return self.CurrDispatchCharIconIndex
end

function s_CSM_ICAUI_ArchitectureUISystem:SetSwitcherParams(SwitcherParams)
  self.SwitcherParams = SwitcherParams
  self.BackupSwitcherParams = _SP.SPUtil.clone(SwitcherParams)
end

function s_CSM_ICAUI_ArchitectureUISystem:GetSwitcherParams()
  return self.SwitcherParams
end

function s_CSM_ICAUI_ArchitectureUISystem:GetCharacterBaseInfo(CharacterInstID)
  local CharacterBaseInfo
  if CharacterInstID and self.PlayerDetailDataModule then
    local CharacterData = self.PlayerDetailDataModule:GetCharacterData(CharacterInstID, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server)
    if CharacterData then
      local CharacterClientTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterData.character_id)
      CharacterBaseInfo = _SP.SPUtil.clone(CharacterClientTable)
      CharacterBaseInfo.ID = CharacterData.character_id
      CharacterBaseInfo.HeadIcon = CharacterData:GetHeadIcon()
      CharacterBaseInfo.CardIcon = CharacterData:GetCardIcon()
      CharacterBaseInfo.TeamHeadIcon = CharacterData:GetTeamHeadIcon()
      CharacterBaseInfo.CardLargeIcon = CharacterData:GetCardLargeIcon()
    end
  end
  return CharacterBaseInfo
end

function s_CSM_ICAUI_ArchitectureUISystem:GetCurrDispatchCharacterBaseInfo(DispatchCharIconIndex)
  return self:GetSpecifiedDispatchCharacterBaseInfo(self.CurrHouseItemIndex, DispatchCharIconIndex)
end

function s_CSM_ICAUI_ArchitectureUISystem:GetSpecifiedDispatchCharacterBaseInfo(HouseItemIndex, DispatchCharIconIndex)
  local CharacterBaseInfo
  local HouseInfo = self:GetSpecifiedHouseItemInfo(HouseItemIndex) or {}
  local DispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseInfo.HouseID or 0)
  local DispatchedCharacterList = DispatchInfo.DispatchedCharacterList or {}
  local CharacterInstID = DispatchedCharacterList[DispatchCharIconIndex]
  CharacterBaseInfo = self:GetCharacterBaseInfo(CharacterInstID)
  return CharacterBaseInfo
end

function s_CSM_ICAUI_ArchitectureUISystem:GetSpecifiedHouseItemInfo(HouseItemIndex)
  local IntelHouseInfoList = self:GetIntelHouseInfoList() or {}
  local HouseItemInfo = IntelHouseInfoList[HouseItemIndex]
  return HouseItemInfo
end

function s_CSM_ICAUI_ArchitectureUISystem:BuildIntelHouseList()
  local ObtainedHouseList, NotObtainedHouseList = self:_CalcIntelHouseList()
  local IntelHouseGroupList = {
    [self.EIntelHouseState.Obtained] = ObtainedHouseList,
    [self.EIntelHouseState.NotObtained] = NotObtainedHouseList
  }
  local IntelHouseInfoList = {}
  for GroupIndex, GroupList in ipairs(IntelHouseGroupList) do
    local GroupListCount = _SP.SPUtil.CountTableNum(GroupList)
    if GroupListCount > 0 then
      local TabItemData = {
        HouseGroup = GroupIndex,
        TabType = self.ETabType.Title,
        TabNameID = self.SubModuleConfig.EIntelHouseStateTabName[GroupIndex] or 0,
        GroupListCount = GroupListCount
      }
      table.insert(IntelHouseInfoList, TabItemData)
      for Index, HouseInfo in ipairs(GroupList) do
        HouseInfo.HouseGroup = GroupIndex
        HouseInfo.TabType = self.ETabType.Item
        table.insert(IntelHouseInfoList, HouseInfo)
      end
    end
  end
  self.IntelHouseInfoList = IntelHouseInfoList
end

function s_CSM_ICAUI_ArchitectureUISystem:GetIntelHouseList()
  local ObtainedHouseList, NotObtainedHouseList = self:_CalcIntelHouseList()
  return {
    [self.EIntelHouseState.Obtained] = ObtainedHouseList,
    [self.EIntelHouseState.NotObtained] = NotObtainedHouseList
  }
end

function s_CSM_ICAUI_ArchitectureUISystem:_CalcIntelHouseList()
  local ObtainedHouseList, NotObtainedHouseList = {}, {}
  local IntelHouseTypeSet = self.HouseModule.SubModuleConfig.IntelHouseTypeSet
  for _, HouseInfo in pairs(self.HouseInfoList) do
    if IntelHouseTypeSet[HouseInfo.HouseType] == true then
      if self.HouseModule:IsOwnedHouse(HouseInfo.HouseID) then
        table.insert(ObtainedHouseList, HouseInfo)
      else
        table.insert(NotObtainedHouseList, HouseInfo)
      end
    end
  end
  table.sort(ObtainedHouseList, function(a, b)
    return a.HouseID < b.HouseID
  end)
  table.sort(NotObtainedHouseList, function(a, b)
    return a.HouseID < b.HouseID
  end)
  return _SP.SPUtil.clone(ObtainedHouseList), _SP.SPUtil.clone(NotObtainedHouseList)
end

function s_CSM_ICAUI_ArchitectureUISystem:GetIntelHouseInfoList()
  return self.IntelHouseInfoList
end

function s_CSM_ICAUI_ArchitectureUISystem:GetEntryList()
  local EntryList = self:_GetEntryList()
  local bIsSame = _SP.SPUtil.TableIsSame(EntryList, self.EntryList)
  self.EntryList = EntryList
  return self.EntryList, bIsSame
end

function s_CSM_ICAUI_ArchitectureUISystem:_GetEntryList()
  local EntryList = {}
  for Index, HouseInfo in ipairs(self.IntelHouseInfoList) do
    if HouseInfo.TabType == self.SubModuleConfig.ETabType.Title then
      table.insert(EntryList, 0)
    elseif HouseInfo.TabType == self.SubModuleConfig.ETabType.Item then
      table.insert(EntryList, 1)
    end
  end
  return EntryList
end

function s_CSM_ICAUI_ArchitectureUISystem:GetCurrTotalPerTimeUnitIntelOutput()
  return self.IntelCenterModule:GetCurrTotalPerTimeUnitIntelOutput()
end

function s_CSM_ICAUI_ArchitectureUISystem:BuildHouseInfoList()
  local C_House = self.C_House or {}
  local HouseInfoList = {}
  for _, C_HouseData in pairs(C_House) do
    local HouseID = C_HouseData.ID
    local HouseInfo = {
      HouseID = HouseID,
      SequenceID = C_HouseData.SequenceID,
      ShopAddressNum = C_HouseData.ShopAddressNum,
      MapID = C_HouseData.MapID,
      ShopAddress = self:GetLocalShopAddressFromIDs(C_HouseData.ShopAddress),
      ShopAddressSub = self:GetLocalShopAddressFromIDs(C_HouseData.ShopAddressSub),
      ShopAddressNote = self:GetLocalShopAddressFromIDs(C_HouseData.ShopAddressNote),
      BusinessName = self:GetShopAddressFromIDs(C_HouseData.BusinessName),
      WorldID = self:GetHouseWorldID(C_HouseData.MapID),
      ImagePath = C_HouseData.ImagePath,
      FullShopAddress = self:GetLocalShopFullAddress(C_HouseData),
      FullShopAddressSub = self:GetLocalShopFullAddress(C_HouseData, true),
      IntelDes = C_HouseData.IntelDes
    }
    local P_HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
    if P_HouseData then
      HouseInfo.Attribute = P_HouseData.Attribute
      HouseInfo.AttrRequired = P_HouseData.AttrRequired
      HouseInfo.LevelGroup = P_HouseData.LevelGroup
      HouseInfo.HouseType = P_HouseData.HouseType
      HouseInfo.SlotNum = self:_GetSlotNum(P_HouseData)
    end
    HouseInfoList[HouseID] = HouseInfo
  end
  self.HouseInfoList = HouseInfoList
end

function s_CSM_ICAUI_ArchitectureUISystem:GetHouseInfoList()
  return self.HouseInfoList
end

function s_CSM_ICAUI_ArchitectureUISystem:GetHouseInfoByID(HouseID)
  return self.HouseInfoList[HouseID]
end

function s_CSM_ICAUI_ArchitectureUISystem:_GetSlotNum(HouseData)
  local Pattern = "^Slot%d+CountLevel$"
  local SlotNum = 0
  for Key, Value in pairs(HouseData) do
    if type(Key) == "string" and string.match(Key, Pattern) and Value > 0 then
      SlotNum = SlotNum + 1
    end
  end
  return SlotNum
end

function s_CSM_ICAUI_ArchitectureUISystem:GetUnlockedSlotNum(HouseID, SlotNum)
  local UnlockedSlotNum = 0
  if not SlotNum then
    local P_HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID) or {}
    SlotNum = self:_GetSlotNum(P_HouseData)
  end
  for i = 1, SlotNum do
    local bIsSlotUnlocked = self.HouseModule:IsDispatchSlotUnlocked(HouseID, i)
    if bIsSlotUnlocked then
      UnlockedSlotNum = UnlockedSlotNum + 1
    end
  end
  return UnlockedSlotNum
end

function s_CSM_ICAUI_ArchitectureUISystem:GetCurrDispatchedCharacterInfos()
  return self:GetSpecifiedDispatchedCharacterInfos(self.CurrHouseItemIndex)
end

function s_CSM_ICAUI_ArchitectureUISystem:GetSpecifiedDispatchedCharacterInfos(HouseItemIndex)
  local HouseInfo, DispatchCharacterInfos = self:GetSpecifiedHouseItemInfo(HouseItemIndex), {}
  if HouseInfo then
    local UnlockedSlotNum = self:GetUnlockedSlotNum(HouseInfo.HouseID or 0, HouseInfo.SlotNum or 0)
    for i = 1, UnlockedSlotNum do
      local DispatchCharacterBaseInfo = self:GetSpecifiedDispatchCharacterBaseInfo(HouseItemIndex, i)
      if DispatchCharacterBaseInfo then
        table.insert(DispatchCharacterInfos, DispatchCharacterBaseInfo)
      end
    end
  end
  return DispatchCharacterInfos
end

function s_CSM_ICAUI_ArchitectureUISystem:GetLocalShopAddressFromIDs(TextID)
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

function s_CSM_ICAUI_ArchitectureUISystem:GetLocalShopFullAddress(HouseInfo, bIsSub)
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
    _SP.Logger.LogFormat("s_CSM_ICAUI_ArchitectureUISystem>>>GetLocalShopFullAddress>>>ShopAddressSuffixList:%s>>>ShopFullAddress:%s>>>bIsSub:%s", ShopAddressSuffixList, ShopFullAddress, bIsSub)
  end
  return ShopFullAddress
end

function s_CSM_ICAUI_ArchitectureUISystem:GetShopAddressFromIDs(TextID)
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

function s_CSM_ICAUI_ArchitectureUISystem:GetHouseWorldID(MapID)
  local WorldID = 100
  if self.P_MapData ~= nil then
    local MapData = self.P_MapData[MapID]
    WorldID = MapData and MapData.WorldID
  end
  return WorldID
end

function s_CSM_ICAUI_ArchitectureUISystem:TrackDataReport_IntelCenter_BuildingDetailEnter(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.house_id = Params.HouseID and tonumber(Params.HouseID) or 0
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Intel_Information_Management, config.SubCategoryType.Building_Detail_Enter, event_data)
end

function s_CSM_ICAUI_ArchitectureUISystem:TrackDataReport_IntelCenter_DeployedManagementEnter(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.house_id = Params.HouseID and tonumber(Params.HouseID) or 0
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Intel_Information_Management, config.SubCategoryType.Deployed_Management_Enter, event_data)
end

return s_CSM_ICAUI_ArchitectureUISystem
