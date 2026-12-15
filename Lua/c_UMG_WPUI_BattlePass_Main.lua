local c_UMG_WPUI_BattlePass_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_BattlePass_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Float_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Exp = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Hotel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    VerticalBox_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.ViewInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Reward.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.ViewReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Reward.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.ViewFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Reward.BP_OnListInitFinished, self, self.OnEntryFinished)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  else
    _SP.Logger.LogWarn("c_UMG_WPUI_BattlePass_Main:OnInitialize() PlayerDetailDataModule is nil")
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.MainSystem = self.ParentSubModule.SubSystems.BattlePassSystem
  self.DelegateTable = {}
  self.EntryBtnBind = {}
  self.Timer_ScrollList = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_ScrollList:Bind(self, self.ScrollList)
  self.Timer_AnimInEntry = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_AnimInEntry:Bind(self, self.StopEntryAnimIn)
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_WPUI_BattlePass_Main:OnUnInitialize()
  if self.ViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ViewInitHandle)
    self.ViewInitHandle = nil
  end
  if self.ViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ViewReleaseHandle)
    self.ViewReleaseHandle = nil
  end
  if self.ViewFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ViewFinishedHandle)
    self.ViewFinishedHandle = nil
  end
  for Index, v in pairs(self.EntryBtnBind) do
    self:ClearBtnBind(Index)
  end
  for k, v in pairs(self.DelegateTable) do
    _SP.LoadManager:ReleaseLoadHandle(v)
  end
  self.DelegateTable = {}
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
  self.HandleInputDeviceChanged = nil
end

function c_UMG_WPUI_BattlePass_Main:UpdateBPData()
  self.Exp = self.MainSystem:GetExp()
  self.MaxExp = self.MainSystem:GetMaxExp()
  self.NowLevel = self.MainSystem:GetNowLevel()
  self.RewardLevel = self.MainSystem:GetRewardLevel()
  self.ItemListData = self.MainSystem:GetBattlePassTbl()
  self.MaxLevel = self.MainSystem:GetMaxLevel()
  self.bIsMaxLevel = self.MainSystem:GetbIsMaxLevel()
  self:SetWidgetLuaBindingValue("Text_Level", self.NowLevel)
  if self.bIsMaxLevel then
    self:SetWidgetLuaBindingLocalizedText("Text_Exp", 1910000163)
    self:SetWidgetLuaBindingValue("Float_Percent", 1)
  else
    self:SetWidgetLuaBindingLocalizedText("Text_Exp", 1910000148, nil, self.Exp, self.MaxExp)
    self:SetWidgetLuaBindingValue("Float_Percent", self.Exp / self.MaxExp)
  end
  self:UpdateCountDown()
end

function c_UMG_WPUI_BattlePass_Main:OpenSelfWidget()
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_System(_SP.MultiLanguageManager:GetLanguageTransData(1910000150))
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 1)
  self:SetWidgetLuaBindingLocalizedText("Title_Text", 1910000150)
  self:SetWidgetLuaBindingLocalizedText("Level_Text", 1910000267)
  self:SetWidgetLuaBindingLocalizedText("Hotel_Text", 1910000181)
  self:UpdateBPData()
  self.WidgetBP.UniFallView_Reward:BP_SetListItems(#self.ItemListData)
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_WPUI_BattlePass_Main:OnShow()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.bIsFirst = true
  self.bPlayEntryAnim = false
  self:CreateCurrencyWidget()
end

function c_UMG_WPUI_BattlePass_Main:UpdateCountDown()
  local WPEnterModule = self:GetOtherSubModule("WantedPosterEnter")
  local WantedGroup = self.ParentSubModule.SubModuleConfig.WantedPosterGroupID
  local starttime, endtime = WPEnterModule:GetWPSeasonTime(WantedGroup)
  local curtime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if endtime <= curtime then
    local BPSystem = self:GetSubModuleSystem("BattlePassSystem")
    if not BPSystem then
      return
    end
    BPSystem:TryExitSystem()
  end
  if not self.WidgetBP.UMG_Common_Countdown then
    return
  end
  local CountdownController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Countdown)
  if not CountdownController then
    _SP.Logger.LogWarn("c_UMG_WPUI_BattlePass_Main:InitCountDown() CountdownController is nil")
    return
  end
  CountdownController:SetTime(starttime, endtime)
end

function c_UMG_WPUI_BattlePass_Main:CreateCurrencyWidget()
  self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
  self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
end

function c_UMG_WPUI_BattlePass_Main:OnShowCurrencyWidget()
  local UMG_Common_CurrencyList = self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Slot_Rule, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  UMG_Common_CurrencyList:OnShowRuleBtn("WPBP_S0")
  UMG_Common_CurrencyList.WidgetBP.SizeBox_ListCurrency:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_WPUI_BattlePass_Main:ClearCurrencyWidget()
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_WPUI_BattlePass_Main:Btn_Close_Clicked()
  self.MainSystem:TryExitSystem()
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.Timer_ScrollList:UnBind()
  self.Timer_AnimInEntry:UnBind()
end

function c_UMG_WPUI_BattlePass_Main:OnHidden()
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:ClearCurrencyWidget()
end

function c_UMG_WPUI_BattlePass_Main:OnCoreTick(DeltaTime)
  self.Timer_ScrollList:TickEvent(DeltaTime)
  self.Timer_AnimInEntry:TickEvent(DeltaTime)
end

function c_UMG_WPUI_BattlePass_Main:OnEntryInitialized(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger:LogWarn("c_UMG_WPUI_BattlePass_Main OnEntryInitialized() Widget is nil")
    return
  end
  local TblIndex = Index + 1
  local ItemInfo = self.ItemListData[TblIndex]
  local ItemID = ItemInfo.ItemID or 0
  local ItemNum = ItemInfo.ItemNum or 0
  local bIsReward = ItemInfo.bIsReward or false
  local Level = ItemInfo.Level or 0
  local State = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.WaitToReceive
  if TblIndex > self.NowLevel or bIsReward then
    State = bIsReward and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget.UMG_Common_Item, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemID, ItemNum, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget.UMG_Common_Item, State)
  Widget.Text_Points:SetText(Level)
  local Percent = 1
  if not self.bIsMaxLevel then
    Percent = Index > self.NowLevel and 0 or Index == self.NowLevel and self.Exp / self.MaxExp or 1
  end
  Widget.ProcessBar_Points:SetPercent(Percent)
  local TextColorList = Widget.TextColor:ToTable()
  local TextColor = TextColorList[1]
  if Percent < 1 then
    TextColor = TextColorList[2]
  end
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = TextColor
  Widget.Text_Points:SetColorAndOpacity(SlateColor)
  self:ClearBtnBind(TblIndex)
  self.EntryBtnBind[TblIndex] = {}
  self.EntryBtnBind[TblIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Item.Btn_ClickArea.OnClicked, self, self.OnEntryClicked, TblIndex, Widget)
  if self.bIsFirst then
    self.Timer_ScrollList:Reset()
    self.Timer_ScrollList:Start(false, 0.2)
    self.bIsFirst = false
  end
end

function c_UMG_WPUI_BattlePass_Main:ScrollList()
  self.bPlayEntryAnim = true
  local TargetIndex = self:ClampInt(self.NowLevel + 2, 0, self.MaxLevel - 1)
  self.WidgetBP.UniFallView_Reward:BP_ScrollItemIntoView(TargetIndex)
end

function c_UMG_WPUI_BattlePass_Main:StopEntryAnimIn()
  self.bPlayEntryAnim = false
end

function c_UMG_WPUI_BattlePass_Main:OnEntryReleased(DelegateID)
  local Num = self.WidgetBP.UniFallView_Reward:GetListItems()
  for i = 1, Num do
    local Widget = self.WidgetBP.UniFallView_Reward:GetEntryWidgetFromItem(i - 1)
    if not Widget then
      self:ClearBtnBind(i)
    end
  end
end

function c_UMG_WPUI_BattlePass_Main:SetDefaultFocus()
  for Index, ItemInfo in pairs(self.ItemListData) do
    if ItemInfo and ItemInfo.Level == self.RewardLevel then
      self.WidgetBP.UniFallView_Reward:BP_SetSelectedItem(Index)
    end
  end
end

function c_UMG_WPUI_BattlePass_Main:OnEntryFinished()
  self:SetDefaultFocus()
end

function c_UMG_WPUI_BattlePass_Main:ClearBtnBind(Index)
  if self.EntryBtnBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryBtnBind[Index].OnClicked)
    self.EntryBtnBind[Index] = nil
  end
end

function c_UMG_WPUI_BattlePass_Main:OnEntryClicked(DelegateID, Index, Widget)
  local ItemInfo = self.ItemListData[Index]
  if Index > self.NowLevel or ItemInfo.bIsReward then
    local Popup = self:GetOtherSubModule("Popup")
    if not Popup then
      _SP.Logger.LogWarn("c_UMG_WPUI_BattlePass_Main : Popup is nil")
      return
    end
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    local args = {
      ItemListIds = {
        ItemInfo.ItemID
      },
      CurClickIndex = 1
    }
    PopupSystem:OnShowPropsTips(args, "WantedPosterBattlePassUI")
  else
    self.MainSystem:RequestReward()
  end
end

function c_UMG_WPUI_BattlePass_Main:OnEntryHovered(DelegateID, Index, Widget)
  Widget.UMG_MainSlot.Image_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_WPUI_BattlePass_Main:OnEntryUnhovered(DelegateID, Index, Widget)
  Widget.UMG_MainSlot.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_WPUI_BattlePass_Main:PercentClamp(Percent)
  return 0.79 - Percent * 0.5800000000000001
end

function c_UMG_WPUI_BattlePass_Main:ClampInt(value, minVal, maxVal)
  if value < minVal then
    return minVal
  elseif maxVal < value then
    return maxVal
  else
    return value
  end
end

function c_UMG_WPUI_BattlePass_Main:RefreshList()
  self.WidgetBP.UniFallView_Reward:BP_SetListItems(#self.ItemListData)
end

function c_UMG_WPUI_BattlePass_Main:OnLoadIcon(DelegateID, Texture, ImgWidget, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_WPUI_BattlePass_Main:OnLoadIcon load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    return
  end
  if Texture and ImgWidget then
    ImgWidget:SetBrushFromTexture(Texture)
  else
    _SP.Logger.LogError("c_UMG_WPUI_BattlePass_Main:OnLoadIcon Texture or ImgWidget is nil, DelegateID=%s", tostring(DelegateID))
  end
end

function c_UMG_WPUI_BattlePass_Main:Btn_Tips_Clicked()
end

function c_UMG_WPUI_BattlePass_Main:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:SetDefaultFocus()
  end
end

return c_UMG_WPUI_BattlePass_Main
