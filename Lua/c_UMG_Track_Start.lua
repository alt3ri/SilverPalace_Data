local c_UMG_Track_Start = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Track_Start:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Des_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Des_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_Track_Start:OnUnInitialize()
end

function c_UMG_Track_Start:OnShow()
  if self.bAnimPlayed then
    return
  end
  self.bAnimPlayed = true
  local ShowAnim = "Start_In"
  if self.bShowSuccessAnim then
    ShowAnim = "Successful_In"
  end
  self:PlayAnimation(ShowAnim)
end

function c_UMG_Track_Start:OnHidden()
  local ShowAnim = "Start_Out"
  if self.bShowSuccessAnim then
    ShowAnim = "Successful_Out"
  end
  self:PlayAnimation(ShowAnim)
end

function c_UMG_Track_Start:ShowSuccessAnim(bShowSuccessAnim)
  self.bAnimPlayed = false
  self.bShowSuccessAnim = bShowSuccessAnim
end

function c_UMG_Track_Start:GetSuccessTimeConfig()
  if not self.WidgetBP.Successful_Out then
    _SP.Logger.LogError("c_UMG_Track_Start:GetSuccessTimeConfig self.WidgetBP.Successful_Out is nil pls check")
    return 0
  end
  return self.WidgetBP.Successful_Out:GetEndTime()
end

function c_UMG_Track_Start:ShowGamePlayTip(TipParam)
  self:SetWidgetLuaBindingValue("Txt_Title_Visibility", TipParam.bGmaePlayShowContent and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Txt_Des_Visibility", TipParam.bGmaePlayShowContent and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Txt_Title_1_Visibility", TipParam.bGmaePlayShowContent and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  if TipParam.bGmaePlayShowContent then
    if TipParam.GamePlayTipParams then
      self:SetWidgetLuaBindingLocalizedText("Txt_Des_Text", table.unpack(TipParam.GamePlayTipParams))
    end
    self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", TipParam.GmaePlayTipTitleID)
  else
    self:SetWidgetLuaBindingLocalizedText("Txt_Title_1_Text", TipParam.GmaePlayTipTitleID)
  end
end

return c_UMG_Track_Start
