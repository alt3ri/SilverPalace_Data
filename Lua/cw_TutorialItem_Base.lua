local cw_TutorialItem_Base = {}

function cw_TutorialItem_Base:OnConstruct(ParentController, ClickHandlerMap)
  self.ParentController = ParentController
  self.ClickHandlerMap = ClickHandlerMap or {}
end

function cw_TutorialItem_Base:SetEntryWidget(Widget)
  self.Widget = Widget
end

function cw_TutorialItem_Base:SetItemData(TutorialInfo, Index)
  self.TutorialInfo = TutorialInfo
  self.Index = Index
end

function cw_TutorialItem_Base:UnBindEvents()
  if self.BtnClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnClickHandle)
    self.BtnClickHandle = nil
  end
end

function cw_TutorialItem_Base:OnClickedInternal(DelegateID, Index)
  self.ClickHandlerMap.OnClicked(self.ParentController, Index)
end

function cw_TutorialItem_Base:UpdateItemUI(bSelected, bReceived)
  local Widget = self.Widget
  local GuideCfg = self.TutorialInfo and self.TutorialInfo.GuideCfg
  if not (Widget and GuideCfg) or not GuideCfg[1] then
    return
  end
  Widget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  local GuideTitle = _SP.MultiLanguageManager:GetLanguageTransData(GuideCfg[1].GuideTitle)
  Widget.Txt_Title_Normal:SetText(GuideTitle)
  Widget.Txt_Title_Select:SetText(GuideTitle)
  self:SetReceived(bReceived)
  self.ParentController:PlayItemSelectAnim(Widget, bSelected, true)
  self:UnBindEvents()
  if self.ClickHandlerMap.OnClicked and Widget.Btn_Mail then
    self.BtnClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Mail.OnClicked, self, self.OnClickedInternal, self.Index)
  end
end

function cw_TutorialItem_Base:SetSelected(bSelected)
  if not self.Widget then
    return
  end
  self.ParentController:PlayItemSelectAnim(self.Widget, bSelected, false)
end

function cw_TutorialItem_Base:SetReceived(bReceived)
  if not self.Widget then
    return
  end
  local ReceivedVis = bReceived and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.Widget.Panel_Received_Already:SetVisibility(ReceivedVis)
end

return cw_TutorialItem_Base
