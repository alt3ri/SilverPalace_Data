local c_UMG_MindPalaceFloatingWords = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_MindPalaceFloatingWords:OnInitialize()
  self.MindPalaceFloatingWordsSystem = self:GetSubModuleSystem("MindPlaceFloatingWords")
  self:UpdateText()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  self.PrevSceneWidgetComponentVisibility = false
  if self.ParentSubModule then
    self.ParentSubModule:UpdateSceneWidgetVisibility(self.SceneWidgetComponentID, self.PrevSceneWidgetComponentVisibility)
  end
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.UpdateText)
  if self.MindPalaceFloatingWordsSystem then
    self.OnInfoViewStateChangeHandle = self.MindPalaceFloatingWordsSystem.Delegate_InfoViewStateChange:Register(self, self.OnInfoViewStateChange)
  end
end

function c_UMG_MindPalaceFloatingWords:OnUnInitialize()
  if self.OnInfoViewStateChangeHandle then
    self.MindPalaceFloatingWordsSystem.Delegate_InfoViewStateChange:UnRegister(self.OnInfoViewStateChangeHandle)
    self.OnInfoViewStateChangeHandle = nil
  end
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
    self.OnLanguageChangedHandle = nil
  end
end

function c_UMG_MindPalaceFloatingWords:OnShow()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_MindPalaceFloatingWords:OnHidden()
end

function c_UMG_MindPalaceFloatingWords:UpdateText()
  if self.MindPalaceFloatingWordsSystem and self.WidgetBP and self.WidgetBP.TextBlock_Name then
    local Name = self.MindPalaceFloatingWordsSystem:GetTransInfoByWidgetCommpID(self.SceneWidgetComponentID)
    self.WidgetBP.TextBlock_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Name))
  end
end

function c_UMG_MindPalaceFloatingWords:OnInfoViewStateChange(SceneWidgetComponentID, CurState)
  if not self.PrevSceneWidgetComponentVisibility then
    self.PrevSceneWidgetComponentVisibility = true
    self.ParentSubModule:UpdateSceneWidgetVisibility(self.SceneWidgetComponentID, self.PrevSceneWidgetComponentVisibility)
  end
  if SceneWidgetComponentID == self.SceneWidgetComponentID and self.WidgetBP then
    if 1 == CurState then
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if self.WidgetBP.Text_In then
        self.WidgetBP:StopAllAnimations()
        self.WidgetBP:PlayAnimation(self.WidgetBP.Text_In)
      end
    elseif 2 == CurState then
      if not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Text_Interaction_Out) and self.WidgetBP.Text_Out then
        self.WidgetBP:StopAllAnimations()
        self.WidgetBP:PlayAnimation(self.WidgetBP.Text_Out)
      end
    elseif 3 == CurState and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Text_Out) and self.WidgetBP.Text_Interaction_Out then
      self.WidgetBP:StopAllAnimations()
      self.WidgetBP:PlayAnimation(self.WidgetBP.Text_Interaction_Out)
    end
  end
end

return c_UMG_MindPalaceFloatingWords
