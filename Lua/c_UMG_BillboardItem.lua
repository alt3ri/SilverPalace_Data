local c_UMG_BillboardItem = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_BillboardItem:OnInitialize()
  self.BillboardFocusWidgetSystem = self:GetSubModuleSystem("BillboardFocusWidgetSystem")
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  self.bOnShow = false
  if self.BillboardFocusWidgetSystem then
    self.OnInfoViewStateChangeHandle = self.BillboardFocusWidgetSystem.Delegate_InfoViewStateChange:Register(self, self.OnInfoViewStateChange)
    local CurState = self.BillboardFocusWidgetSystem:GetState(self.SceneWidgetComponentID) or 0
    self:OnInfoViewStateChange(self.SceneWidgetComponentID, CurState)
  end
end

function c_UMG_BillboardItem:OnUnInitialize()
  if self.OnInfoViewStateChangeHandle then
    self.BillboardFocusWidgetSystem.Delegate_InfoViewStateChange:UnRegister(self.OnInfoViewStateChangeHandle)
    self.OnInfoViewStateChangeHandle = nil
  end
end

function c_UMG_BillboardItem:OnShow()
  if self.WidgetBP and not self.bOnShow then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_BillboardItem:OnHidden()
end

function c_UMG_BillboardItem:OnInfoViewStateChange(SceneWidgetComponentID, CurState)
  if SceneWidgetComponentID == self.SceneWidgetComponentID and self.WidgetBP then
    if 1 == CurState then
      if not self.bOnShow then
        self.bOnShow = true
        self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        if self.WidgetBP.Common_In then
          self.WidgetBP:StopAllAnimations()
          self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
        end
      end
    elseif self.bOnShow then
      self.bOnShow = false
      if self.WidgetBP.Common_Out and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Common_Out) then
        self.WidgetBP:StopAllAnimations()
        self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
      end
    end
  end
end

return c_UMG_BillboardItem
