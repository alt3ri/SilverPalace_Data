local c_UMG_Intelligence_Center_Construction_Revenue = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Construction_Revenue:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Revenue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VX_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.RevenueList = self.WidgetBP.List_Revenue
  self.RevenueListBindEvents = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.HouseModule = self:GetOtherSubModule("House")
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  self.ArchitectureUISystem = self:GetSubModuleSystem("ArchitectureUISystem")
  self:InitListHandle()
end

function c_UMG_Intelligence_Center_Construction_Revenue:OnUnInitialize()
  self:UnBindRevenueListEvents()
  self:UnInitListHandle()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Intelligence_Center_Construction_Revenue:OnShow()
  self:RefreshBaseInfo()
  self:RefreshPanel()
end

function c_UMG_Intelligence_Center_Construction_Revenue:OnHidden()
end

function c_UMG_Intelligence_Center_Construction_Revenue:OnExitKeyExecute()
  self:BindEvent_Btn_Close_OnClicked()
  return true
end

function c_UMG_Intelligence_Center_Construction_Revenue:OnLoadIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
  end
end

function c_UMG_Intelligence_Center_Construction_Revenue:RefreshBaseInfo()
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_Text_Close_Text", self.ParentSubModule.SubModuleConfig.TextID_ClosePrompt)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", self.ParentSubModule.SubModuleConfig.TextID_RevenueTitle)
  self:SetWidgetLuaBindingLocalizedText("VX_Text_Title_Text", self.ParentSubModule.SubModuleConfig.TextID_RevenueTitle)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", self.ParentSubModule.SubModuleConfig.TextID_ClosePrompt_Gamepad)
  self:SetWidgetLuaBindingValue("ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", _SP.MultiLanguageManager:GetLanguageTransData(1000001002))
end

function c_UMG_Intelligence_Center_Construction_Revenue:RefreshPanel()
  local ReceivedIntelIncomeData = self.ArchitectureUISystem:GetReceivedIntelIncomeData() or {}
  self.RevenueList:BP_ResetItems(_SP.SPUtil.CountTableNum(ReceivedIntelIncomeData.details))
  local SMC = self.ParentSubModule.SubModuleConfig
  local TotalIncome = 0
  for i, Detail in pairs(ReceivedIntelIncomeData.details or {}) do
    local timed_items = Detail.timed_items or {}
    for j, timed_item in pairs(timed_items) do
      TotalIncome = TotalIncome + timed_item.count
    end
  end
  TotalIncome = self.IntelCenterModule:FormatMoneyLabelValue(_SP.MultiLanguageManager:GetLanguageTransData(SMC.TextID_TotalRevenue), TotalIncome, _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin)
  self:SetWidgetLuaBindingValue("Txt_Revenue_Text", TotalIncome)
end

function c_UMG_Intelligence_Center_Construction_Revenue:InitListHandle()
  self.RevenueListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RevenueList.BP_OnEntryInitialized, self, self.OnRevenueListInitialized)
  self.RevenueListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RevenueList.BP_OnEntryReleased, self, self.OnRevenueListReleased)
end

function c_UMG_Intelligence_Center_Construction_Revenue:UnInitListHandle()
  if self.RevenueListInitHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RevenueListInitHandle)
    self.RevenueListInitHandle = nil
  end
  if nil ~= self.RevenueListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RevenueListReleaseHandle)
    self.RevenueListReleaseHandle = nil
  end
end

function c_UMG_Intelligence_Center_Construction_Revenue:OnRevenueListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local ReceivedIntelIncomeData = self.ArchitectureUISystem:GetReceivedIntelIncomeData() or {}
  local IncomeDetails = ReceivedIntelIncomeData.details or {}
  local Detail = IncomeDetails[ItemIndex]
  self:BindRevenueListEvent(ItemIndex, Widget)
  if Detail then
    local HouseInfo = self.ArchitectureUISystem:GetHouseInfoByID(Detail.house_id)
    if HouseInfo then
      local SMC = self.ParentSubModule.SubModuleConfig
      local Income = 0
      for _, time_item in pairs(Detail.timed_items or {}) do
        Income = Income + (time_item.count or 0)
      end
      local TotalIncome = self.IntelCenterModule:FormatMoneyLabelValue(_SP.MultiLanguageManager:GetLanguageTransData(SMC.TextID_DetailRevenue), Income, _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin)
      Widget.Txt_Architecture:SetText(HouseInfo.BusinessName or HouseInfo.FullShopAddressSub)
      Widget.Txt_Revenue:SetText(TotalIncome)
      Widget.Txt_Employee:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SMC.TextID_Employee))
      local DispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseInfo.HouseID) or {}
      local DispatchedCharacterList = DispatchInfo.DispatchedCharacterList or {}
      Widget.List_Character:BP_ResetItems(_SP.SPUtil.CountTableNum(DispatchedCharacterList))
    end
  end
end

function c_UMG_Intelligence_Center_Construction_Revenue:OnRevenueListReleased(DelegateID, Index, Widget)
  self:UnBindRevenueListEvent(Index + 1)
end

function c_UMG_Intelligence_Center_Construction_Revenue:BindRevenueListEvent(ItemIndex, Widget)
  self:UnBindRevenueListEvent(ItemIndex)
  self.RevenueListBindEvents[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Revenue.OnClicked, self, self.OnRevenueItemClicked, ItemIndex),
    DispatchCharListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.List_Character.BP_OnEntryInitialized, self, self.OnDispatchCharListInitialized, ItemIndex),
    DispatchCharListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.List_Character.BP_OnEntryReleased, self, self.OnDispatchCharListReleased)
  }
end

function c_UMG_Intelligence_Center_Construction_Revenue:UnBindRevenueListEvent(ItemIndex)
  local RevenueListEvent = self.RevenueListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(RevenueListEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RevenueListEvent.OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RevenueListEvent.DispatchCharListInitHandle)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RevenueListEvent.DispatchCharListReleaseHandle)
  end
  self.RevenueListBindEvents[ItemIndex] = nil
end

function c_UMG_Intelligence_Center_Construction_Revenue:UnBindRevenueListEvents()
  for Index, _ in pairs(self.RevenueListBindEvents) do
    self:UnBindRevenueListEvent(Index)
  end
  self.RevenueListBindEvents = {}
end

function c_UMG_Intelligence_Center_Construction_Revenue:OnRevenueItemClicked(DelegateID, ItemIndex)
end

function c_UMG_Intelligence_Center_Construction_Revenue:OnDispatchCharListInitialized(DelegateID, Index, Widget, ItemIndex)
  local ReceivedIntelIncomeData = self.ArchitectureUISystem:GetReceivedIntelIncomeData() or {}
  local IncomeDetails = ReceivedIntelIncomeData.details or {}
  local Detail = IncomeDetails[ItemIndex]
  if Detail then
    local HouseDispatchInfo = self.HouseModule:GetDispatchInfoConst(Detail.house_id) or {}
    local DispatchedCharacterList = HouseDispatchInfo.DispatchedCharacterList or {}
    local CurrCharacterInstID = DispatchedCharacterList[Index + 1] or 0
    local CharacterBaseInfo = self.ArchitectureUISystem:GetCharacterBaseInfo(CurrCharacterInstID)
    if CharacterBaseInfo then
      local AvatarIconPath = CharacterBaseInfo.HeadIcon
      if AvatarIconPath then
        self.IconLoader:LoadIcon(AvatarIconPath, self, self.OnLoadIcon, Widget.Img_Avatar)
      end
      Widget.Img_Avatar:SetVisibility(AvatarIconPath and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Intelligence_Center_Construction_Revenue:OnDispatchCharListReleased(DelegateID, Index, Widget)
end

function c_UMG_Intelligence_Center_Construction_Revenue:BindEvent_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget("UMG_Intelligence_Center_Construction_Revenue")
end

return c_UMG_Intelligence_Center_Construction_Revenue
