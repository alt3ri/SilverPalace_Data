local c_UMG_UrbanMemoryUI_ObserveInfo = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_UrbanMemoryUI_ObserveInfo:OnInitialize()
  if not self.WidgetBP then
    return
  end
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  if not FunctionalNPCModule then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_ObserveInfo:OnInitialize: FunctionalNPCModule is nil")
    return
  end
  self.Config = FunctionalNPCModule:GetFunctionalNpcTemplateDataByWidgetCompID(self.SceneWidgetComponentID)
  self:UpdateContent()
end

function c_UMG_UrbanMemoryUI_ObserveInfo:OnUnInitialize()
  self.Config = nil
end

function c_UMG_UrbanMemoryUI_ObserveInfo:UpdateContent()
  if not self.Config then
    return
  end
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_ObserveInfo:OnInitialize: UrbanMemory is nil")
    return
  end
  _SP.AudioUtil.PlayAudioAt2DSync(14271)
  local IconState = UrbanMemoryModule:GetObserveCollectionStateByID(self.Config.ID)
  if IconState == UrbanMemoryModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_NotObserve or IconState == UrbanMemoryModule.SubModuleConfig.ObserveCollectionWatchState.NotReach_Observe then
    self:UpdateContentForFalse()
  else
    self:UpdateContentForTrue()
  end
  self.WidgetBP:StopAllAnimations()
  if self.WidgetBP.Common_In then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function c_UMG_UrbanMemoryUI_ObserveInfo:UpdateContentForTrue()
  if self.WidgetBP.Txt_Title_1 then
    local Text = ""
    if self.Config.UnlockedTitle1 and type(self.Config.UnlockedTitle1) == "number" then
      Text = _SP.MultiLanguageManager:GetLanguageTransData(self.Config.UnlockedTitle1)
    end
    self.WidgetBP.Txt_Title_1:SetText(Text)
  end
  if self.Config.UnlockedTitle2 and "number" == type(self.Config.UnlockedTitle2) then
    self.WidgetBP.Txt_Title_2:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local Text = _SP.MultiLanguageManager:GetLanguageTransData(self.Config.UnlockedTitle2)
    self.WidgetBP.Txt_Title_2:SetText(Text)
  else
    self.WidgetBP.Txt_Title_2:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.Txt_Describe then
    local Text = ""
    if self.Config.UnlockedContent and "number" == type(self.Config.UnlockedContent) then
      Text = _SP.MultiLanguageManager:GetLanguageTransData(self.Config.UnlockedContent)
    end
    self.WidgetBP.Txt_Describe:SetText(Text)
  end
end

function c_UMG_UrbanMemoryUI_ObserveInfo:UpdateContentForFalse()
  if self.WidgetBP.Txt_Title_1 then
    local Text = ""
    if self.Config.LockedTitle1 and type(self.Config.LockedTitle1) == "number" then
      Text = _SP.MultiLanguageManager:GetLanguageTransData(self.Config.LockedTitle1)
    end
    self.WidgetBP.Txt_Title_1:SetText(Text)
  end
  if self.Config.LockedTitle2 and "number" == type(self.Config.LockedTitle2) then
    self.WidgetBP.Txt_Title_2:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local Text = _SP.MultiLanguageManager:GetLanguageTransData(self.Config.LockedTitle2)
    self.WidgetBP.Txt_Title_2:SetText(Text)
  else
    self.WidgetBP.Txt_Title_2:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.Txt_Describe then
    local Text = ""
    if self.Config.LockedContent and "number" == type(self.Config.LockedContent) then
      Text = _SP.MultiLanguageManager:GetLanguageTransData(self.Config.LockedContent)
    end
    self.WidgetBP.Txt_Describe:SetText(Text)
  end
end

function c_UMG_UrbanMemoryUI_ObserveInfo:OnLanguageChanged()
  self:UpdateContent()
end

return c_UMG_UrbanMemoryUI_ObserveInfo
