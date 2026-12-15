local c_UMG_MonthCard_ClaimPopup_MallUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local AnimPlayState = {
  NOT_PLAYED = "NOT_PLAYED",
  PLAYING = "PLAYING",
  PLAYED = "PLAYED"
}
local AnimNames = {
  IN_ANIM = "MonthCard_In",
  OUT_ANIM = "MonthCard_Out",
  BG_OUT_ANIM = "Common_Out",
  REWARD_IN_ANIM = "MonthCard_RewardIn"
}
local BGWidgetName = "UMG_MonthCard_Popup_BG"
local AnimSequence = {
  "MonthCard_In",
  "Common_Out",
  "MonthCard_RewardIn",
  "MonthCard_Out"
}
local ItemWidgetNames = {
  "Common_Item",
  "Common_Item_1"
}

function c_UMG_MonthCard_ClaimPopup_MallUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RemainingDays = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_MonthCard_Popup_BG_Panel_TimeLine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_Tips_Days_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_MonthCard_Popup_BG_Panel_Vx_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Reward_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.MonthCardUISystem = self:GetSubModuleSystem("MonthCardUI")
  if not self.MonthCardUISystem then
    _SP.Logger.LogWarn("c_UMG_MonthCard_ClaimPopup_MallUI MonthCardUISystem is nil")
  end
  self.Anim2WidgetNames = {
    [AnimNames.IN_ANIM] = self.WidgetName,
    [AnimNames.OUT_ANIM] = self.WidgetName,
    [AnimNames.BG_OUT_ANIM] = BGWidgetName,
    [AnimNames.REWARD_IN_ANIM] = self.WidgetName
  }
  self.PlayMonthCardInAnimBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_MonthCard_Popup_BG.ED_MonthCard_In, self, self.OnPlayMonthCardIn)
end

function c_UMG_MonthCard_ClaimPopup_MallUI:OnUnInitialize()
  if self.PlayMonthCardInAnimBindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PlayMonthCardInAnimBindID)
    self.PlayMonthCardInAnimBindID = nil
  end
end

function c_UMG_MonthCard_ClaimPopup_MallUI:OnShow()
  self.AnimStates = {
    [AnimNames.IN_ANIM] = AnimPlayState.NOT_PLAYED,
    [AnimNames.OUT_ANIM] = AnimPlayState.NOT_PLAYED,
    [AnimNames.BG_OUT_ANIM] = AnimPlayState.NOT_PLAYED,
    [AnimNames.REWARD_IN_ANIM] = AnimPlayState.NOT_PLAYED
  }
  local MonthCardModule = self:GetOtherSubModule("StoreModule")
  local MonthCardData, RemainingDays = {}, 0
  if self.MonthCardUISystem then
    MonthCardData = self.MonthCardUISystem:GetMonthCardRewardData() or {}
  end
  if MonthCardModule then
    RemainingDays = MonthCardModule:GetMonthCardTime(MonthCardData.monthCardID or 0)
  end
  self:SetWidgetLuaBindingValue("SPRichTextBlock_Tips_Days_Text", RemainingDays)
  self:SetWidgetLuaBindingLocalizedText("RemainingDays", 1010700102)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:InitTransText()
  self:AddItem()
end

function c_UMG_MonthCard_ClaimPopup_MallUI:OnHidden()
  self:ClearItem()
end

function c_UMG_MonthCard_ClaimPopup_MallUI:OnRewardItemClicked(DelegateID, Index)
  if self.MonthCardUISystem then
    local MonthCardRewardIDList = self.MonthCardUISystem:GetMonthCardRewardIDList() or {}
    if #MonthCardRewardIDList > 0 then
      local Args = {
        ItemListIds = MonthCardRewardIDList,
        CurClickIndex = Index,
        isShowJumpLocked = true
      }
      if self.PopupModule then
        self.PopupModule:OnShowPropsTips(Args, "MonthCardReward")
      end
    end
  end
end

function c_UMG_MonthCard_ClaimPopup_MallUI:OnPlaySpecificAnimEnd(AnimName)
  self.AnimStates[AnimName] = AnimPlayState.PLAYED
  if AnimName == AnimNames.OUT_ANIM then
    if self.MonthCardUISystem ~= nil then
      self.MonthCardUISystem:OnPopupSystemExit()
    end
  elseif AnimName == AnimNames.BG_OUT_ANIM then
    self:BindEvent_UMG_MonthCard_Popup_BG_Button_Click_OnClicked()
  end
end

function c_UMG_MonthCard_ClaimPopup_MallUI:OnPlayMonthCardIn()
  if self.AnimStates and self.AnimStates[AnimNames.IN_ANIM] == AnimPlayState.NOT_PLAYED then
    self:TraverseAnimSet()
  end
end

function c_UMG_MonthCard_ClaimPopup_MallUI:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", 1010700118)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1880000186)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text", 1000002004)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText", 1000001002)
end

function c_UMG_MonthCard_ClaimPopup_MallUI:RefreshTransTextForAnim()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", 1010700014)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1970000023)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", 1000001025)
end

function c_UMG_MonthCard_ClaimPopup_MallUI:AddItem()
  local MonthCardData = {}
  if self.MonthCardUISystem then
    MonthCardData = self.MonthCardUISystem:GetMonthCardRewardData() or {}
  end
  local RewardItems = MonthCardData.RewardItems or {}
  local PanelRewardsVMBindingKeys = {
    "Panel_Reward_Visibility",
    "Panel_Reward_1_Visibility"
  }
  for i, ItemWidgetName in ipairs(ItemWidgetNames) do
    local ItemWidget = self.WidgetBP[ItemWidgetName]
    local RewardItem = RewardItems[i]
    local bValidReward = nil ~= RewardItem
    local PanelRewardVis = UE.ESlateVisibility.SelfHitTestInvisible
    if bValidReward then
      local ItemLuaObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(ItemWidget)
      if ItemLuaObject then
        ItemLuaObject:SetItemID(RewardItem.id, RewardItem.num)
        ItemLuaObject:BindClickedEvent_Btn_ClickArea(self, self.OnRewardItemClicked, i)
        _SP.UIManager:SetNavigationContextId(ItemWidget, 3)
      end
    else
      PanelRewardVis = UE.ESlateVisibility.Collapsed
    end
    local PanelRewardsVMBindingKey = PanelRewardsVMBindingKeys[i]
    if PanelRewardsVMBindingKey then
      self:SetWidgetLuaBindingValue(PanelRewardsVMBindingKey, PanelRewardVis)
    end
  end
end

function c_UMG_MonthCard_ClaimPopup_MallUI:ClearItem()
  local MonthCardData = {}
  if self.MonthCardUISystem then
    MonthCardData = self.MonthCardUISystem:GetMonthCardRewardData() or {}
  end
  local RewardItems = MonthCardData.RewardItems or {}
  for i, _ in ipairs(RewardItems) do
    local ItemWidgetName = ItemWidgetNames[i] or ""
    local ItemWidget = self.WidgetBP[ItemWidgetName]
    local ItemLuaObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(ItemWidget)
    if ItemLuaObject then
      ItemLuaObject:UnBindClickedEvent_Btn_ClickArea()
    end
  end
end

function c_UMG_MonthCard_ClaimPopup_MallUI:BindEvent_UMG_MonthCard_Popup_BG_Button_Click_OnClicked()
  local PlayingFlag = false
  for i, AnimName in ipairs(AnimSequence) do
    if self.AnimStates[AnimName] == AnimPlayState.PLAYING then
      PlayingFlag = true
      break
    end
  end
  if not PlayingFlag then
    self:TraverseAnimSet()
  end
end

function c_UMG_MonthCard_ClaimPopup_MallUI:PlayFadeOutAnim(AnimName, Callback)
  local WidgetBPName, WidgetBP = self.Anim2WidgetNames[AnimName] or ""
  if WidgetBPName == self.WidgetName then
    WidgetBP = self.WidgetBP
  elseif WidgetBPName == BGWidgetName then
    WidgetBP = self.WidgetBP[BGWidgetName]
  end
  if not WidgetBP then
    _SP.Logger.LogWarn("c_UMG_MonthCard_ClaimPopup_MallUI:PlayFadeOutAnim WidgetBP is nil, WidgetBPName:%s", WidgetBPName)
    return
  end
  WidgetBP:StopAllAnimations()
  local args = {
    WidgetBP = WidgetBP,
    AnimationName = AnimName,
    bIsReusable = false,
    LuaObject = self,
    Callback = Callback,
    CallbackParams = {AnimName}
  }
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_MonthCard_ClaimPopup_MallUI:PlaySpecificAnim(AnimName, Callback)
  if self.AnimStates[AnimName] ~= nil then
    self.AnimStates[AnimName] = AnimPlayState.PLAYING
    if AnimName == AnimNames.REWARD_IN_ANIM then
      self:RefreshTransTextForAnim()
      self:SetMonthCardRewardItemBgEffectShown()
      _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_ClosePrompt, 1)
    end
    self:PlayFadeOutAnim(AnimName, Callback)
  end
end

function c_UMG_MonthCard_ClaimPopup_MallUI:SetMonthCardRewardItemBgEffectShown()
  local MonthCardData = {}
  if self.MonthCardUISystem then
    MonthCardData = self.MonthCardUISystem:GetMonthCardRewardData() or {}
  end
  local RewardItems = MonthCardData.RewardItems or {}
  for i, ItemWidgetName in ipairs(ItemWidgetNames) do
    local RewardItem = RewardItems[i]
    if RewardItem then
      local ItemWidget = self.WidgetBP[ItemWidgetName]
      local ItemLuaObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(ItemWidget)
      if ItemLuaObject then
        ItemLuaObject:SetTag_Slot_State("MonthCard")
        ItemLuaObject:SetTag_Slot_BgEffect("MonthCard")
      end
    end
  end
end

function c_UMG_MonthCard_ClaimPopup_MallUI:StopSpecificAnim(AnimName)
  if self.AnimStates[AnimName] ~= nil then
    self.AnimStates[AnimName] = AnimPlayState.PLAYED
  end
end

function c_UMG_MonthCard_ClaimPopup_MallUI:TraverseAnimSet()
  for i, AnimName in ipairs(AnimSequence) do
    if self.AnimStates[AnimName] == AnimPlayState.NOT_PLAYED then
      self:PlaySpecificAnim(AnimName, self.OnPlaySpecificAnimEnd)
      break
    end
  end
end

return c_UMG_MonthCard_ClaimPopup_MallUI
