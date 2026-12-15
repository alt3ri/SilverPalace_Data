local c_UMG_Common_NPCDialogue = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_Common_NPCDialogue:OnInitialize()
  local StyleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SceneWidgetStyleTable)
  local SystemName = StyleTable[self.WidgetType].SystemName
  self.WidgetSystem = self.ParentSubModule:GetSubModuleSystem(SystemName)
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.UpdateText)
  self:UpdateText()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In, 0, 1, 0, 1, false)
end

function c_UMG_Common_NPCDialogue:OnUnInitialize()
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
    self.OnLanguageChangedHandle = nil
  end
end

function c_UMG_Common_NPCDialogue:OnShow()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Common_NPCDialogue:OnHidden()
end

function c_UMG_Common_NPCDialogue:UpdateText()
  if self.WidgetSystem and self.WidgetBP and self.WidgetBP.SPRichTextBlock then
    local TransID = self.WidgetSystem:GetBubbleContentByWidgetCompID(self.SceneWidgetComponentID)
    if TransID > 0 then
      local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TransID))
      self.WidgetBP.SPRichTextBlock:SetText(Text)
    else
      self.WidgetBP.SPRichTextBlock:SetText("")
    end
  end
end

return c_UMG_Common_NPCDialogue
