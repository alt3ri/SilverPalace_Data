local c_UMG_Death_Settlement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Death_Settlement:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SettlementTitleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VX_SettlementTitleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextFailedTipsTitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextFailedTips_Text_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextFailedTips_Text_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextFailedTips_Text_3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_FailedTips_Visibility_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_FailedTips_Visibility_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_FailedTips_Visibility_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Exit_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Exit_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.DeathSystem = self:GetSubModuleSystem("Death")
  self.MaxTipsNum = 3
  self.BtnTextIDMap = {
    [0] = {1010000061, 1019900027},
    [1] = {1010000061, 1010600059}
  }
  self.TipsContextListMap = {
    [0] = {1010600009}
  }
end

function c_UMG_Death_Settlement:OnUnInitialize()
  self.MaxTipsNum = nil
  self.BtnTextIDMap = nil
  self.TipsContextListMap = nil
  self.TextType = nil
  self.TipsContextType = nil
end

function c_UMG_Death_Settlement:OnShow()
  local SettlementTitleID = 1010600006
  local TipTitleID = 1010600008
  local TipsContextList = self.TipsContextListMap[self.TipsContextType]
  if self.bCustomeDeathUI then
    SettlementTitleID = self.CustomeParams.MainTitleTextID
    TipTitleID = self.CustomeParams.TipTitleTextID
    TipsContextList = self.CustomeParams.TipContentTextIDs
  end
  self:SetWidgetLuaBindingLocalizedText("SettlementTitleText", SettlementTitleID)
  self:SetWidgetLuaBindingLocalizedText("VX_SettlementTitleText", SettlementTitleID)
  self:SetWidgetLuaBindingLocalizedText("TextFailedTipsTitle_1_Text", TipTitleID)
  for i = 1, self.MaxTipsNum do
    if nil ~= TipsContextList[i] then
      self:SetWidgetLuaBindingValue("Panel_FailedTips_Visibility_" .. i, UE.ESlateVisibility.SelfHitTestInvisible)
      if self.bCustomeDeathUI then
        self:SetWidgetLuaBindingLocalizedText("TextFailedTips_Text_" .. i, table.unpack(TipsContextList[i]))
      else
        self:SetWidgetLuaBindingLocalizedText("TextFailedTips_Text_" .. i, TipsContextList[i])
      end
    else
      self:SetWidgetLuaBindingValue("Panel_FailedTips_Visibility_" .. i, UE.ESlateVisibility.Collapsed)
    end
  end
  local IsBindedExit = self.DeathSystem.OnClickExitDelegate:IsBinded()
  self.WidgetBP.Btn_Exit:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.BtnTextIDMap[self.TextType][1]))
  self.WidgetBP.Btn_Exit:SetVisibility(IsBindedExit and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local IsBindedRetry = self.DeathSystem.OnClickRebirthDelegate:IsBinded()
  self.WidgetBP.Btn_Retry:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.BtnTextIDMap[self.TextType][2]))
  self.WidgetBP.Btn_Retry:SetVisibility(IsBindedRetry and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local Args = {
    WidgetBP = self.WidgetBP.UMG_Common_BattleResults_DefeatedFrame,
    AnimationName = "Common_In",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.CommonInAnimEnd,
    CallbackParams = {},
    AnimationParams = {}
  }
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

function c_UMG_Death_Settlement:CommonInAnimEnd()
  self.WidgetBP.UMG_Common_BattleResults_DefeatedFrame:PlayAnimation(self.WidgetBP.UMG_Common_BattleResults_DefeatedFrame.Common_Loop, 0, 0)
end

function c_UMG_Death_Settlement:OnHidden()
  self.WidgetBP.UMG_Common_BattleResults_DefeatedFrame:StopAnimation(self.WidgetBP.UMG_Common_BattleResults_DefeatedFrame.Common_Loop)
  self.WidgetBP.UMG_Common_BattleResults_DefeatedFrame:PlayAnimation(self.WidgetBP.UMG_Common_BattleResults_DefeatedFrame.Common_Out)
end

function c_UMG_Death_Settlement:SetDeathUIText(TextType, TipsContextType)
  self.TextType = TextType or 0
  self.TipsContextType = TipsContextType or 0
end

function c_UMG_Death_Settlement:SetCustomeDeathUI(bCustomeDeathUI, CustomeParams)
  self.bCustomeDeathUI = bCustomeDeathUI
  self.CustomeParams = CustomeParams
end

function c_UMG_Death_Settlement:BindEvent_Btn_Exit_ButtonClickedEvent()
  self.DeathSystem.OnClickExitDelegate:ExecuteIfBind()
end

function c_UMG_Death_Settlement:BindEvent_Btn_Retry_ButtonClickedEvent()
  self.DeathSystem.OnClickRebirthDelegate:ExecuteIfBind()
end

return c_UMG_Death_Settlement
