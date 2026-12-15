local c_UMG_Death_Settlement_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Death_Settlement_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CurrencyCost_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Exit_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Exit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Exit_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Defeated_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Defeated_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrencyCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VB_Retry_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClaimPrompt_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_IconBtn_Multi_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("ClaimPrompt_SPTxt_TitleItem_Text", 1010600008)
  self:SetWidgetLuaBindingLocalizedText("Btn_Retry_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_Exit_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("Btn_Confirm_Key_Console_WBPText", 1000001001)
  self.BattleSuggestModule = self:GetOtherSubModule("BattleSuggest")
  if not self.BattleSuggestModule then
    _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2:OnInitialize() BattleSuggestModule is nil")
    return
  end
  self.OnStaminaChangeHandle = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnStaminaChange)
  self.TipsListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Tips.BP_OnEntryInitialized, self, self.OnTipsListEntryInitialized)
end

function c_UMG_Death_Settlement_V2:OnUnInitialize()
  if self.OnStaminaChangeHandle then
    _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaChangeHandle)
    self.OnStaminaChangeHandle = nil
  end
  if self.TipsListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TipsListInitHandle)
    self.TipsListInitHandle = nil
  end
end

function c_UMG_Death_Settlement_V2:OnShow()
  self:ResetParam()
  self.BattleSuggestResult = self.BattleSuggestModule:GetBattleSuggestResult()
  self:UpdateDeathUIInfo()
end

function c_UMG_Death_Settlement_V2:OnHidden()
end

function c_UMG_Death_Settlement_V2:SetGiftDeathUIParam(DeathUIParam)
  self.DeathUIParam = DeathUIParam
end

function c_UMG_Death_Settlement_V2:ResetParam()
  self.WidgetBinding.Btn_Exit_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_Confirm_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.VB_Retry = UE.ESlateVisibility.Collapsed
  self.TipList = nil
  self.bHouseNotAgain = nil
end

function c_UMG_Death_Settlement_V2:BindEvent_List_IconBtn_Multi_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_Death_Settlement_V2:BindEvent_List_IconBtn_Multi_BP_OnEntryReleased()
end

function c_UMG_Death_Settlement_V2:BindEvent_List_IconBtn_Multi_BP_OnListInitFinished()
end

function c_UMG_Death_Settlement_V2:UpdateDeathUIInfo()
  if not self.DeathUIParam then
    _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2:UpdateDeathUIInfo DeathUIParam Is Nil")
    return
  end
  local CommonFailType = self.DeathUIParam.ID
  local CommonFailConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CommonFail, CommonFailType)
  if not CommonFailConfig then
    _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2:UpdateDeathUIInfo CommonFailConfig Is Nil")
    return
  end
  local ButtonList = CommonFailConfig.ButtonList
  local Title
  if self.DeathUIParam.Title ~= nil then
    Title = self.DeathUIParam.Title
  else
    Title = CommonFailConfig.Title
  end
  self:SetWidgetLuaBindingLocalizedText("Title_Defeated_VX_Text_Title_Gow_Text", Title)
  self:SetWidgetLuaBindingLocalizedText("Title_Defeated_Text_Title_Text", Title)
  local TipList = self.DeathUIParam.Tips
  if nil == TipList then
    TipList = CommonFailConfig.Tips
  end
  local StringTips = self.DeathUIParam.StringTips
  if nil ~= StringTips then
    TipList = StringTips
  end
  if type(TipList) ~= "table" then
    TipList = {TipList}
  end
  self.TipList = TipList
  self.WidgetBP.List_Tips:BP_SetListItems(#TipList)
  self.CurrencyList = self.DeathUIParam.CurrencyList
  self.CurDungeonId = self.DeathUIParam.DungeonID
  self:UpdateCurrencyList()
  local BtnParams = self.DeathUIParam.BtnParams
  local ButtonTextList = CommonFailConfig.ButtonText
  for k, BtnData in pairs(BtnParams) do
    local Enm = BtnData.Enm
    local TableIndex = self:GetButtonEnumTableIndex(ButtonList, Enm)
    local ButtonText = ButtonTextList[TableIndex]
    if Enm == _SP.DataManager.DataEnumTypeConfig.FailButton.Exit then
      self:SetExitButtonInfo(BtnData, ButtonText)
    elseif Enm == _SP.DataManager.DataEnumTypeConfig.FailButton.Retry then
      self:SetRetryButtonInfo(BtnData, ButtonText)
    elseif Enm == _SP.DataManager.DataEnumTypeConfig.FailButton.Confirm then
      self:SetConfirmButtonInfo(BtnData, ButtonText)
    end
  end
  if self.DeathUIParam.HideSuggest then
    self.WidgetBinding.List_IconBtn_Multi_Visibility = UE.ESlateVisibility.Collapsed
  elseif self.BattleSuggestResult then
    self.WidgetBinding.List_IconBtn_Multi_Visibility = UE.ESlateVisibility.Visible
    self.WidgetBP.List_IconBtn_Multi:BP_SetListItems(#self.BattleSuggestResult.ModuleResultList)
  else
    self.WidgetBinding.List_IconBtn_Multi_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Death_Settlement_V2:OnTipsListEntryInitialized(delegateID, Index, Widget)
  local TipText = self.TipList and self.TipList[Index + 1]
  if nil == TipText then
    return
  end
  if type(TipText) == "number" then
    Widget.Txt_Requirement:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TipText))
  else
    Widget.Txt_Requirement:SetText(tostring(TipText))
  end
end

function c_UMG_Death_Settlement_V2:GetBattleSuggestByEntryIndex(EntryIndex)
  return self.BattleSuggestResult.ModuleResultList[EntryIndex + 1]
end

function c_UMG_Death_Settlement_V2:GetButtonEnumTableIndex(ButtonList, TargetEnum)
  for Index, EnumStr in ipairs(ButtonList) do
    if EnumStr == TargetEnum then
      return Index
    end
  end
  return nil
end

function c_UMG_Death_Settlement_V2:SetExitButtonInfo(BtnData, ButtonText)
  self.WidgetBinding.Btn_Exit_Visibility = UE.ESlateVisibility.Visible
  self:SetWidgetLuaBindingLocalizedText("Btn_Exit_Text_Info_Text", ButtonText)
  self.ExitCallback = BtnData.Callback
  self.ExitLuaObj = BtnData.Luaobject
end

function c_UMG_Death_Settlement_V2:SetRetryButtonInfo(BtnData, ButtonText)
  self.WidgetBinding.VB_Retry_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingLocalizedText("Btn_Retry_Text_Info_Text", ButtonText)
  self.RetryCallback = BtnData.Callback
  self.RetryLuaObj = BtnData.Luaobject
  local CurrencyID = BtnData.CurrencyID
  local CurrencyCost = BtnData.CurrencyCost
  local CurrencyRichText = BtnData.CurrencyRichText
  local HouseRemainCount = BtnData.RemainCount or 0
  self.CurrencyCost = CurrencyCost
  self.CurrencyRichText = CurrencyRichText
  if CurrencyID and CurrencyCost and CurrencyRichText then
    self.WidgetBinding.CurrencyCost_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local StaminaCur = _SP.NetWork:GetStaminaCur()
    if CurrencyCost > StaminaCur then
      CurrencyCost = "<_S_Red36_B>" .. tostring(CurrencyCost) .. "</>"
    end
    CurrencyCost = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1880000201), CurrencyRichText, CurrencyCost)
    self.WidgetBinding.CurrencyCost_Text_Cost_Text = CurrencyCost
  else
    self.WidgetBinding.CurrencyCost_Visibility = UE.ESlateVisibility.Collapsed
  end
  self:InitDungeonCount(HouseRemainCount)
end

function c_UMG_Death_Settlement_V2:InitDungeonCount(HouseRemainCount)
  local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if not RepeatableDungeonSystemModule then
    return
  end
  local DungeonData = RepeatableDungeonSystemModule:GetDungeonData(self.CurDungeonId)
  if not DungeonData then
    return
  end
  local EnumDungeonType = _SP.DataManager.DataEnumTypeConfig.DungeonType
  if DungeonData.DungeonType ~= EnumDungeonType.House then
    return
  end
  self.bHouseNotAgain = HouseRemainCount <= 0
  self.WidgetBP.Btn_Retry:WBPSetDisableNotHit(self.bHouseNotAgain)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Function_Tip_Text_Limit_Text", 1925100131, nil, HouseRemainCount)
  self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_State", self.bHouseNotAgain and 1 or 0)
  self:SetWidgetLuaBindingValue("CurrencyCost_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_CommonBattleResults_Frame.UMG_Common_TopInfo_Group:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Death_Settlement_V2:SetConfirmButtonInfo(BtnData, ButtonText)
  self.WidgetBinding.Btn_Confirm_Visibility = UE.ESlateVisibility.Visible
  self:SetWidgetLuaBindingLocalizedText("Btn_Confirm_Text_Info_Text", ButtonText)
  self.ConfirmCallback = BtnData.Callback
  self.ConfirmLuaObj = BtnData.Luaobject
end

function c_UMG_Death_Settlement_V2:UpdateCurrencyList()
  if self.CurrencyList == nil then
    return
  end
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_CommonBattleResults_Frame.UMG_Common_TopInfo_Group)
  if not CurrencyController then
    return
  end
  local CurrencyInfoList = {}
  for i, ItemID in ipairs(self.CurrencyList) do
    CurrencyInfoList[#CurrencyInfoList + 1] = {}
    CurrencyInfoList[#CurrencyInfoList].ItemID = ItemID
    CurrencyInfoList[#CurrencyInfoList].bShowAddButton = true
  end
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_Death_Settlement_V2:OnStaminaChange()
  if self.CurrencyCost == nil then
    return
  end
  local StaminaCur = _SP.NetWork:GetStaminaCur()
  local CurrencyCostText = self.CurrencyCost
  if StaminaCur < self.CurrencyCost then
    CurrencyCostText = "<_S_Red36_B>" .. tostring(CurrencyCostText) .. "</>"
  end
  CurrencyCostText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1880000201), self.CurrencyRichText, CurrencyCostText)
  self.WidgetBinding.CurrencyCost_Text_Cost_Text = CurrencyCostText
end

function c_UMG_Death_Settlement_V2:BindEvent_Btn_Exit_ButtonClickedEvent()
  if self.ExitCallback and self.ExitLuaObj then
    self.ExitCallback(self.ExitLuaObj)
  else
    _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2:BindEvent_Btn_Exit_ButtonClickedEvent ExitCallback or ExitLuaObj is nil")
    local System = self:GetSubModuleSystem("Death")
    if System then
      System:TryExitSystem()
    end
  end
end

function c_UMG_Death_Settlement_V2:BindEvent_Btn_Retry_ButtonClickedEvent()
  if self.bHouseNotAgain then
    return
  end
  if self.RetryCallback and self.RetryLuaObj then
    self.RetryCallback(self.RetryLuaObj)
  else
    _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2:BindEvent_Btn_Retry_ButtonClickedEvent RetryCallback or RetryLuaObj is nil")
    local System = self:GetSubModuleSystem("Death")
    if System then
      System:TryExitSystem()
    end
  end
end

function c_UMG_Death_Settlement_V2:BindEvent_Btn_Confirm_ButtonClickedEvent()
  if self.ConfirmCallback and self.ConfirmLuaObj then
    self.ConfirmCallback(self.ConfirmLuaObj)
  else
    _SP.Logger.LogWarn("c_UMG_Death_Settlement_V2:BindEvent_Btn_Confirm_ButtonClickedEvent ConfirmCallback or ConfirmLuaObj is nil")
    local System = self:GetSubModuleSystem("Death")
    if System then
      System:TryExitSystem()
    end
  end
end

return c_UMG_Death_Settlement_V2
