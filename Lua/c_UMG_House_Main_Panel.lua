local c_UMG_House_Main_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_House_Main_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HouseDropDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HouseType = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HouseName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HousePrice = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HouseDropProgress = _SP.CommonDefine.WidgetLuaBindingType.float,
    HouseDropNumDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_0 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_3 = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HouseModule = self:GetOtherSubModule("House")
  if self.HouseModule then
    self.HouseSystem = self.HouseModule.SubSystems.House
  end
  self.characterDataSystem = self.ParentSubModule:GetSubModuleSystem("CharacterUIData")
  self.HouseUISys = self.ParentSubModule.SubSystems.HouseUISys
  self.EntryInitializedBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_House_Task.BP_OnEntryInitialized, self, self.OnHouseListEntryInitialized)
  self.EntryInitializedBindID2 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.OnRewardListEntryInitialized)
  self.EntryInitializedBindID3 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Business_Status.BP_OnEntryInitialized, self, self.OnBusinessListEntryInitialized)
  self.EntryInitializedBindID4 = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Task.BP_OnEntryInitialized, self, self.OnTaskListEntryInitialized)
  self.OnClickCollectAllRentBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Collect_All_Rent.Button.OnClicked, self, self.CollectAllRent)
  self.OnClickCollectRentBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Rent_Collection.Button.OnClicked, self, self.CollectRent)
  self.UpdateHouseListBindID = self.ParentSubModule.UpdateHouseListEvent:Register(self, self.UpdateHouseData)
  self.HouseLoadingTable = {}
  self.HouseSelectBindID = {}
  self.UpdateHouseTextList = {}
  self.HouseSelectIndex = 1
  self.HouseDataList = {}
  self.TaskInfoList = {}
  self.SelectHouseWidget = nil
end

function c_UMG_House_Main_Panel:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitializedBindID1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitializedBindID2)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitializedBindID3)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitializedBindID4)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnClickCollectAllRentBindID)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnClickCollectRentBindID)
  self.ParentSubModule.UpdateHouseListEvent:UnRegister(self.UpdateHouseListBindID)
  self:ClearHouseLoadingTable()
end

function c_UMG_House_Main_Panel:OnShow()
  self:UpdateHouseList()
  self:ShowStaticText()
  self:RefreshMainPage()
end

function c_UMG_House_Main_Panel:OnHidden()
  self:ClearHouseSelectBindID()
end

function c_UMG_House_Main_Panel:UpdateHouseList()
  self.HouseDataList = self.HouseUISys:GetShowHouseDataList()
  table.sort(self.HouseDataList, function(a, b)
    if a.IsHave == b.IsHave and a.IsHave == true then
      return a.RestTime > b.RestTime
    else
      return a.IsHave
    end
  end)
  self:ClearHouseSelectBindID()
  self.WidgetBP.List_House_Task:BP_SetListItems(#self.HouseDataList)
end

function c_UMG_House_Main_Panel:OnHouseListEntryInitialized(DelegateID, EntryID, EntryWidget)
  local index = EntryID + 1
  local HouseData = self.HouseDataList[index]
  local HouseID = HouseData.ID
  local HouseConfig = self.HouseUISys:GetHouseConfigByHouseID(HouseID)
  EntryWidget.Txt_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(HouseConfig.AddressTextID))
  EntryWidget.Txt_Position:SetText(_SP.MultiLanguageManager:GetLanguageTransData(HouseConfig.PositionTextID))
  if index == self.HouseSelectIndex then
    EntryWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.SelectHouseWidget = EntryWidget
  else
    EntryWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if not self.HouseLoadingTable[EntryWidget] or not self.HouseLoadingTable[EntryWidget].Img_Icon then
    self.HouseLoadingTable[EntryWidget] = self.HouseLoadingTable[EntryWidget] or {}
    self.HouseLoadingTable[EntryWidget].Img_Icon = _SP.LoadManager:AsyncLoadAsset(HouseConfig.IconPath, self, self.OnLoadIcon, {EntryWidget, "Img_Icon"}, "BigWorld")
  end
  if not self.HouseLoadingTable[EntryWidget] or not self.HouseLoadingTable[EntryWidget].Image_BG then
    self.HouseLoadingTable[EntryWidget] = self.HouseLoadingTable[EntryWidget] or {}
    self.HouseLoadingTable[EntryWidget].Image_BG = _SP.LoadManager:AsyncLoadAsset(HouseConfig.ImagePath, self, self.OnLoadIcon, {EntryWidget, "Image_BG"}, "BigWorld")
  end
  self.UpdateHouseTextList[index] = EntryWidget.Txt_DropNum
  local BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Btn_Select.OnClicked, self, self.OnHouseItemClick, EntryWidget, index)
  self.HouseSelectBindID[index] = BindID
  if HouseData.IsHave then
    EntryWidget.Switcher_Type:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    EntryWidget.Switcher_Type:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_House_Main_Panel:CollectRent()
  local HouseData = self.HouseDataList[self.HouseSelectIndex]
  if HouseData and not HouseData.IsHave then
    return
  end
  self.HouseSystem:ReqFetchHouseDrop({
    HouseData.ID
  })
end

function c_UMG_House_Main_Panel:CollectAllRent()
  local HouseIDList = {}
  for i, v in ipairs(self.HouseDataList) do
    if v.IsHave then
      HouseIDList[#HouseIDList + 1] = v.ID
    end
  end
  self.HouseSystem:ReqFetchHouseDrop(HouseIDList)
end

function c_UMG_House_Main_Panel:UpdateHouseData()
  for i, v in ipairs(self.HouseDataList) do
    local HouseData = self.HouseUISys:GetHouseDataByHouseID(v.ID)
    if HouseData then
      self.HouseDataList[i] = HouseData
    end
  end
  self:UpdateHouseText()
end

function c_UMG_House_Main_Panel:UpdateHouseText()
  for i, v in ipairs(self.UpdateHouseTextList) do
    local HouseData = self.HouseDataList[i]
    local Str = self:UpdateHouseRestTime(HouseData)
    if self.HouseSelectIndex == i then
      self:SetWidgetLuaBindingValue("HouseDropNumDesc", Str)
    end
    v:SetText(Str)
  end
end

function c_UMG_House_Main_Panel:UpdateHouseRestTime(HouseData)
  if not HouseData then
    return ""
  end
  if not HouseData.IsHave then
    return ""
  end
  local LimitDropNum = self.HouseSystem:GetHouseMaxDropNum(HouseData.ID)
  local Str = string.format("%d/%d", HouseData.DropNum, LimitDropNum)
  if LimitDropNum <= HouseData.DropNum then
    Str = Str .. " " .. _SP.MultiLanguageManager:GetLanguageTransData(1920100022)
  else
    Str = HouseData.RestTime .. Str
  end
  return Str
end

function c_UMG_House_Main_Panel:OnHouseItemClick(DelegateID, EntryWidget, index)
  if self.HouseSelectIndex == index then
    return
  end
  self.SelectHouseWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.SelectHouseWidget = EntryWidget
  self.SelectHouseWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.HouseSelectIndex = index
  self:RefreshMainPage()
end

function c_UMG_House_Main_Panel:RefreshMainPage()
  local HouseData = self.HouseDataList[self.HouseSelectIndex]
  local LimitDropNum = self.HouseSystem:GetHouseMaxDropNum(HouseData.ID)
  self:SetWidgetLuaBindingLocalizedText("HouseType", HouseData.HouseConfig.ShopTypeTextID)
  self:SetWidgetLuaBindingLocalizedText("HouseName", HouseData.HouseConfig.AddressTextID)
  self:SetWidgetLuaBindingLocalizedText("HouseDropDesc", 1920100018, nil, LimitDropNum)
  if HouseData.IsHave then
    self.WidgetBP.Switcher_Price:SetActiveWidgetIndex(0)
    self.WidgetBP.Switcher_Task:SetActiveWidgetIndex(1)
    self.WidgetBP.List_Reward:BP_SetListItems(#HouseData.HouseConfig.ItemIDList)
    self.WidgetBP.List_Business_Status:BP_SetListItems(#HouseData.HouseConfig.CharacterIDList)
    local Str = self:UpdateHouseRestTime(HouseData)
    self:SetWidgetLuaBindingValue("HouseDropNumDesc", Str)
    self:SetWidgetLuaBindingValue("HouseDropProgress", HouseData.DropNum / LimitDropNum)
  else
    self.WidgetBP.Switcher_Price:SetActiveWidgetIndex(1)
    self.WidgetBP.Switcher_Task:SetActiveWidgetIndex(0)
    local HouseCfg = self.HouseUISys:GetHouseConfigByHouseID(HouseData.ID)
    local UnlockTaskID = HouseCfg.UnlockTaskID
    self.TaskInfoList = {}
    if type(UnlockTaskID) == "number" then
      local TaskConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, UnlockTaskID)
      self.TaskInfoList[1] = TaskConfig
      self.WidgetBP.List_Task:BP_SetListItems(1)
    elseif type(UnlockTaskID) == "table" then
      for i, v in ipairs(UnlockTaskID) do
        local TaskConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, v)
        self.TaskInfoList[i] = TaskConfig
      end
      self.WidgetBP.List_Task:BP_SetListItems(#UnlockTaskID)
    end
  end
end

function c_UMG_House_Main_Panel:OnRewardListEntryInitialized(DelegateID, EntryID, EntryWidget)
  local index = EntryID + 1
  local HouseData = self.HouseDataList[self.HouseSelectIndex]
  local RewardInfo = _SP.SPUtil.split(HouseData.HouseConfig.ItemIDList[index], ":")
  local ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  local RareIconPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini, tonumber(ItemUITable[tonumber(RewardInfo[1])].Rare))
  self.LoadingTable[EntryWidget] = self.LoadingTable[EntryWidget] or {}
  self.LoadingTable[EntryWidget].Image_ItemIcon = _SP.LoadManager:AsyncLoadAsset(ItemUITable[tonumber(RewardInfo[1])].Icon, self, self.OnLoadIcon, {
    EntryWidget,
    "Image_ItemIcon"
  }, "BigWorld")
  self.LoadingTable[EntryWidget].Image_ItemBg = _SP.LoadManager:AsyncLoadAsset(RareIconPath, self, self.OnLoadIcon, {
    EntryWidget,
    "Image_ItemBg"
  }, "BigWorld")
end

function c_UMG_House_Main_Panel:OnBusinessListEntryInitialized(DelegateID, EntryID, EntryWidget)
  local index = EntryID + 1
  local HouseData = self.HouseDataList[self.HouseSelectIndex]
  local CharacterID = HouseData.HouseConfig.CharacterIDList[index]
  local CharacterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
  local player_detail_data = self:GetOtherSubModule("PlayerDetailDataModule")
  local CharacterIconPath = nil ~= player_detail_data and player_detail_data:GetCharacterHeadIconFromTable(CharacterID) or nil
  EntryWidget.Image_HeadIcon:SetBrushFromTexture(CharacterIconPath, false)
  self.LoadingTable[EntryWidget].Image_HeadIcon = _SP.LoadManager:AsyncLoadAsset(CharacterIconPath, self, self.OnLoadIcon, {
    EntryWidget,
    "Image_HeadIcon"
  }, "BigWorld")
  if CharacterConfig.Rare_Type == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
    EntryWidget.WidgetSwitcher_Quality:SetActiveWidgetIndex(1)
  else
    EntryWidget.WidgetSwitcher_Quality:SetActiveWidgetIndex(0)
  end
  EntryWidget.WidgetSwitcher_State:SetActiveWidgetIndex(0)
end

function c_UMG_House_Main_Panel:OnTaskListEntryInitialized(DelegateID, EntryID, EntryWidget)
  local TaskInfo = self.TaskInfoList[EntryID + 1]
  EntryWidget.TextBlock_ActionName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TaskInfo.task_name))
end

function c_UMG_House_Main_Panel:OnLoadIcon(DelegateID, ImageObject, ImgWidget, ImgWidgetIconName, ErrorCode)
  if nil ~= ImgWidget and nil ~= self.HouseLoadingTable[ImgWidget] then
    self.HouseLoadingTable[ImgWidget][ImgWidgetIconName] = nil
  end
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_House_Main_Panel:OnLoadIcon load failed, ImgWidgetIconName=%s, ErrorCode=%s", tostring(ImgWidgetIconName), tostring(ErrorCode))
    return
  end
  if nil == ImageObject or nil == ImgWidget then
    _SP.Logger.LogError("c_UMG_House_Main_Panel:OnLoadIcon ImageObject or ImgWidget is nil, ImgWidgetIconName=%s", tostring(ImgWidgetIconName))
    return
  end
  local ShowImage = ImgWidget[ImgWidgetIconName]
  if nil == ShowImage then
    _SP.Logger.LogError("c_UMG_House_Main_Panel:OnLoadIcon ShowImage is nil, ImgWidgetIconName=%s", tostring(ImgWidgetIconName))
    return
  end
  ShowImage:SetBrushFromTexture(ImageObject, false)
end

function c_UMG_House_Main_Panel:ClearHouseSelectBindID()
  for i, v in ipairs(self.HouseSelectBindID) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.HouseSelectBindID = {}
end

function c_UMG_House_Main_Panel:ClearHouseLoadingTable()
  for i, v in ipairs(self.HouseLoadingTable) do
    v = nil
  end
  self.HouseLoadingTable = {}
end

function c_UMG_House_Main_Panel:ShowStaticText()
  self:SetWidgetLuaBindingLocalizedText("StaticText_0", 1920100017)
  self:SetWidgetLuaBindingLocalizedText("StaticText_1", 1920100025)
  self:SetWidgetLuaBindingLocalizedText("StaticText_2", 1920100011)
  self:SetWidgetLuaBindingLocalizedText("StaticText_3", 1920100026)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("StaticText_4", 1920100027)
  self.WidgetBP.Btn_Collect_All_Rent.ButtonText:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100019))
  self.WidgetBP.Btn_Go.ButtonText:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100020))
  self.WidgetBP.Btn_Rent_Collection.ButtonText:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100021))
end

return c_UMG_House_Main_Panel
