local c_UMG_Popup_Description_PaymentDue = _SP.MakeClass("Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_SubPopupBase")

function c_UMG_Popup_Description_PaymentDue:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:OnInitialize_Base()
end

function c_UMG_Popup_Description_PaymentDue:OnUnInitialize()
  self:StopCountdown()
  self:OnUnInitialize_Base()
end

function c_UMG_Popup_Description_PaymentDue:OnShow()
  self:OnShow_Base()
  if self.bCountdownFinishedPending then
    self.bCountdownFinishedPending = nil
    self:OnCountdownFinished()
  end
end

function c_UMG_Popup_Description_PaymentDue:OnHidden()
  self:StopCountdown()
  self:OnHidden_Base()
end

function c_UMG_Popup_Description_PaymentDue:ExtraParam(Args)
  self:StartCountdown(Args)
end

function c_UMG_Popup_Description_PaymentDue:InitData(args, bUpdate)
  self:InitData_Base(args, bUpdate)
  self:ExtraParam(args)
end

function c_UMG_Popup_Description_PaymentDue:StartCountdown(Args)
  self:StopCountdown()
  local Params = Args.SwitcherHandle and Args.ActiveParams.CommonDialog or Args
  if Params.endTime == nil and nil ~= Params.tipStaticText and Params.tipStaticText ~= "" then
    self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Visibility", UE.ESlateVisibility.HitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_State", 1)
    self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Text_Limit_Text", Params.tipStaticText)
    return
  end
  if Params.endTime == nil or Params.endTime <= 0 or Params.enableTick == false then
    self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurTime then
    _SP.Logger.LogWarn("c_UMG_Popup_Description_PaymentDue:StartCountdown GetGameServerTimeInSeconds is nil")
    self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self.tipPrefix = Params.tipPrefix
  self.countdownEndTime = Params.endTime
  self.countdownEndCallBack = Params.countdownEndCallBack
  self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Visibility", UE.ESlateVisibility.HitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_State", 1)
  self:UpdateCountdownText()
  if nil == self.CountdownTimer then
    self.CountdownTimer = _SP.DeclarationUtil:LuaTimerEvent()
    self.CountdownTimer:Bind(self, self.OnCountdownTick)
  end
  self.CountdownTimer:Start(true, 30)
  if nil == self.OnCoreTickHandle then
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function c_UMG_Popup_Description_PaymentDue:StopCountdown()
  if self.CountdownTimer ~= nil then
    self.CountdownTimer:Reset()
  end
  if nil ~= self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self.countdownEndTime = nil
  self.bCountdownFinishedPending = nil
end

function c_UMG_Popup_Description_PaymentDue:OnCountdownFinished()
  if self.countdownEndCallBack then
    self.countdownEndCallBack(self.luaObject)
  elseif self.cancelCallBack then
    self.cancelCallBack(self.luaObject)
  end
  self:ClosePopup_Base()
end

function c_UMG_Popup_Description_PaymentDue:OnCoreTick(DeltaTime)
  if self.CountdownTimer then
    self.CountdownTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_Popup_Description_PaymentDue:OnCountdownTick()
  self:UpdateCountdownText()
end

function c_UMG_Popup_Description_PaymentDue:UpdateCountdownText()
  local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if not CurTime or not self.countdownEndTime then
    return
  end
  local DiffSeconds = os.difftime(self.countdownEndTime, CurTime)
  local TimeStr = "<img id=\"T_Common_Icon_Countdown\"/>" .. self:GetLastTimeText(DiffSeconds)
  if self.tipPrefix ~= nil and self.tipPrefix ~= "" then
    TimeStr = self.tipPrefix .. TimeStr
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Text_Limit_Text", TimeStr)
end

function c_UMG_Popup_Description_PaymentDue:GetLastTimeText(DiffSeconds)
  DiffSeconds = math.max(math.floor(DiffSeconds), 0)
  local OneDayTime = 86400
  local OneHourTime = 3600
  local OneMinTime = 60
  local Days = math.floor(DiffSeconds / OneDayTime)
  local RemainingSeconds = DiffSeconds % OneDayTime
  local Hours = math.floor(RemainingSeconds / OneHourTime)
  RemainingSeconds = RemainingSeconds % OneHourTime
  local Minutes = math.floor(RemainingSeconds / OneMinTime)
  local TimeTextID, Arg1, Arg2
  if Days > 0 then
    TimeTextID, Arg1, Arg2 = 1880000197, Days, Hours
  elseif Hours > 0 then
    TimeTextID, Arg1, Arg2 = 1880000198, Hours, Minutes
  elseif DiffSeconds > 0 then
    TimeTextID, Arg1 = 1880000199, math.max(Minutes, 1)
  else
    TimeTextID, Arg1 = 1880000199, 0
  end
  local Trans = _SP.MultiLanguageManager:GetLanguageTransData(TimeTextID)
  if Arg2 then
    return UE.USPFunctionLibrary.FormatText_CPP(Trans, tostring(Arg1), tostring(Arg2))
  end
  return UE.USPFunctionLibrary.FormatText_CPP(Trans, tostring(Arg1))
end

return c_UMG_Popup_Description_PaymentDue
