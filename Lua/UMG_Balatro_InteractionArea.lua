local UMG_Balatro_InteractionArea = {}

function UMG_Balatro_InteractionArea:OnConstruct(ParentSubModule, Widget, isShop)
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.CurMoney = 0
  if isShop then
    self.Widget.UMG_Scale:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.PauseWidgetName = "UMG_Balatro_Shop"
  else
    self.Widget.UMG_Scale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.PauseWidgetName = "UMG_Balatro_Run"
  end
  self.CurAnimScale = self.ParentSubModule:GetFlowAnimationScale()
  self:Play2XAnimation()
  self.Widget.HorizontalBox_BTN:SetRenderScale(UE.FVector2D(1, 1))
  self.bindQuitClickEvent = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Quit.Btn_Pause.OnClicked, self, self.BindEvent_InteractionArea_Btn_Quit_Btn_Pause_OnClicked)
  self.bindViewHandClickEvent = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ViewHand.Btn_ViewHand.OnClicked, self, self.BindEvent_InteractionArea_Btn_ViewHand_Btn_ViewHand_OnClicked)
  self.BindScaleClickEvent = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Scale.Btn_Click.OnClicked, self, self.BindEvent_InteractionArea_Btn_Scale_Btn_Click_OnClicked)
  self.BindChangeMoneyText = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ChangeMoneyText, self, self.BindEvent_InteractionArea_ChangeMoneyText)
end

function UMG_Balatro_InteractionArea:OnShowMoney(MoneyData)
  local CurMoney, salePrice
  if not MoneyData then
    return
  end
  CurMoney = MoneyData.currentMoney
  salePrice = MoneyData.delta
  self.CurMoney = math.floor(CurMoney)
  if 0 ~= salePrice and nil ~= salePrice then
    salePrice = math.floor(salePrice)
    if salePrice > 0 then
      self.Widget.Text_Currency_X:SetText("+" .. salePrice)
      self.Widget:PlayAnimation(self.Widget.AddAnim1)
    else
      self.Widget.Text_Currency_X:SetText(salePrice)
      self.Widget:PlayAnimation(self.Widget.ReduceAnim1)
    end
  else
    self.Widget.Text_Currency:SetText(self.CurMoney)
    self.Widget:StopAllAnimations()
  end
end

function UMG_Balatro_InteractionArea:BindEvent_InteractionArea_ChangeMoneyText()
  self.Widget.Text_Currency:SetText(self.CurMoney)
end

function UMG_Balatro_InteractionArea:Play2XAnimation()
  local isShowPause = self.ParentSubModule and self.ParentSubModule:GetIsShowPauseUI()
  if isShowPause then
    return
  end
  if not self.Widget.UMG_Scale then
    return
  end
  self.Widget.UMG_Scale.WidgetSwitcher:SetActiveWidgetIndex(self.CurAnimScale - 1)
  if 2 == self.CurAnimScale then
    self.Widget.UMG_Scale:PlayAnimation(self.Widget.UMG_Scale["2XAnim_Loop"], 0, 0)
  else
    self.Widget.UMG_Scale:StopAnimation(self.Widget.UMG_Scale["2XAnim_Loop"])
  end
end

function UMG_Balatro_InteractionArea:BindEvent_InteractionArea_Btn_Quit_Btn_Pause_OnClicked()
  self.ParentSubModule:HideTips()
  local BalatroCommon = self.ParentSubModule:GetOtherSubModule("BalatroCommon")
  if BalatroCommon then
    self.ParentSubModule:SetIsShowPauseUI(true)
    BalatroCommon:ShowPauseUI(self.PauseWidgetName)
  end
  self.ParentSubModule:GetViewModel():CloseWidget(self.PauseWidgetName)
end

function UMG_Balatro_InteractionArea:BindEvent_InteractionArea_Btn_ViewHand_Btn_ViewHand_OnClicked()
  self.ParentSubModule:HideTips()
  self.ParentSubModule:GetViewModel():OpenWidget("UMG_Balatro_HandRecord")
end

function UMG_Balatro_InteractionArea:BindEvent_InteractionArea_Btn_Scale_Btn_Click_OnClicked()
  self.ParentSubModule:HideTips()
  self.CurAnimScale = 1 == self.CurAnimScale and 2 or 1
  self.ParentSubModule:SetFlowAnimationScale(self.CurAnimScale)
  self:Play2XAnimation()
end

function UMG_Balatro_InteractionArea:OnDestroy()
  if self.bindQuitClickEvent then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindQuitClickEvent)
    self.bindQuitClickEvent = nil
  end
  if self.bindViewHandClickEvent then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindViewHandClickEvent)
    self.bindViewHandClickEvent = nil
  end
  if self.BindScaleClickEvent then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindScaleClickEvent)
    self.BindScaleClickEvent = nil
  end
  if self.BindChangeMoneyText then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindChangeMoneyText)
    self.BindChangeMoneyText = nil
  end
  self.Widget = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
end

return UMG_Balatro_InteractionArea
